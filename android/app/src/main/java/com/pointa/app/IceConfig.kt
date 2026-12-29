package com.pointa.app

import android.content.Context
import android.util.Log
import okhttp3.OkHttpClient
import okhttp3.Request
import org.json.JSONArray
import org.json.JSONObject
import org.webrtc.PeerConnection
import java.util.concurrent.TimeUnit

/**
 * Fetches STUN/TURN config from the signaling server's /ice and caches it in-process.
 * LAN: STUN only (host candidates work too); public: TURN is included once the server sets TURN_*.
 */
object IceConfig {
    private const val TAG = "IceConfig"

    @Volatile
    private var cached: List<PeerConnection.IceServer>? = null

    @Volatile
    private var fetching = false

    private val client = OkHttpClient.Builder()
        .connectTimeout(4, TimeUnit.SECONDS)
        .readTimeout(4, TimeUnit.SECONDS)
        .build()

    fun reset() {
        cached = null
    }

    fun prefetch(context: Context) {
        if (cached != null || fetching) return
        fetching = true
        Thread {
            try {
                load(context)
            } finally {
                fetching = false
            }
        }.start()
    }

    fun get(context: Context): List<PeerConnection.IceServer> {
        cached?.let { return it }
        return load(context)
    }

    private fun load(context: Context): List<PeerConnection.IceServer> {
        cached?.let { return it }
        val list = try {
            val request = Request.Builder()
                .url(ServerConfig.httpBase(context) + "/ice")
                .build()
            client.newCall(request).execute().use { response ->
                val body = response.body?.string().orEmpty()
                if (body.isBlank()) emptyList() else parse(JSONObject(body))
            }
        } catch (e: Exception) {
            Log.w(TAG, "fetch /ice failed", e)
            emptyList()
        }
        cached = list
        return list
    }

    private fun parse(json: JSONObject): List<PeerConnection.IceServer> {
        val array = json.optJSONArray("iceServers") ?: return emptyList()
        val result = ArrayList<PeerConnection.IceServer>()
        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            val urls = when (val raw = obj.opt("urls")) {
                is JSONArray -> (0 until raw.length())
                    .map { raw.optString(it) }
                    .filter { it.isNotBlank() }
                is String -> listOf(raw)
                else -> emptyList()
            }
            val username = obj.optString("username").takeIf { it.isNotBlank() }
            val credential = obj.optString("credential").takeIf { it.isNotBlank() }
            for (url in urls) {
                try {
                    val builder = PeerConnection.IceServer.builder(url)
                    if (username != null) {
                        builder.setUsername(username)
                        builder.setPassword(credential ?: "")
                    }
                    result.add(builder.createIceServer())
                } catch (e: Exception) {
                    Log.w(TAG, "bad ice server: $url", e)
                }
            }
        }
        return result
    }
}
