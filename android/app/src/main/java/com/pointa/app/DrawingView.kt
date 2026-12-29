package com.pointa.app

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.os.SystemClock
import android.util.AttributeSet
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import kotlin.math.hypot
import kotlin.math.min
import kotlin.math.pow

/**
 * Teacher annotation layer: drag = draw, tap = pulsing point; all marks fade after 3 seconds.
 * Coordinates are normalized to [0,1] and independent of screen size.
 */
class DrawingView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : View(context, attrs, defStyleAttr) {

    interface MarkListener {
        fun onStroke(points: List<FloatArray>, widthDp: Float)
        fun onPoint(x: Float, y: Float)
    }

    var markListener: MarkListener? = null

    private class Stroke {
        val points = mutableListOf<FloatArray>()
        var createdAt = 0L
        var updatedAt = 0L
    }

    private class Dot(val p: FloatArray, val createdAt: Long)

    private val density = resources.displayMetrics.density
    private val strokeWidth = 7f * density
    private val touchSlop = ViewConfiguration.get(context).scaledTouchSlop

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

    private var downX = 0f
    private var downY = 0f
    private var downAt = 0L
    private var moved = false
    private var current: Stroke? = null

    init {
        setWillNotDraw(false)
        isClickable = true
        setBackgroundColor(Color.TRANSPARENT)
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downX = event.x
                downY = event.y
                downAt = SystemClock.uptimeMillis()
                moved = false
                current = null
                return true
            }

            MotionEvent.ACTION_MOVE -> {
                val dx = event.x - downX
                val dy = event.y - downY
                if (!moved && hypot(dx, dy) > touchSlop) {
                    moved = true
                    val now = SystemClock.uptimeMillis()
                    val stroke = Stroke()
                    stroke.points.add(norm(downX, downY))
                    stroke.points.add(norm(event.x, event.y))
                    stroke.createdAt = now
                    stroke.updatedAt = now
                    current = stroke
                    strokes.add(stroke)
                    invalidate()
                } else if (moved) {
                    current?.let {
                        it.points.add(norm(event.x, event.y))
                        it.updatedAt = SystemClock.uptimeMillis()
                        invalidate()
                    }
                }
                return true
            }

            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                if (!moved) {
                    val now = SystemClock.uptimeMillis()
                    if (now - downAt < 320) {
                        val p = norm(downX, downY)
                        dots.add(Dot(p, now))
                        markListener?.onPoint(p[0], p[1])
                    }
                } else {
                    current?.let { stroke ->
                        stroke.updatedAt = SystemClock.uptimeMillis()
                        markListener?.onStroke(
                            stroke.points.map { it.copyOf() },
                            7f
                        )
                    }
                }
                current = null
                moved = false
                invalidate()
                performClick()
                return true
            }
        }
        return super.onTouchEvent(event)
    }

    override fun performClick(): Boolean {
        super.performClick()
        return true
    }

    private fun norm(x: Float, y: Float): FloatArray {
        val w = if (width > 0) width.toFloat() else 1f
        val h = if (height > 0) height.toFloat() else 1f
        return floatArrayOf(x / w, y / h)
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
            drawDot(canvas, Dot(points[0], stroke.createdAt), 0, alpha)
            return
        }

        path.reset()
        path.moveTo(points[0][0] * width, points[0][1] * height)
        for (i in 1 until points.size) {
            path.lineTo(points[i][0] * width, points[i][1] * height)
        }

        linePaint.color = Color.argb((alpha * 0.92f * 255).toInt(), 255, 255, 255)
        linePaint.strokeWidth = strokeWidth + 4f * density
        canvas.drawPath(path, linePaint)

        linePaint.color = Color.argb((alpha * 255).toInt(), 255, 77, 46)
        linePaint.strokeWidth = strokeWidth
        canvas.drawPath(path, linePaint)
    }

    private fun drawDot(canvas: Canvas, dot: Dot, age: Long, alpha: Float) {
        val x = dot.p[0] * width
        val y = dot.p[1] * height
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
