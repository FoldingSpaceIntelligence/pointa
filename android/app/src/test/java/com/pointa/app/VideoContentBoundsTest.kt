package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class VideoContentBoundsTest {
    @Test
    fun `portrait video fills the available height without cropping`() {
        val bounds = VideoContentBoundsCalculator.fit(
            videoWidth = 720,
            videoHeight = 1280,
            containerWidth = 1080,
            containerHeight = 2400
        )

        assertEquals(1080, bounds?.width)
        assertEquals(1920, bounds?.height)
    }

    @Test
    fun `landscape video fills the available width without cropping`() {
        val bounds = VideoContentBoundsCalculator.fit(
            videoWidth = 1280,
            videoHeight = 720,
            containerWidth = 1080,
            containerHeight = 2400
        )

        assertEquals(1080, bounds?.width)
        assertEquals(607, bounds?.height)
    }
}
