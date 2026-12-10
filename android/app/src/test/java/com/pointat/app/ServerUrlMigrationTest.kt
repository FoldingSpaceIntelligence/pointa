package com.pointat.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ServerUrlMigrationTest {
    @Test
    fun `legacy ws address adopts built-in wss once`() {
        val result = ServerUrlMigration.resolve(
            saved = "ws://192.168.3.5:8080",
            defaultUrl = "wss://signal.example.com",
            migrationDone = false,
        )

        assertEquals("wss://signal.example.com", result.url)
        assertFalse(result.persistUrl)
        assertTrue(result.clearSavedUrl)
        assertTrue(result.persistMigration)
    }

    @Test
    fun `blank saved address adopts built-in default`() {
        val result = ServerUrlMigration.resolve(
            saved = null,
            defaultUrl = "wss://signal.example.com",
            migrationDone = false,
        )

        assertEquals("wss://signal.example.com", result.url)
        assertFalse(result.persistUrl)
        assertFalse(result.clearSavedUrl)
        assertTrue(result.persistMigration)
    }

    @Test
    fun `custom secure address is preserved during migration`() {
        val result = ServerUrlMigration.resolve(
            saved = "wss://custom.example.com",
            defaultUrl = "wss://signal.example.com",
            migrationDone = false,
        )

        assertEquals("wss://custom.example.com", result.url)
        assertFalse(result.persistUrl)
        assertFalse(result.clearSavedUrl)
        assertTrue(result.persistMigration)
    }

    @Test
    fun `explicit saved address is respected after migration`() {
        val result = ServerUrlMigration.resolve(
            saved = "ws://192.168.3.5:8080",
            defaultUrl = "wss://signal.example.com",
            migrationDone = true,
        )

        assertEquals("ws://192.168.3.5:8080", result.url)
        assertFalse(result.persistUrl)
        assertFalse(result.clearSavedUrl)
        assertFalse(result.persistMigration)
    }

    @Test
    fun `open-source build keeps saved address when no default exists`() {
        val result = ServerUrlMigration.resolve(
            saved = "ws://192.168.3.5:8080",
            defaultUrl = "",
            migrationDone = false,
        )

        assertEquals("ws://192.168.3.5:8080", result.url)
        assertFalse(result.persistUrl)
        assertFalse(result.clearSavedUrl)
        assertFalse(result.persistMigration)
    }
}
