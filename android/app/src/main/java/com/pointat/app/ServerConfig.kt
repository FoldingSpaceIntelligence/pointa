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

    val DEFAULT_URL: String = BuildConfig.DEFAULT_SERVER_URL

    fun wsUrl(context: Context): String {
        val saved = context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SERVER, null)
        return if (!saved.isNullOrBlank()) saved else DEFAULT_URL
    }

    fun isConfigured(context: Context): Boolean = wsUrl(context).isNotBlank()

    fun save(context: Context, url: String) {
        context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_SERVER, url.trim())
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
