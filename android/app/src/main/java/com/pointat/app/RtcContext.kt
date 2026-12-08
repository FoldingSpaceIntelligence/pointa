package com.pointat.app

import android.content.Context
import org.webrtc.DefaultVideoDecoderFactory
import org.webrtc.DefaultVideoEncoderFactory
import org.webrtc.EglBase
import org.webrtc.audio.JavaAudioDeviceModule
import org.webrtc.PeerConnection
import org.webrtc.PeerConnectionFactory

/**
 * 一次会话用的 WebRTC 资源：EGL、音频设备、PeerConnectionFactory。
 * 用完必须 dispose()。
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

        // STUN/TURN 由服务的 /ice 返回；没有配置时为空（局域网 host candidates 仍可用）。
        fun rtcConfig(iceServers: List<PeerConnection.IceServer>): PeerConnection.RTCConfiguration =
            PeerConnection.RTCConfiguration(iceServers).apply {
                sdpSemantics = PeerConnection.SdpSemantics.UNIFIED_PLAN
                bundlePolicy = PeerConnection.BundlePolicy.MAXBUNDLE
            }
    }
}
