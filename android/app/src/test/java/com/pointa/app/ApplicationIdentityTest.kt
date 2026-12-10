package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class ApplicationIdentityTest {
    @Test
    fun `application id uses pointa brand`() {
        assertEquals("com.pointa.app", BuildConfig.APPLICATION_ID)
    }
}
