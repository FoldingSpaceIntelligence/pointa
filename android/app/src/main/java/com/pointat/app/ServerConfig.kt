package com.pointat.app

import android.content.Context

/**
 * 服务器地址：
 * - 开源版默认空，首次启动弹窗让用户填（自建服务器）；
 * - 官方私有包在构建时注入 BuildConfig.DEFAULT_SERVER_URL（不入公开仓库）；
 * - 运行时长按首页 logo 可改，两台手机填同一个。
 */
object ServerConfig {
    private const val PREFS = "pointat"
    private const val KEY_SERVER = "server_url"
    private const val KEY_DEFAULT_SERVER_MIGRATION = "default_server_url_migrated_v1"

    val DEFAULT_URL: String = BuildConfig.DEFAULT_SERVER_URL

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
        if (result.persistUrl || result.persistMigration) {
            prefs.edit().apply {
                if (result.persistUrl) putString(KEY_SERVER, result.url)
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
