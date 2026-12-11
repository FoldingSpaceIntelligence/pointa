package com.pointa.app

import org.junit.Assert.assertTrue
import org.junit.Test

class ApplicationIdentityTest {
    @Test
    fun `application id uses pointa brand`() {
        assertTrue(
            BuildConfig.APPLICATION_ID in setOf(
                "com.pointa.app",
                "com.pointa.app.global",
            ),
        )
    }
}
