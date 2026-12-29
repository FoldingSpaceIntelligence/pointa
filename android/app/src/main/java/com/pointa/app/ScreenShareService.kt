package com.pointa.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.media.projection.MediaProjection
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.DisplayMetrics
import android.util.Log
import android.view.WindowManager
import org.json.JSONObject
import org.webrtc.AudioSource
import org.webrtc.AudioTrack
import org.webrtc.DataChannel
import org.webrtc.IceCandidate
import org.webrtc.MediaConstraints
import org.webrtc.MediaStream
import org.webrtc.PeerConnection
import org.webrtc.RtpReceiver
import org.webrtc.RtpParameters
import org.webrtc.RtpSender
import org.webrtc.ScreenCapturerAndroid
import org.webrtc.SdpObserver
import org.webrtc.SessionDescription
import org.webrtc.SurfaceTextureHelper
import org.webrtc.VideoSource
import org.webrtc.VideoTrack

/**
 * Learner screen sharing + WebRTC offerer.
 *
 * Flow:
 *   1. Foreground service + overlay annotation layer
 *   2. WS connects to signaling, register returns the 6-digit code (broadcast to LearnerActivity)
 *   3. After the teacher joins and pairs -> create PeerConnection:
 *        screen video track + microphone audio track + DataChannel(annotations)
 *   4. createOffer -> send via /signal; answer/ICE come back
 *   5. DataChannel receives the teacher's stroke/point -> OverlayCanvasView
 *
 * LAN M4: ICE is empty (host candidates); M5 adds TURN.
 */
class ScreenShareService : Service() {

    private var signal: SignalClient? = null
    private var resultData: Intent? = null
    private var overlay: OverlayController? = null

    private var rtc: RtcContext? = null
    private var pc: PeerConnection? = null
    private var capturer: ScreenCapturerAndroid? = null
    private var surfaceTextureHelper: SurfaceTextureHelper? = null
    private var videoSource: VideoSource? = null
    private var audioSource: AudioSource? = null
    private var videoTrack: VideoTrack? = null
    private var audioTrack: AudioTrack? = null
    private var dataChannel: DataChannel? = null

    private var sessionStarted = false
    private var destroyed = false
    private var startInProgress = false
    private var learnerMuted = false
    @Volatile private var remoteSet = false
    private val pendingCandidates = mutableListOf<JSONObject>()
    private val main = Handler(Looper.getMainLooper())

