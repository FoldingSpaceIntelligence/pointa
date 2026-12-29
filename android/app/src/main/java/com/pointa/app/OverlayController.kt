package com.pointa.app

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.widget.ImageView

/**
 * Two overlays:
 *   1. Full-screen annotation layer: not touchable, marks fade after 3 seconds
 *   2. Small top pill: touchable, controls the microphone or ends sharing
 */
class OverlayController(
    private val context: Context,
    private val onStop: () -> Unit,
    private val onMicMutedChanged: (Boolean) -> Unit
) {

    private val windowManager = context.getSystemService(WindowManager::class.java)
    private val annotation = OverlayCanvasView(context)
    private var pill: View? = null
    private var annotationAdded = false
    private var pillAdded = false
    private var micMuted = false

    fun show(): Boolean {
        if (!Settings.canDrawOverlays(context)) {
            Log.w(TAG, "overlay permission missing")
            return false
        }
        return try {
            windowManager.addView(annotation, annotationParams())
            annotationAdded = true

            val p = LayoutInflater.from(context).inflate(R.layout.view_overlay_pill, null)
            p.findViewById<View>(R.id.btnStop).setOnClickListener {
                onStop()
            }
            val micButton = p.findViewById<ImageView>(R.id.ivPillMic)
            p.findViewById<View>(R.id.btnMic).setOnClickListener {
                micMuted = !micMuted
                micButton.setImageResource(if (micMuted) R.drawable.ic_mic_off else R.drawable.ic_mic)
                micButton.contentDescription =
                    context.getString(if (micMuted) R.string.overlay_mic_turn_on else R.string.overlay_mic_mute)
                onMicMutedChanged(micMuted)
            }
            windowManager.addView(p, pillParams())
            pill = p
            pillAdded = true
            true
        } catch (e: Exception) {
            Log.e(TAG, "overlay add failed", e)
            hide()
            false
        }
    }

    fun hide() {
        if (pillAdded) {
            pill?.let { view ->
                try { windowManager.removeView(view) } catch (_: Exception) { }
            }
            pillAdded = false
            pill = null
        }
        if (annotationAdded) {
            try { windowManager.removeView(annotation) } catch (_: Exception) { }
            annotationAdded = false
        }
    }

    fun setConnected(connected: Boolean) {
        val view = pill?.findViewById<android.widget.TextView>(R.id.tvPillText) ?: return
        view.text = context.getString(
            if (connected) R.string.overlay_family_helping else R.string.pill_sharing
        )
    }

    fun setPillVisible(visible: Boolean) {
        pill?.visibility = if (visible) View.VISIBLE else View.GONE
    }

    /** Receives a teacher stroke: coordinates in [0,1], width passed in dp. */
    fun addStroke(points: List<FloatArray>, widthDp: Float) {
        annotation.addStroke(points, widthDp * context.resources.displayMetrics.density)
    }

    fun addPoint(x: Float, y: Float) {
        annotation.addPoint(x, y)
    }

    fun showDemo() {
        if (annotationAdded) annotation.showDemo()
    }

    private fun annotationParams() = WindowManager.LayoutParams(
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
        PixelFormat.TRANSLUCENT
    ).apply {
        gravity = Gravity.TOP or Gravity.START
    }

    private fun pillParams() = WindowManager.LayoutParams(
        WindowManager.LayoutParams.WRAP_CONTENT,
        WindowManager.LayoutParams.WRAP_CONTENT,
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
        PixelFormat.TRANSLUCENT
    ).apply {
        gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
        y = topInsetPx() + (12 * context.resources.displayMetrics.density).toInt()
    }

    private fun topInsetPx(): Int {
        if (Build.VERSION.SDK_INT >= 30) {
            val insets = windowManager.currentWindowMetrics.windowInsets
                .getInsetsIgnoringVisibility(
                    WindowInsets.Type.statusBars() or WindowInsets.Type.displayCutout()
                )
            return insets.top
        }

        val id = context.resources.getIdentifier(
            "status_bar_height",
            "dimen",
            "android"
        )
        return if (id > 0) {
            context.resources.getDimensionPixelSize(id)
        } else {
            (24 * context.resources.displayMetrics.density).toInt()
        }
    }

    private companion object {
        const val TAG = "OverlayController"
    }
}
