package com.pointa.app

import android.content.Context
import org.webrtc.DefaultVideoDecoderFactory
import org.webrtc.DefaultVideoEncoderFactory
import org.webrtc.EglBase
import org.webrtc.audio.JavaAudioDeviceModule
import org.webrtc.PeerConnection
import org.webrtc.PeerConnectionFactory

/**
 * WebRTC resources for one session: EGL, audio device, PeerConnectionFactory.
 * Must be disposed when done.
 */
class RtcContext(context: Context) {

    val eglBase: EglBase = EglBase.create()

    private val audioModule: JavaAudioDeviceModule =
        JavaAudioDeviceModule.builder(context.applicationContext)
            .setUseHardwareAcousticEchoCanceler(true)
            .setUseHardwareNoiseSuppressor(true)
            .createAudioDeviceModule()

    val factory: PeerConnectionFactory

    init {
        initOnce(context)
        factory = PeerConnectionFactory.builder()
            .setVideoEncoderFactory(DefaultVideoEncoderFactory(eglBase.eglBaseContext, true, true))
            .setVideoDecoderFactory(DefaultVideoDecoderFactory(eglBase.eglBaseContext))
            .setAudioDeviceModule(audioModule)
            .createPeerConnectionFactory()
    }

    fun dispose() {
        try { factory.dispose() } catch (_: Exception) { }
        try { audioModule.release() } catch (_: Exception) { }
        try { eglBase.release() } catch (_: Exception) { }
    }

    companion object {
        @Volatile
        private var initialized = false

        @Synchronized
        fun initOnce(context: Context) {
            if (initialized) return
            PeerConnectionFactory.initialize(
                PeerConnectionFactory.InitializationOptions.builder(context.applicationContext)
                    .createInitializationOptions()
            )
            initialized = true
        }

        // STUN/TURN comes from the server's /ice; empty when unconfigured (LAN host candidates still work).
        fun rtcConfig(iceServers: List<PeerConnection.IceServer>): PeerConnection.RTCConfiguration =
            PeerConnection.RTCConfiguration(iceServers).apply {
                sdpSemantics = PeerConnection.SdpSemantics.UNIFIED_PLAN
                bundlePolicy = PeerConnection.BundlePolicy.MAXBUNDLE
            }
    }
}
