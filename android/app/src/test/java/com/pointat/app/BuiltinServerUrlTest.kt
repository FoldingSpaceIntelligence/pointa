package com.pointat.app

import org.junit.Assert.assertEquals
import org.junit.Test

class BuiltinServerUrlTest {
    @Test
    fun `decodes obfuscated official wss address`() {
        val decoded = BuiltinServerUrl.decode("JyEAIw__8_XcOG0FQzLc4u3SLww-VDW_nw")

        assertEquals("wss://signal.example.test", decoded)
    }

    @Test
    fun `rejects an encoded non-wss address`() {
        val decoded = BuiltinServerUrl.decode("JyFJNg-j6fvVN2BHCC_F7vDOJkdkRSO4")

        assertEquals("", decoded)
    }

    @Test
    fun `blank encoded value produces no built-in server`() {
        assertEquals("", BuiltinServerUrl.decode(""))
    }
}
