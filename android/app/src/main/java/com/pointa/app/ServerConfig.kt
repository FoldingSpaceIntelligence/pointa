package com.pointa.app

import android.content.Context

/**
 * Server address:
 * - Official builds inject the address from a GitHub secret and encode it into BuildConfig;
 * - The default address is only decoded at runtime; users can still switch to their own server;
 * - Long-press the home logo to change it; both phones must use the same address.
 */
object ServerConfig {
    private const val PREFS = "pointat"
    private const val KEY_SERVER = "server_url"
    private const val KEY_DEFAULT_SERVER_MIGRATION = "default_server_url_migrated_v1"

    val DEFAULT_URL: String =
        BuiltinServerUrl.decode(BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED)

    fun hasCustomServer(context: Context): Boolean {
        val saved = context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SERVER, null)
            ?.trim()
            .orEmpty()
        return saved.isNotBlank() && saved != DEFAULT_URL
    }

    fun customServerUrl(context: Context): String = context.applicationContext
        .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        .getString(KEY_SERVER, null)
        ?.trim()
        .orEmpty()

    fun wsUrl(context: Context): String {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val result = ServerUrlMigration.resolve(
            saved = prefs.getString(KEY_SERVER, null),
            defaultUrl = DEFAULT_URL,
            migrationDone = prefs.getBoolean(KEY_DEFAULT_SERVER_MIGRATION, false),
        )
        if (result.persistUrl || result.clearSavedUrl || result.persistMigration) {
            prefs.edit().apply {
                if (result.persistUrl) putString(KEY_SERVER, result.url)
                if (result.clearSavedUrl) remove(KEY_SERVER)
                if (result.persistMigration) putBoolean(KEY_DEFAULT_SERVER_MIGRATION, true)
            }.apply()
        }
        return result.url
    }

    fun isConfigured(context: Context): Boolean = wsUrl(context).isNotBlank()

    fun save(context: Context, url: String) {
        context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_SERVER, url.trim())
            .putBoolean(KEY_DEFAULT_SERVER_MIGRATION, true)
            .apply()
    }

    fun httpBase(context: Context): String {
        val url = wsUrl(context)
        if (url.isBlank()) return ""
        return when {
            url.startsWith("wss://") ->
                "https://" + url.removePrefix("wss://").substringBefore("/")
            url.startsWith("ws://") ->
                "http://" + url.removePrefix("ws://").substringBefore("/")
            else -> "http://" + url.substringBefore("/")
        }
    }
}
