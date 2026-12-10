package com.pointat.app

import java.util.Base64

/**
 * Keeps the official endpoint out of the APK as a readable string.
 *
 * This is transport/config obfuscation, not a secret-storage boundary: a client
 * can always recover an endpoint that it needs in order to connect.
 */
internal object BuiltinServerUrl {
    private val key = byteArrayOf(
        0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
        0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30,
    )

    fun decode(encoded: String): String {
        if (encoded.isBlank()) return ""

        val decoded = runCatching {
            val bytes = Base64.getUrlDecoder().decode(encoded.trim())
            ByteArray(bytes.size) { index ->
                val value = bytes[index].toInt() and 0xff
                (value xor (key[index % key.size].toInt() and 0xff) xor ((index * 29) and 0xff)).toByte()
            }.toString(Charsets.UTF_8).trim()
        }.getOrDefault("")

        return decoded.takeIf { it.startsWith("wss://") }.orEmpty()
    }
}
