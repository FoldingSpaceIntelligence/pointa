package com.pointat.app

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings

/**
 * One-time learner setup. Screen capture permission is intentionally excluded:
 * Android requires a fresh system confirmation for every sharing session.
 */
object LearnerSetup {
    private const val PREFS = "learner_setup"
    private const val KEY_COMPLETE = "setup_complete"

    fun hasRuntimePermissions(context: Context): Boolean {
        val mic = context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        val notifications = Build.VERSION.SDK_INT < 33 ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        return mic && notifications
    }

    fun hasOverlayPermission(context: Context): Boolean =
        Settings.canDrawOverlays(context)

    fun isReady(context: Context): Boolean =
        hasRuntimePermissions(context) && hasOverlayPermission(context)

    fun hasCompleted(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_COMPLETE, false)

    fun needsSetup(context: Context): Boolean =
        !hasCompleted(context) || !isReady(context)

    fun markCompleted(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_COMPLETE, true)
            .apply()
    }
}
