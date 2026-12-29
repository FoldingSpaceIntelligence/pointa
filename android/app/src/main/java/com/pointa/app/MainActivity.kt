package com.pointa.app

import android.app.Activity
import android.app.AlertDialog
import android.app.Dialog
import android.content.pm.PackageManager
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private enum class PendingAction { NONE, LEARNER, TEACHER }

    private var serverDialog: Dialog? = null
    private var overlayDialog: Dialog? = null
    private var runtimePermissionDialog: AlertDialog? = null
    private var learnerFlowPending = false
    private var runtimePermissionsRequested = false
    private var runtimeRequestPending = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        Ui.creamBars(this)

        findViewById<TextView>(R.id.tvVersion).text =
            getString(R.string.app_version_format, BuildConfig.VERSION_NAME)

        findViewById<View>(R.id.btnLearner).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig(PendingAction.LEARNER)
                return@setOnClickListener
            }
            beginLearnerFlow()
        }
        findViewById<View>(R.id.btnTeacher).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig(PendingAction.TEACHER)
                return@setOnClickListener
            }
            startActivity(Intent(this, KeypadActivity::class.java))
        }
        findViewById<View>(R.id.btnHelp).setOnClickListener {
            startActivity(Intent(this, HelpActivity::class.java))
        }

        // Hidden developer entry for switching between local and self-hosted servers.
        findViewById<View>(R.id.wordmark).setOnLongClickListener {
            showServerConfig(PendingAction.NONE)
            true
        }

        handleEntryIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        if (learnerFlowPending && !runtimeRequestPending &&
            runtimePermissionDialog?.isShowing != true
        ) {
            continueLearnerFlow()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleEntryIntent(intent)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CAPTURE) return

        if (resultCode == RESULT_OK && data != null) {
            learnerFlowPending = false
            startActivity(
                Intent(this, LearnerActivity::class.java)
                    .putExtra(LearnerActivity.EXTRA_RESULT_CODE, resultCode)
                    .putExtra(LearnerActivity.EXTRA_RESULT_DATA, data)
            )
        } else {
            learnerFlowPending = false
            Toast.makeText(this, getString(R.string.toast_share_cancelled), Toast.LENGTH_SHORT).show()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQ_RUNTIME_PERMISSIONS) return
        runtimeRequestPending = false
        runtimePermissionsRequested = true
        val missing = missingRuntimePermissions()
        if (missing.isEmpty()) {
            continueLearnerFlow()
        } else {
            showRuntimePermissionDialog(missing)
        }
    }

    private fun beginLearnerFlow() {
        learnerFlowPending = true
        runtimePermissionsRequested = false
        continueLearnerFlow()
    }

    private fun continueLearnerFlow() {
        if (!learnerFlowPending || runtimeRequestPending) return

        val missing = missingRuntimePermissions()

        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = Settings.canDrawOverlays(this),
                runtimePermissionsRequested = runtimePermissionsRequested,
                missingRuntimePermissions = missing.isNotEmpty(),
            ),
        )

        when (step) {
            LearnerStartStep.RequestOverlayPermission -> showOverlayGuide()
            LearnerStartStep.RequestRuntimePermissions -> {
                runtimeRequestPending = true
                requestPermissions(missing.toTypedArray(), REQ_RUNTIME_PERMISSIONS)
            }
            LearnerStartStep.RequestRuntimePermissionSettings ->
                showRuntimePermissionDialog(missing)
            LearnerStartStep.RequestScreenCapture -> {
                dismissOverlayGuide()
                learnerFlowPending = false
                requestCapture()
            }
        }
    }

    private fun missingRuntimePermissions(): List<String> = buildList {
        if (checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            add(android.Manifest.permission.RECORD_AUDIO)
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            add(android.Manifest.permission.POST_NOTIFICATIONS)
        }
    }

    private fun showRuntimePermissionDialog(missing: List<String>) {
        if (runtimePermissionDialog?.isShowing == true || missing.isEmpty()) return

        val labels = missing.joinToString(getString(R.string.list_separator)) {
            when (it) {
                android.Manifest.permission.RECORD_AUDIO -> getString(R.string.permission_mic_label)
                android.Manifest.permission.POST_NOTIFICATIONS -> getString(R.string.permission_notif_label)
                else -> it
            }
        }
        val dialog = AlertDialog.Builder(this)
            .setTitle(getString(R.string.perm_dialog_title))
            .setMessage(getString(R.string.perm_dialog_message, labels))
            .setCancelable(false)
            .setPositiveButton(getString(R.string.perm_dialog_retry)) { _, _ ->
                runtimePermissionsRequested = false
                continueLearnerFlow()
            }
            .setNegativeButton(getString(R.string.perm_dialog_settings)) { _, _ ->
                openAppPermissionSettings()
            }
            .create()
        dialog.setOnDismissListener {
            if (runtimePermissionDialog === dialog) runtimePermissionDialog = null
        }
        runtimePermissionDialog = dialog
        dialog.show()
    }

    private fun openAppPermissionSettings() {
        startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            )
        )
    }

    private fun showOverlayGuide() {
        if (overlayDialog?.isShowing == true) return

        val dialog = Dialog(this)
        dialog.setContentView(R.layout.dialog_overlay_guide)
        dialog.setCancelable(false)
        Ui.styleBottomSheet(dialog, dialog.findViewById(R.id.overlayGuideSheet), 0.55f)
        dialog.findViewById<Button>(R.id.btnOpenOverlay).setOnClickListener {
            dialog.dismiss()
            openOverlaySettings()
        }
        dialog.findViewById<Button>(R.id.btnStopWithoutOverlay).setOnClickListener {
            learnerFlowPending = false
            dialog.dismiss()
        }
        dialog.setOnDismissListener {
            if (overlayDialog === dialog) overlayDialog = null
        }
        overlayDialog = dialog
        dialog.show()
        dialog.window?.setLayout(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT
        )
        dialog.findViewById<View>(R.id.overlayGuideSheet).requestApplyInsets()
    }

    private fun dismissOverlayGuide() {
        overlayDialog?.dismiss()
        overlayDialog = null
    }

    private fun openOverlaySettings() {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:$packageName")
        )
        try {
            startActivity(intent)
        } catch (_: Exception) {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
        }
    }

    private fun requestCapture() {
        val manager = getSystemService(MediaProjectionManager::class.java)
        val intent = if (Build.VERSION.SDK_INT >= 34) {
            manager.createScreenCaptureIntent(
                MediaProjectionConfig.createConfigForDefaultDisplay()
            )
        } else {
            manager.createScreenCaptureIntent()
        }
        startActivityForResult(intent, REQ_CAPTURE)
    }

    private fun handleEntryIntent(intent: Intent) {
        val requestCapture = intent.getBooleanExtra(EXTRA_REQUEST_CAPTURE, false)
        when {
            !ServerConfig.isConfigured(this) ->
                showServerConfig(
                    if (requestCapture) PendingAction.LEARNER else PendingAction.NONE,
                    firstRun = true
                )
            requestCapture -> findViewById<View>(R.id.btnLearner).post { beginLearnerFlow() }
        }
    }

    private fun showServerConfig(
        pendingAction: PendingAction,
        firstRun: Boolean = false
    ) {
        if (serverDialog?.isShowing == true) return

        val dialog = Dialog(this)
        dialog.setContentView(R.layout.dialog_server_config)
        dialog.setCanceledOnTouchOutside(true)
        Ui.styleBottomSheet(dialog, dialog.findViewById(R.id.serverSheet), 0.45f)

        val input = dialog.findViewById<EditText>(R.id.etServerUrl)
        val error = dialog.findViewById<TextView>(R.id.tvServerError)
        val title = dialog.findViewById<TextView>(R.id.tvServerTitle)
        val body = dialog.findViewById<TextView>(R.id.tvServerBody)
        val save = dialog.findViewById<Button>(R.id.btnServerSave)
        val cancel = dialog.findViewById<Button>(R.id.btnServerCancel)
        var editingCustom =
            ServerConfig.DEFAULT_URL.isBlank() || ServerConfig.hasCustomServer(this)

        fun renderMode() {
            error.visibility = View.GONE
            if (editingCustom) {
                title.text = getString(
                    if (firstRun) R.string.server_connect_title else R.string.server_settings_title
                )
                body.text = getString(
                    if (firstRun) R.string.server_body_open_source else R.string.server_body_custom
                )
                input.isEnabled = true
                input.alpha = 1f
                input.isLongClickable = true
                input.inputType =
                    android.text.InputType.TYPE_CLASS_TEXT or
                    android.text.InputType.TYPE_TEXT_VARIATION_URI
                input.setText(
                    if (ServerConfig.hasCustomServer(this)) {
                        ServerConfig.customServerUrl(this)
                    } else {
                        ""
                    }
                )
                input.requestFocus()
                input.setSelection(input.text.length)
                save.text = getString(
                    if (pendingAction == PendingAction.NONE) R.string.action_save else R.string.action_save_continue
                )
                cancel.text = getString(R.string.action_cancel)
            } else {
                title.text = getString(R.string.server_address_title)
                body.text = getString(R.string.server_builtin_body)
                input.setText("wss://••••••••••••••••")
                input.clearFocus()
                input.isEnabled = false
                input.alpha = 1f
                input.isLongClickable = false
                save.text = getString(R.string.server_settings_title)
                cancel.text = getString(R.string.action_close)
            }
        }

        save.setOnClickListener {
            if (!editingCustom) {
                editingCustom = true
                renderMode()
                return@setOnClickListener
            }

            val url = input.text.toString().trim()
            if (!url.startsWith("ws://") && !url.startsWith("wss://")) {
                error.text = getString(R.string.server_error_scheme)
                error.visibility = View.VISIBLE
                return@setOnClickListener
            }

            ServerConfig.save(this, url)
            IceConfig.reset()
            serverDialog?.dismiss()
            serverDialog = null
            Toast.makeText(this, getString(R.string.toast_server_saved), Toast.LENGTH_SHORT).show()
            when (pendingAction) {
                PendingAction.LEARNER -> beginLearnerFlow()
                PendingAction.TEACHER ->
                    startActivity(Intent(this, KeypadActivity::class.java))
                PendingAction.NONE -> Unit
            }
        }
        cancel.setOnClickListener {
            dialog.dismiss()
            serverDialog = null
        }
        dialog.setOnDismissListener {
            if (serverDialog === dialog) serverDialog = null
        }

        renderMode()
        serverDialog = dialog
        dialog.show()
        dialog.window?.setLayout(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT
        )
        dialog.findViewById<View>(R.id.serverSheet).requestApplyInsets()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putBoolean(STATE_LEARNER_FLOW_PENDING, learnerFlowPending)
        outState.putBoolean(STATE_RUNTIME_REQUESTED, runtimePermissionsRequested)
        outState.putBoolean(STATE_RUNTIME_REQUEST_PENDING, runtimeRequestPending)
        super.onSaveInstanceState(outState)
    }

    override fun onRestoreInstanceState(savedInstanceState: Bundle) {
        super.onRestoreInstanceState(savedInstanceState)
        learnerFlowPending = savedInstanceState.getBoolean(STATE_LEARNER_FLOW_PENDING)
        runtimePermissionsRequested = savedInstanceState.getBoolean(STATE_RUNTIME_REQUESTED)
        runtimeRequestPending = savedInstanceState.getBoolean(STATE_RUNTIME_REQUEST_PENDING)
    }

    companion object {
        const val EXTRA_REQUEST_CAPTURE = "request_learner_capture"
        private const val REQ_CAPTURE = 200
        private const val REQ_RUNTIME_PERMISSIONS = 201
        private const val STATE_LEARNER_FLOW_PENDING = "learner_flow_pending"
        private const val STATE_RUNTIME_REQUESTED = "runtime_permissions_requested"
        private const val STATE_RUNTIME_REQUEST_PENDING = "runtime_permissions_pending"
    }
}
