package com.pointa.app

data class VideoContentBounds(val width: Int, val height: Int)

object VideoContentBoundsCalculator {
    fun fit(
        videoWidth: Int,
        videoHeight: Int,
        containerWidth: Int,
        containerHeight: Int
    ): VideoContentBounds? {
        if (videoWidth <= 0 || videoHeight <= 0 ||
            containerWidth <= 0 || containerHeight <= 0
        ) {
            return null
        }

        val videoAspect = videoWidth.toDouble() / videoHeight
        val containerAspect = containerWidth.toDouble() / containerHeight
        return if (videoAspect > containerAspect) {
            VideoContentBounds(
                width = containerWidth,
                height = (containerWidth / videoAspect).toInt().coerceAtLeast(1)
            )
        } else {
            VideoContentBounds(
                width = (containerHeight * videoAspect).toInt().coerceAtLeast(1),
                height = containerHeight
            )
        }
    }
}
