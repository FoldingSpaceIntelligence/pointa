package com.pointat.app

import kotlin.math.max
import kotlin.math.roundToInt

data class CaptureSize(val width: Int, val height: Int)

object ScreenCaptureProfile {
    const val MAX_EDGE_PX = 1920
    const val FRAME_RATE = 24
    const val MAX_BITRATE_BPS = 6_000_000

    fun forDisplay(width: Int, height: Int): CaptureSize {
        require(width > 0 && height > 0)
        val scale = minOf(1f, MAX_EDGE_PX.toFloat() / max(width, height))
        return CaptureSize(
            even((width * scale).roundToInt()),
            even((height * scale).roundToInt())
        )
    }

    private fun even(value: Int): Int = if (value % 2 == 0) value else value - 1
}
