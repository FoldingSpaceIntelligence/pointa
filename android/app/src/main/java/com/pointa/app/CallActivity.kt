package com.pointa.app

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageButton
import android.widget.TextView
import android.widget.Toast
import org.json.JSONArray
import org.json.JSONObject
import org.webrtc.AudioSource
import org.webrtc.AudioTrack
import org.webrtc.DataChannel
import org.webrtc.IceCandidate
import org.webrtc.MediaConstraints
import org.webrtc.MediaStream
import org.webrtc.PeerConnection
import org.webrtc.RendererCommon
import org.webrtc.RtpReceiver
import org.webrtc.SdpObserver
import org.webrtc.SessionDescription
import org.webrtc.SurfaceViewRenderer
import org.webrtc.VideoFrame
import org.webrtc.VideoSink
import org.webrtc.VideoTrack
import java.nio.ByteBuffer

/**
 * Teacher side (answerer):
 *   WS join with the 6-digit code -> receive offer -> send answer
 *   Renders the learner's screen video + plays her audio + sends the teacher mic
 *   Draw/tap on the video -> DataChannel(annotations) -> learner's overlay
 */
class CallActivity : Activity(), SignalClient.Listener {

    private lateinit var remoteVideo: SurfaceViewRenderer
    private lateinit var tvStatus: TextView
    private lateinit var drawing: DrawingView
    private lateinit var teacherControls: View
    private lateinit var statusDot: View
    private lateinit var btnShowControls: View

    private var rtc: RtcContext? = null
    private var signal: SignalClient? = null
    private var pc: PeerConnection? = null
    private var audioSource: AudioSource? = null
    private var audioTrack: AudioTrack? = null
    private var dataChannel: DataChannel? = null
    private val pendingAnnotations = PendingAnnotationQueue()
    private var videoSinkAdded = false
    private var remoteVideoTrack: VideoTrack? = null
    private var lastContentW = 0
    private var lastContentH = 0
    private var lastVideoW = 0
    private var lastVideoH = 0

    /** Reads the remote frame size so the video fits the real content area with the right aspect ratio. */
    private val videoSizeSink = object : VideoSink {
        override fun onFrame(frame: VideoFrame) {
            val w = frame.rotatedWidth
            val h = frame.rotatedHeight
            if (w > 0 && h > 0) {
                main.post { applyVideoAspect(w, h) }
            }
        }
    }

    private var sessionId = ""
    private var muted = false
    private var finished = false
    @Volatile private var remoteSet = false
    private var pendingOffer: JSONObject? = null
    private val pendingCandidates = mutableListOf<JSONObject>()
    private val main = Handler(Looper.getMainLooper())
    private val hideControls = Runnable { hideTeacherControls() }
    private val annotationChannelObserver = object : DataChannel.Observer {
        override fun onBufferedAmountChange(previousAmount: Long) {}

        override fun onStateChange() {
            main.post { flushPendingAnnotations() }
        }

        override fun onMessage(buffer: DataChannel.Buffer) {}
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_call)
        Ui.immersive(this)

        sessionId = intent.getStringExtra(EXTRA_ID) ?: ""
        if (sessionId.isBlank()) {
            finish()
            return
        }

