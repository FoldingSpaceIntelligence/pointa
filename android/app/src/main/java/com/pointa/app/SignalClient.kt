package com.pointa.app

import android.os.Handler
import android.os.Looper
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import org.json.JSONObject

/**
 * Minimal signaling client: one WebSocket, JSON messages.
 * Callbacks are dispatched on the main thread so UI/WebRTC can be used directly.
 */
class SignalClient(private val listener: Listener) {

    interface Listener {
        fun onOpen()
        fun onRegistered(id: String)
        fun onPaired(role: String, id: String)
        fun onSignal(data: JSONObject)
        fun onPeerLeft(reason: String)
        fun onError(code: String)
        fun onClosed()
    }

    private val main = Handler(Looper.getMainLooper())
    private val client = OkHttpClient.Builder().build()
    private var socket: WebSocket? = null

    fun connect(url: String) {
        val request = Request.Builder().url(url).build()
        socket = client.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                main.post { listener.onOpen() }
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                main.post { handle(text) }
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                main.post { listener.onClosed() }
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                main.post { listener.onClosed() }
            }
        })
    }

    private fun handle(text: String) {
        val msg = try { JSONObject(text) } catch (e: Exception) { return }
        when (msg.optString("type")) {
            "registered" -> listener.onRegistered(msg.optString("id"))
            "paired" -> listener.onPaired(msg.optString("role"), msg.optString("id"))
            "signal" -> msg.optJSONObject("data")?.let { listener.onSignal(it) }
            "peer-left" -> listener.onPeerLeft(msg.optString("reason"))
            "error" -> listener.onError(msg.optString("code"))
        }
    }

    fun register() = send(JSONObject().put("type", "register"))
    fun join(id: String) = send(JSONObject().put("type", "join").put("id", id))
    fun signal(data: JSONObject) = send(JSONObject().put("type", "signal").put("data", data))
    fun bye() = send(JSONObject().put("type", "bye"))

    private fun send(obj: JSONObject) {
        socket?.send(obj.toString())
    }

    fun close() {
        socket?.close(1000, "bye")
        socket = null
    }
}
