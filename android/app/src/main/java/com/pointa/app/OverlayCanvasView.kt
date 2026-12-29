package com.pointa.app

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.os.SystemClock
import android.util.AttributeSet
import android.view.View
import kotlin.math.min
import kotlin.math.pow

/**
 * Cross-app annotation canvas: not touchable, only renders strokes injected locally or by the server.
 * Marks fade after 3 seconds; coordinates are normalized to [0,1].
 */
class OverlayCanvasView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null
) : View(context, attrs) {

    private class Stroke(
        val points: List<FloatArray>,
        val createdAt: Long,
        var updatedAt: Long,
        val width: Float
    )

    private class Dot(val x: Float, val y: Float, val createdAt: Long)

    private val density = resources.displayMetrics.density
    private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }
    private val path = Path()
    private val strokes = mutableListOf<Stroke>()
    private val dots = mutableListOf<Dot>()

    init {
        setWillNotDraw(false)
        setBackgroundColor(Color.TRANSPARENT)
    }

    fun addStroke(points: List<FloatArray>, widthPx: Float = 7f * density) {
        if (points.isEmpty()) return
        val now = SystemClock.uptimeMillis()
        strokes.add(Stroke(points.map { it.copyOf() }, now, now, widthPx))
        invalidate()
    }

    fun addPoint(x: Float, y: Float) {
        dots.add(Dot(x, y, SystemClock.uptimeMillis()))
        invalidate()
    }

    /** Local demo: draws a circle and a dot to prove the cross-app overlay / 3-second fade works. */
    fun showDemo() {
        val pts = ArrayList<FloatArray>(64)
        val cx = 0.5
        val cy = 0.46
        val rx = 0.20
        val ry = 0.055
        for (i in 0..60) {
            val a = (i / 60.0) * Math.PI * 2.0 - 0.4
            val wob = 1.0 + Math.sin(a * 3.0 + 0.8) * 0.035
            pts.add(
                floatArrayOf(
                    (cx + Math.cos(a) * rx * wob).toFloat(),
                    (cy + Math.sin(a) * ry * wob).toFloat()
                )
            )
        }
        addStroke(pts, 7f * density)
        addPoint(0.72f, 0.58f)
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val now = SystemClock.uptimeMillis()
        var alive = false

        for (i in strokes.indices.reversed()) {
            val stroke = strokes[i]
            val age = now - stroke.updatedAt
            if (age > TTL) {
                strokes.removeAt(i)
                continue
            }
            alive = true
            drawStroke(canvas, stroke, alpha(age))
        }

        for (i in dots.indices.reversed()) {
            val dot = dots[i]
            val age = now - dot.createdAt
            if (age > TTL) {
                dots.removeAt(i)
                continue
            }
            alive = true
            drawDot(canvas, dot, age, alpha(age))
        }

        if (alive) postInvalidateOnAnimation()
    }

    private fun drawStroke(canvas: Canvas, stroke: Stroke, alpha: Float) {
        val points = stroke.points
        if (points.isEmpty()) return
        if (points.size == 1) {
            drawDot(canvas, Dot(points[0][0], points[0][1], stroke.createdAt), 0, alpha)
            return
        }

        path.reset()
        path.moveTo(points[0][0] * width, points[0][1] * height)
        for (i in 1 until points.size) {
            path.lineTo(points[i][0] * width, points[i][1] * height)
        }

        linePaint.color = Color.argb((alpha * 0.92f * 255).toInt(), 255, 255, 255)
        linePaint.strokeWidth = stroke.width + 4f * density
        canvas.drawPath(path, linePaint)

        linePaint.color = Color.argb((alpha * 255).toInt(), 255, 77, 46)
        linePaint.strokeWidth = stroke.width
        canvas.drawPath(path, linePaint)
    }

    private fun drawDot(canvas: Canvas, dot: Dot, age: Long, alpha: Float) {
        val x = dot.x * width
        val y = dot.y * height
        val progress = min(1f, age / 700f)
        val ease = 1f - (1f - progress).pow(3)
        val radius = (7f + 26f * ease) * density

        linePaint.color = Color.argb((alpha * 0.88f * 255).toInt(), 255, 255, 255)
        linePaint.strokeWidth = 6f * density
        canvas.drawCircle(x, y, radius, linePaint)

        linePaint.color = Color.argb((alpha * 255).toInt(), 255, 77, 46)
        linePaint.strokeWidth = 3f * density
        canvas.drawCircle(x, y, radius, linePaint)

        fillPaint.color = Color.argb((alpha * 255).toInt(), 255, 77, 46)
        canvas.drawCircle(x, y, 3.4f * density, fillPaint)
    }

    private fun alpha(age: Long): Float {
        return if (age <= TTL - FADE_MS) {
            1f
        } else {
            maxOf(0f, 1f - (age - (TTL - FADE_MS)).toFloat() / FADE_MS)
        }
    }

    private companion object {
        const val TTL = 3000L
        const val FADE_MS = 650L
    }
}