        remoteVideo = findViewById(R.id.remoteVideo)
        tvStatus = findViewById(R.id.tvStatus)
        drawing = findViewById(R.id.drawing)
        teacherControls = findViewById(R.id.teacherControls)
        statusDot = findViewById(R.id.statusDot)
        btnShowControls = findViewById(R.id.btnShowControls)

        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQ_MIC)
        }

        try {
            val ctx = RtcContext(this)
            rtc = ctx
            remoteVideo.init(ctx.eglBase.eglBaseContext, null)
            remoteVideo.setEnableHardwareScaler(true)
            remoteVideo.setMirror(false)
            remoteVideo.setScalingType(RendererCommon.ScalingType.SCALE_ASPECT_FIT)
            remoteVideo.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ ->
                if (lastVideoW > 0 && lastVideoH > 0) {
                    applyVideoAspect(lastVideoW, lastVideoH)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "rtc init failed", e)
            Toast.makeText(this, getString(R.string.err_call_init), Toast.LENGTH_LONG).show()
            finish()
            return
        }

        setSpeaker(true)
        IceConfig.prefetch(this)

        drawing.markListener = object : DrawingView.MarkListener {
            override fun onStroke(points: List<FloatArray>, widthDp: Float) {
                val array = JSONArray()
                for (p in points) {
                    array.put(JSONArray().put(p[0].toDouble()).put(p[1].toDouble()))
                }
                sendAnnotation(
                    JSONObject()
                        .put("v", 1)
                        .put("type", "stroke")
                        .put("id", "s-${System.currentTimeMillis()}")
                        .put("points", array)
                        .put("width", widthDp.toDouble())
                        .put("ttl", 3000)
                )
            }

            override fun onPoint(x: Float, y: Float) {
                sendAnnotation(
                    JSONObject()
                        .put("v", 1)
                        .put("type", "point")
                        .put("id", "p-${System.currentTimeMillis()}")
                        .put("x", x.toDouble())
                        .put("y", y.toDouble())
                        .put("ttl", 3000)
                )
            }
        }

        val btnMic = findViewById<ImageButton>(R.id.btnMic)
        btnMic.setOnClickListener {
            muted = !muted
            audioTrack?.setEnabled(!muted)
            btnMic.setImageResource(if (muted) R.drawable.ic_mic_off else R.drawable.ic_mic)
            Toast.makeText(this, getString(if (muted) R.string.toast_mic_off else R.string.toast_mic_on), Toast.LENGTH_SHORT).show()
            scheduleTeacherControlsHide()
        }

        findViewById<ImageButton>(R.id.btnHangup).setOnClickListener {
            hangup()
        }
        btnShowControls.setOnClickListener {
            showTeacherControls()
        }

        findViewById<TextView>(R.id.hint).postDelayed({
            findViewById<TextView>(R.id.hint).animate().alpha(0f).setDuration(600).start()
        }, 8000)

        status(getString(R.string.call_connecting), Tone.PENDING)
        signal = SignalClient(this).also { it.connect(ServerConfig.wsUrl(this)) }
        scheduleTeacherControlsHide()
    }

    override fun onOpen() {
        signal?.join(sessionId)
        status(getString(R.string.call_connecting), Tone.PENDING)
    }

    override fun onRegistered(id: String) = Unit

    override fun onPaired(role: String, id: String) {
        if (role == "teacher") createPeer()
    }

    private fun createPeer() {
        if (pc != null) return
        val ctx = rtc ?: return
        try {
            audioSource = ctx.factory.createAudioSource(CallAudioRoute.captureConstraints())
            audioTrack = audioSource?.let { ctx.factory.createAudioTrack("mic", it) }
            pc = ctx.factory.createPeerConnection(
                RtcContext.rtcConfig(IceConfig.get(this)),
                pcObserver
            )
            audioTrack?.let { pc?.addTrack(it, listOf("mic")) }
            status(getString(R.string.call_connecting), Tone.PENDING)
            pendingOffer?.let { offer ->
                pendingOffer = null
                applyOffer(offer)
            }
        } catch (e: Exception) {
            Log.e(TAG, "createPeer failed", e)
            status(getString(R.string.call_failed), Tone.ALERT)
        }
    }

    override fun onSignal(data: JSONObject) {
        when (data.optString("kind")) {
            "offer" -> {
                if (pc == null) {
                    pendingOffer = data
                } else {
                    applyOffer(data)
                }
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

    private fun applyOffer(data: JSONObject) {
        val desc = SessionDescription(SessionDescription.Type.OFFER, data.optString("sdp"))
        pc?.setRemoteDescription(remoteSetObserver, desc)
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

    private val remoteSetObserver = object : SdpObserver {
        override fun onCreateSuccess(p0: SessionDescription?) {}
        override fun onSetSuccess() {
            remoteSet = true
            main.post {
                val pending = pendingCandidates.toList()
                pendingCandidates.clear()
                pending.forEach { addRemoteCandidate(it) }
                pc?.createAnswer(answerObserver, MediaConstraints())
            }
        }
        override fun onCreateFailure(error: String?) {
            Log.e(TAG, "remote offer failed: $error")
        }
        override fun onSetFailure(error: String?) {
            Log.e(TAG, "set remote offer failed: $error")
        }
    }

    private val answerObserver = object : SdpObserver {
        override fun onCreateSuccess(desc: SessionDescription?) {
            if (desc == null) return
            pc?.setLocalDescription(noopSdp, desc)
            signal?.signal(JSONObject().put("kind", "answer").put("sdp", desc.description))
        }
        override fun onSetSuccess() {}
        override fun onCreateFailure(error: String?) {
            Log.e(TAG, "createAnswer failed: $error")
        }
        override fun onSetFailure(error: String?) {
            Log.e(TAG, "set local answer failed: $error")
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
        override fun onAddStream(stream: MediaStream?) {
            val track = stream?.videoTracks?.firstOrNull() ?: return
            attachRemoteVideo(track)
        }
        override fun onRemoveStream(stream: MediaStream?) {}
        override fun onDataChannel(dataChannel: DataChannel?) {
            main.post {
                this@CallActivity.dataChannel = dataChannel
                dataChannel?.registerObserver(annotationChannelObserver)
                flushPendingAnnotations()
            }
        }
        override fun onRenegotiationNeeded() {}
        override fun onAddTrack(receiver: RtpReceiver?, streams: Array<MediaStream>?) {
            val track = receiver?.track() as? VideoTrack ?: return
            attachRemoteVideo(track)
        }
        override fun onConnectionChange(newState: PeerConnection.PeerConnectionState?) {
            if (newState == PeerConnection.PeerConnectionState.CONNECTED) {
                main.post { status(getString(R.string.call_connected), Tone.LIVE) }
            }
        }
    }

    private fun attachRemoteVideo(track: VideoTrack) {
        if (videoSinkAdded) return
        main.post {
            if (videoSinkAdded) return@post
            videoSinkAdded = true
            remoteVideoTrack = track
            track.addSink(videoSizeSink)
            track.addSink(remoteVideo)
            status(getString(R.string.call_connected), Tone.LIVE)
        }
    }

    /**
     * Fits the remote video into the center of the screen with its original aspect ratio.
     * DrawingView and the video share the same content area, so annotations line up with the
     * coordinates the learner sees.
     */
    private fun applyVideoAspect(videoW: Int, videoH: Int) {
        if (videoW <= 0 || videoH <= 0) return
        lastVideoW = videoW
        lastVideoH = videoH
        val parent = remoteVideo.parent as? View
        val containerW = parent?.width?.takeIf { it > 0 }
            ?: resources.displayMetrics.widthPixels
        val containerH = parent?.height?.takeIf { it > 0 }
            ?: resources.displayMetrics.heightPixels
        val content = VideoContentBoundsCalculator.fit(
            videoW,
            videoH,
            containerW,
            containerH
        ) ?: return
        val contentW = content.width
        val contentH = content.height
        if (contentW == lastContentW && contentH == lastContentH) return
        lastContentW = contentW
        lastContentH = contentH

        listOf(remoteVideo, drawing).forEach { view ->
            val lp = view.layoutParams
            lp.width = contentW
            lp.height = contentH
            if (lp is FrameLayout.LayoutParams) {
                lp.gravity = Gravity.CENTER
            }
            view.layoutParams = lp
        }
    }

    private fun sendAnnotation(json: JSONObject) {
        val payload = json.toString()
        val channel = dataChannel
        if (channel?.state() == DataChannel.State.OPEN &&
            channel.send(DataChannel.Buffer(ByteBuffer.wrap(payload.toByteArray()), false))
        ) {
            return
        }
        pendingAnnotations.add(payload)
    }

    private fun flushPendingAnnotations() {
        val channel = dataChannel ?: return
        if (channel.state() != DataChannel.State.OPEN) return
        val pending = pendingAnnotations.drain()
        pending.forEachIndexed { index, payload ->
            val sent = channel.send(
                DataChannel.Buffer(ByteBuffer.wrap(payload.toByteArray()), false)
            )
            if (!sent) {
                pendingAnnotations.addAll(pending.drop(index))
                return
            }
        }
    }

    override fun onPeerLeft(reason: String) {
        if (finished) return
        status(getString(R.string.status_peer_ended), Tone.ALERT)
        Toast.makeText(this, getString(R.string.status_peer_ended), Toast.LENGTH_SHORT).show()
        finish()
    }

    override fun onError(code: String) {
        if (finished) return
        val text = when (code) {
            "not_found" -> getString(R.string.err_not_found)
            "rate_limited" -> getString(R.string.err_rate_limited)
            "already_paired" -> getString(R.string.err_already_paired)
            else -> getString(R.string.err_connect_code, code)
        }
        Toast.makeText(this, text, Toast.LENGTH_LONG).show()
        status(text, Tone.ALERT)
        finish()
    }

    override fun onClosed() {
        if (finished) return
        // A signaling drop does not mean media dropped: keep the call alive when video is flowing.
        if (videoSinkAdded || remoteVideoTrack != null) {
            status(getString(R.string.status_weak), Tone.PENDING)
            return
        }
        status(getString(R.string.status_disconnected), Tone.ALERT)
        Toast.makeText(this, getString(R.string.status_disconnected), Toast.LENGTH_SHORT).show()
        finish()
    }

    private enum class Tone { PENDING, LIVE, ALERT }

    /** Status pill: text + a dot that follows the state (was always green). */
    private fun status(text: String, tone: Tone) {
        tvStatus.text = text
        statusDot.setBackgroundResource(
            when (tone) {
                Tone.PENDING -> R.drawable.bg_dot_amber
                Tone.LIVE -> R.drawable.bg_dot_green
                Tone.ALERT -> R.drawable.bg_dot_coral
            }
        )
    }

    /**
     * Mic / hang-up stay on screen for the whole call (redesign 2026-12-26: no collapse into a
     * "Controls" pill). Auto-hide is intentionally disabled; [hideTeacherControls] is kept for
     * callers that still reference it.
     */
    private fun scheduleTeacherControlsHide() {
        main.removeCallbacks(hideControls)
    }

    private fun hideTeacherControls() {
        if (!teacherControls.isShown) return
        teacherControls.animate()
            .alpha(0f)
            .translationY(dp(10).toFloat())
            .setDuration(180)
            .withEndAction {
                teacherControls.visibility = View.GONE
                btnShowControls.visibility = View.VISIBLE
                btnShowControls.alpha = 0f
                btnShowControls.animate().alpha(1f).setDuration(120).start()
            }
            .start()
    }

    private fun showTeacherControls() {
        main.removeCallbacks(hideControls)
        btnShowControls.animate().alpha(0f).setDuration(100).withEndAction {
            btnShowControls.visibility = View.GONE
            teacherControls.visibility = View.VISIBLE
            teacherControls.alpha = 0f
            teacherControls.translationY = dp(10).toFloat()
            teacherControls.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(160)
                .start()
        }.start()
        scheduleTeacherControlsHide()
    }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private fun hangup() {
        if (finished) return
        finished = true
        try { signal?.bye() } catch (_: Exception) { }
        try { signal?.close() } catch (_: Exception) { }
        finish()
    }

    private fun setSpeaker(on: Boolean) {
        try { CallAudioRoute.setSpeaker(this, on) } catch (_: Exception) { }
    }

    override fun onDestroy() {
        finished = true
        drawing.markListener = null
        main.removeCallbacks(hideControls)
        try { signal?.close() } catch (_: Exception) { }
        try { dataChannel?.dispose() } catch (_: Exception) { }
        try { pc?.close() } catch (_: Exception) { }
        try { pc?.dispose() } catch (_: Exception) { }
        try { audioSource?.dispose() } catch (_: Exception) { }
        try { audioTrack?.dispose() } catch (_: Exception) { }
        try { remoteVideoTrack?.removeSink(remoteVideo) } catch (_: Exception) { }
        try { remoteVideoTrack?.removeSink(videoSizeSink) } catch (_: Exception) { }
        remoteVideoTrack = null
        try { remoteVideo.release() } catch (_: Exception) { }
        try { rtc?.dispose() } catch (_: Exception) { }
        setSpeaker(false)
        super.onDestroy()
    }

    companion object {
        private const val TAG = "CallActivity"
        private const val REQ_MIC = 301
        const val EXTRA_ID = "extra_id"
    }
}