    override fun onCreate() {
        super.onCreate()
        createChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_DEMO -> {
                overlay?.showDemo()
                return START_NOT_STICKY
            }
            ACTION_SET_ROOM_VISIBLE -> {
                overlay?.setPillVisible(!intent.getBooleanExtra(EXTRA_ROOM_VISIBLE, false))
                return START_NOT_STICKY
            }
            ACTION_START -> {
                if (isRunning || startInProgress) return START_NOT_STICKY
                startSharing(intent)
                return START_NOT_STICKY
            }
        }
        return START_NOT_STICKY
    }

    private fun startSharing(intent: Intent) {
        startInProgress = true
        try {
            startForegroundWithType(getString(R.string.notif_waiting))
        } catch (e: Exception) {
            Log.e(TAG, "foreground start failed", e)
            broadcastError("foreground_start_failed")
            startInProgress = false
            stopSelf()
            return
        }

        @Suppress("DEPRECATION")
        val data = intent.getParcelableExtra<Intent>(EXTRA_RESULT_DATA)
        if (data == null) {
            Log.e(TAG, "missing projection data")
            broadcastError("missing_projection_data")
            startInProgress = false
            stopSelf()
            return
        }
        resultData = data

        learnerMuted = false
        overlay = OverlayController(
            context = this,
            onStop = { stopSelf() },
            onMicMutedChanged = { muted ->
                learnerMuted = muted
                audioTrack?.setEnabled(!muted)
            }
        ).also {
            if (!it.show()) Log.w(TAG, "overlay not shown (permission?)")
        }

        isRunning = true
        isPaired = false
        isConnected = false
        currentId = null
        startInProgress = false
        sendBroadcast(Intent(ACTION_STARTED).setPackage(packageName))
        IceConfig.prefetch(this)
        startSignaling()
    }

    private fun startSignaling() {
        val client = SignalClient(object : SignalClient.Listener {
            override fun onOpen() {
                signal?.register()
            }

            override fun onRegistered(id: String) {
                currentId = id
                val i = Intent(ACTION_ID).setPackage(packageName).putExtra(EXTRA_ID, id)
                sendBroadcast(i)
                updateNotification(getString(R.string.notif_waiting))
            }

            override fun onPaired(role: String, id: String) {
                if (role == "learner") {
                    isPaired = true
                    sendBroadcast(Intent(ACTION_PAIRED).setPackage(packageName))
                    currentId = null
                    startRtc()
                }
            }

            override fun onSignal(data: JSONObject) = handleSignal(data)

            override fun onPeerLeft(reason: String) {
                main.post {
                    if (isRunning) {
                        sendBroadcast(Intent(ACTION_ENDED).setPackage(packageName))
                        updateNotification(getString(R.string.notif_peer_ended))
                        stopSelf()
                    }
                }
            }

            override fun onError(code: String) {
                Log.w(TAG, "signal error: $code")
                broadcastError(code)
            }

            override fun onClosed() {
                if (destroyed) return
                main.postDelayed({
                    if (!destroyed && !sessionStarted) {
                        broadcastError("connection_closed")
                        stopSelf()
                    }
                }, 1000)
            }
        })
        signal = client
        client.connect(ServerConfig.wsUrl(this))
    }

    private fun startRtc() {
        if (sessionStarted) return
        val data = resultData
        if (data == null) {
            stopSelf()
            return
        }
        sessionStarted = true
        updateNotification(getString(R.string.notif_connecting))

        try {
            val ctx = RtcContext(this)
            rtc = ctx
            setSpeaker(true)

            val screenCapturer = ScreenCapturerAndroid(
                data,
                object : MediaProjection.Callback() {
                    override fun onStop() {
                        main.post { stopSelf() }
                    }
                }
            )
            capturer = screenCapturer

            surfaceTextureHelper = SurfaceTextureHelper.create("point-at-capture", ctx.eglBase.eglBaseContext)
            videoSource = ctx.factory.createVideoSource(screenCapturer.isScreencast)
            screenCapturer.initialize(surfaceTextureHelper, this, videoSource?.capturerObserver)

            val metrics = DisplayMetrics()
            @Suppress("DEPRECATION")
            getSystemService(WindowManager::class.java).defaultDisplay.getRealMetrics(metrics)
            val captureSize = ScreenCaptureProfile.forDisplay(
                metrics.widthPixels,
                metrics.heightPixels
            )
            videoSource?.adaptOutputFormat(
                captureSize.width,
                captureSize.height,
                ScreenCaptureProfile.FRAME_RATE
            )
            screenCapturer.startCapture(
                captureSize.width,
                captureSize.height,
                ScreenCaptureProfile.FRAME_RATE
            )

            videoTrack = ctx.factory.createVideoTrack("screen", videoSource)

            try {
                audioSource =
                    ctx.factory.createAudioSource(CallAudioRoute.captureConstraints())
                audioTrack = audioSource?.let {
                    ctx.factory.createAudioTrack("mic", it).also { track ->
                        track.setEnabled(!learnerMuted)
                    }
                }
            } catch (e: Exception) {
                Log.w(TAG, "audio source failed (mic permission?)", e)
            }

            pc = ctx.factory.createPeerConnection(
                RtcContext.rtcConfig(IceConfig.get(this)),
                pcObserver
            )
            val videoSender = videoTrack?.let { pc?.addTrack(it, listOf("screen")) }
            videoSender?.let(::configureVideoSender)
            audioTrack?.let { pc?.addTrack(it, listOf("mic")) }

            dataChannel = pc?.createDataChannel("annotations", DataChannel.Init())
            dataChannel?.registerObserver(dataObserver)

            pc?.createOffer(offerObserver, MediaConstraints())
        } catch (e: Exception) {
            Log.e(TAG, "startRtc failed", e)
            broadcastError("rtc_init_failed")
            updateNotification(getString(R.string.notif_connection_failed))
            stopSelf()
        }
    }

    private fun configureVideoSender(sender: RtpSender) {
        try {
            val parameters = sender.parameters
            parameters.degradationPreference = RtpParameters.DegradationPreference.MAINTAIN_RESOLUTION
            parameters.encodings.forEach { encoding ->
                encoding.maxBitrateBps = ScreenCaptureProfile.MAX_BITRATE_BPS
                encoding.maxFramerate = ScreenCaptureProfile.FRAME_RATE
            }
            if (!sender.setParameters(parameters)) {
                Log.w(TAG, "video sender parameters rejected")
            }
        } catch (e: Exception) {
            Log.w(TAG, "video sender tuning failed", e)
        }
    }

    private fun handleSignal(data: JSONObject) {
        when (data.optString("kind")) {
            "answer" -> {
                val desc = SessionDescription(SessionDescription.Type.ANSWER, data.optString("sdp"))
                pc?.setRemoteDescription(answerSetObserver, desc)
            }
            "candidate" -> {
                if (pc == null || !remoteSet) {
                    pendingCandidates.add(data)
                } else {
                    addRemoteCandidate(data)
                }
            }
        }
    }

    private val answerSetObserver = object : SdpObserver {
        override fun onCreateSuccess(p0: SessionDescription?) {}
        override fun onSetSuccess() {
            remoteSet = true
            main.post {
                val pending = pendingCandidates.toList()
                pendingCandidates.clear()
                pending.forEach { addRemoteCandidate(it) }
            }
        }
        override fun onCreateFailure(p0: String?) {}
        override fun onSetFailure(error: String?) {
            Log.e(TAG, "set answer failed: $error")
        }
    }

    private fun addRemoteCandidate(data: JSONObject) {
        pc?.addIceCandidate(
            IceCandidate(
                data.optString("sdpMid"),
                data.optInt("sdpMLineIndex"),
                data.optString("sdp")
            )
        )
    }

    private val noopSdp = object : SdpObserver {
        override fun onCreateSuccess(p0: SessionDescription?) {}
        override fun onSetSuccess() {}
        override fun onCreateFailure(p0: String?) {}
        override fun onSetFailure(p0: String?) {}
    }

    private val offerObserver = object : SdpObserver {
        override fun onCreateSuccess(desc: SessionDescription?) {
            if (desc == null) return
            pc?.setLocalDescription(noopSdp, desc)
            signal?.signal(JSONObject().put("kind", "offer").put("sdp", desc.description))
        }

        override fun onSetSuccess() {}
        override fun onCreateFailure(error: String?) {
            Log.e(TAG, "createOffer failed: $error")
        }

        override fun onSetFailure(error: String?) {
            Log.e(TAG, "setLocalDescription failed: $error")
        }
    }

    private val pcObserver = object : PeerConnection.Observer {
        override fun onSignalingChange(newState: PeerConnection.SignalingState?) {}
        override fun onIceConnectionChange(newState: PeerConnection.IceConnectionState?) {}
        override fun onIceConnectionReceivingChange(receiving: Boolean) {}
        override fun onIceGatheringChange(newState: PeerConnection.IceGatheringState?) {}
        override fun onIceCandidate(candidate: IceCandidate?) {
            val c = candidate ?: return
            signal?.signal(
                JSONObject()
                    .put("kind", "candidate")
                    .put("sdpMid", c.sdpMid)
                    .put("sdpMLineIndex", c.sdpMLineIndex)
                    .put("sdp", c.sdp)
            )
        }

        override fun onIceCandidatesRemoved(candidates: Array<IceCandidate>?) {}
        override fun onAddStream(stream: MediaStream?) {}
        override fun onRemoveStream(stream: MediaStream?) {}
        override fun onDataChannel(dataChannel: DataChannel?) {}
        override fun onRenegotiationNeeded() {}
        override fun onAddTrack(receiver: RtpReceiver?, streams: Array<MediaStream>?) {}

        override fun onConnectionChange(newState: PeerConnection.PeerConnectionState?) {
            isConnected = newState == PeerConnection.PeerConnectionState.CONNECTED
            if (newState == PeerConnection.PeerConnectionState.CONNECTED) {
                main.post {
                    overlay?.setConnected(true)
                    updateNotification(getString(R.string.notif_family_connected))
                }
            } else if (newState == PeerConnection.PeerConnectionState.DISCONNECTED ||
                newState == PeerConnection.PeerConnectionState.FAILED ||
                newState == PeerConnection.PeerConnectionState.CLOSED
            ) {
                main.post {
                    overlay?.setConnected(false)
                    updateNotification(getString(R.string.notif_waiting_short))
                }
            }
        }
    }

    private val dataObserver = object : DataChannel.Observer {
        override fun onBufferedAmountChange(previousAmount: Long) {}
        override fun onStateChange() {}

        override fun onMessage(buffer: DataChannel.Buffer) {
            val bytes = ByteArray(buffer.data.remaining())
            buffer.data.get(bytes)
            val json = try {
                JSONObject(String(bytes, Charsets.UTF_8))
            } catch (e: Exception) {
                return
            }
            main.post { handleAnnotation(json) }
        }
    }

    private fun handleAnnotation(json: JSONObject) {
        when (json.optString("type")) {
            "stroke" -> {
                val array = json.optJSONArray("points") ?: return
                val points = ArrayList<FloatArray>(array.length())
                for (i in 0 until array.length()) {
                    val p = array.optJSONArray(i) ?: continue
                    points.add(
                        floatArrayOf(
                            p.optDouble(0).toFloat(),
                            p.optDouble(1).toFloat()
                        )
                    )
                }
                overlay?.addStroke(points, json.optDouble("width", 7.0).toFloat())
            }
            "point" -> overlay?.addPoint(
                json.optDouble("x", 0.5).toFloat(),
                json.optDouble("y", 0.5).toFloat()
            )
        }
    }

    private fun teardownSession() {
        try { dataChannel?.dispose() } catch (_: Exception) { }
        dataChannel = null
        try { pc?.close() } catch (_: Exception) { }
        try { pc?.dispose() } catch (_: Exception) { }
        pc = null
        try { capturer?.stopCapture() } catch (_: Exception) { }
        try { capturer?.dispose() } catch (_: Exception) { }
        capturer = null
        try { surfaceTextureHelper?.dispose() } catch (_: Exception) { }
        surfaceTextureHelper = null
        try { videoSource?.dispose() } catch (_: Exception) { }
        videoSource = null
        try { audioSource?.dispose() } catch (_: Exception) { }
        audioSource = null
        try { videoTrack?.dispose() } catch (_: Exception) { }
        videoTrack = null
        try { audioTrack?.dispose() } catch (_: Exception) { }
        audioTrack = null
        try { rtc?.dispose() } catch (_: Exception) { }
        rtc = null
        setSpeaker(false)
        sessionStarted = false
        isPaired = false
        isConnected = false
        learnerMuted = false
        remoteSet = false
        pendingCandidates.clear()
        overlay?.setConnected(false)
    }

    private fun setSpeaker(on: Boolean) {
        try {
            CallAudioRoute.setSpeaker(this, on)
        } catch (e: Exception) {
            Log.w(TAG, "audio mode failed", e)
        }
    }

    private fun startForegroundWithType(text: String) {
        val notification = buildNotification(text)
        if (Build.VERSION.SDK_INT >= 29) {
            var foregroundType = ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            if (Build.VERSION.SDK_INT >= 30) {
                foregroundType = foregroundType or ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
            }
            startForeground(
                NOTIFICATION_ID,
                notification,
                foregroundType
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun buildNotification(text: String): Notification {
        val open = PendingIntent.getActivity(
            this, 1,
            Intent(this, LearnerActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val stop = PendingIntent.getService(
            this, 2,
            Intent(this, ScreenShareService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val builder = Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notify)
            .setContentTitle(getString(R.string.app_name))
            .setContentText(text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setContentIntent(open)
            .addAction(0, getString(R.string.notif_action_stop), stop)

        if (BuildConfig.DEBUG) {
            val demo = PendingIntent.getService(
                this, 3,
                Intent(this, ScreenShareService::class.java).setAction(ACTION_DEMO),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            builder.addAction(0, getString(R.string.notif_action_demo), demo)
        }
        return builder.build()
    }

    private fun updateNotification(text: String) {
        getSystemService(NotificationManager::class.java)
            .notify(NOTIFICATION_ID, buildNotification(text))
    }

    private fun broadcastError(code: String) {
        sendBroadcast(
            Intent(ACTION_ERROR)
                .setPackage(packageName)
                .putExtra(EXTRA_ERROR_CODE, code)
        )
    }

    private fun createChannel() {
        val manager = getSystemService(NotificationManager::class.java)
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.channel_screen_share),
            NotificationManager.IMPORTANCE_LOW
        )
        channel.description = getString(R.string.channel_screen_share_desc)
        manager.createNotificationChannel(channel)
    }

    override fun onDestroy() {
        destroyed = true
        isRunning = false
        startInProgress = false
        currentId = null
        try { signal?.bye() } catch (_: Exception) { }
        try { signal?.close() } catch (_: Exception) { }
        signal = null
        teardownSession()
        overlay?.hide()
        overlay = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val TAG = "ScreenShareService"
        private const val CHANNEL_ID = "screen_share"
        private const val NOTIFICATION_ID = 1001

        const val ACTION_START = "com.pointa.app.action.START_SHARE"
        const val ACTION_STOP = "com.pointa.app.action.STOP_SHARE"
        const val ACTION_DEMO = "com.pointa.app.action.DEMO_ANNOTATION"
        const val ACTION_SET_ROOM_VISIBLE = "com.pointa.app.action.SET_ROOM_VISIBLE"
        const val ACTION_STARTED = "com.pointa.app.action.STARTED"
        const val ACTION_ID = "com.pointa.app.action.ID"
        const val ACTION_PAIRED = "com.pointa.app.action.PAIRED"
        const val ACTION_ENDED = "com.pointa.app.action.ENDED"
        const val ACTION_ERROR = "com.pointa.app.action.ERROR"
        const val EXTRA_RESULT_CODE = "result_code"
        const val EXTRA_RESULT_DATA = "result_data"
        const val EXTRA_ROOM_VISIBLE = "room_visible"
        const val EXTRA_ID = "id"
        const val EXTRA_ERROR_CODE = "error_code"

        @Volatile
        var isRunning = false
            private set

        @Volatile
        var isConnected = false
            private set

        @Volatile
        var isPaired = false
            private set

        @Volatile
        var currentId: String? = null
            private set

        fun stop(context: android.content.Context) {
            context.stopService(Intent(context, ScreenShareService::class.java))
        }
    }
}
