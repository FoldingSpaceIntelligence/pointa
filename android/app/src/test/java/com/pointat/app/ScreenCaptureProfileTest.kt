package com.pointat.app

import org.junit.Assert.assertEquals
import org.junit.Test

class ScreenCaptureProfileTest {

    @Test
    fun keepsTallPhoneCaptureReadable() {
        val size = ScreenCaptureProfile.forDisplay(1080, 2400)

        assertEquals(864, size.width)
        assertEquals(1920, size.height)
    }

    @Test
    fun doesNotUpscaleSmallerDisplays() {
        val size = ScreenCaptureProfile.forDisplay(720, 1280)

        assertEquals(720, size.width)
        assertEquals(1280, size.height)
    }
}
