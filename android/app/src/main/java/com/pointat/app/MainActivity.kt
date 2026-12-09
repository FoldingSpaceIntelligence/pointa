package com.pointat.app

import android.Manifest
import android.app.Activity
import android.app.AlertDialog
import android.app.Dialog
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private enum class SheetMode { NONE, SETUP, SHARE }

    private var learnerSheet: Dialog? = null
    private var sheetMode = SheetMode.NONE

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        Ui.creamBars(this)

        findViewById<View>(R.id.btnLearner).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig()
                return@setOnClickListener
            }
            showLearnerEntry()
        }
        findViewById<View>(R.id.btnTeacher).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig()
                return@setOnClickListener
            }
            startActivity(Intent(this, KeypadActivity::class.java))
        }

        // 隐藏的调试入口：长按 logo 设置服务器地址（局域网/公网切换不用重新打包）
        findViewById<View>(R.id.wordmark).setOnLongClickListener {
            showServerConfig()
            true
        }

        if (!ServerConfig.isConfigured(this)) {
            showServerConfig(firstRun = true)
        }
    }

    override fun onResume() {
        super.onResume()
        if (sheetMode == SheetMode.SETUP && learnerSheet?.isShowing == true) {
            showSetupSheet()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_LEARNER_PERMISSIONS && sheetMode == SheetMode.SETUP) {
            showSetupSheet()
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CAPTURE) return

        if (resultCode == RESULT_OK && data != null) {
            val service = Intent(this, ScreenShareService::class.java).apply {
                action = ScreenShareService.ACTION_START
                putExtra(ScreenShareService.EXTRA_RESULT_CODE, resultCode)
                putExtra(ScreenShareService.EXTRA_RESULT_DATA, data)
            }
            startForegroundService(service)
            startActivity(Intent(this, LearnerActivity::class.java))
        } else {
            Toast.makeText(this, "还没有开始共享，可以再试一次", Toast.LENGTH_SHORT).show()
            showShareSheet()
        }
    }

    private fun showLearnerEntry() {
        if (LearnerSetup.needsSetup(this)) {
            showSetupSheet()
        } else {
            showShareSheet()
        }
    }

    private fun showSetupSheet() {
        val dialog = createLearnerSheet()
        sheetMode = SheetMode.SETUP

        val runtimeReady = LearnerSetup.hasRuntimePermissions(this)
        val overlayReady = LearnerSetup.hasOverlayPermission(this)
        val allReady = runtimeReady && overlayReady

        dialog.findViewById<TextView>(R.id.tvSheetTitle).text = "开始前，先开启必需权限"
        dialog.findViewById<TextView>(R.id.tvSheetBody).text =
            "只需设置一次。之后每次点「我不会」，确认开始共享就可以。"
        dialog.findViewById<View>(R.id.setupRows).visibility = View.VISIBLE
        dialog.findViewById<TextView>(R.id.tvRuntimeStatus).apply {
            text = if (runtimeReady) "已允许" else "需要允许"
            setTextColor(getColor(if (runtimeReady) R.color.green else R.color.muted))
        }
        dialog.findViewById<TextView>(R.id.tvOverlayStatus).apply {
            text = if (overlayReady) "已开启" else "需要开启"
            setTextColor(getColor(if (overlayReady) R.color.green else R.color.muted))
        }
        dialog.findViewById<TextView>(R.id.tvSheetNote).text =
            "麦克风用于和家人通话，通知用于显示共享状态。"

        dialog.findViewById<Button>(R.id.btnSheetPrimary).apply {
            text = when {
                !runtimeReady -> "继续设置"
                !overlayReady -> "开启悬浮窗"
                else -> "开始远程指点"
            }
            setOnClickListener {
                when {
                    !runtimeReady -> requestRuntimePermissions()
                    !overlayReady -> openOverlaySettings()
                    else -> {
                        LearnerSetup.markCompleted(this@MainActivity)
                        showShareSheet()
                    }
                }
            }
        }
        dialog.findViewById<Button>(R.id.btnSheetSecondary).apply {
            text = "暂不"
            setOnClickListener { dialog.dismiss() }
        }
    }

    private fun showShareSheet() {
        val dialog = createLearnerSheet()
        sheetMode = SheetMode.SHARE

        dialog.findViewById<TextView>(R.id.tvSheetTitle).text = "开始远程指点"
        dialog.findViewById<TextView>(R.id.tvSheetBody).text =
            "家人能看到你的屏幕，和你说话，并在屏幕上画圈或点一下；不能点击或控制你的手机。"
        dialog.findViewById<View>(R.id.setupRows).visibility = View.GONE
        dialog.findViewById<TextView>(R.id.tvSheetNote).text =
            "你随时可以点「结束」。接下来，Android 还会再确认一次是否共享整个屏幕。"

        dialog.findViewById<Button>(R.id.btnSheetPrimary).apply {
            text = "现在开始共享"
            setOnClickListener {
                if (!LearnerSetup.hasOverlayPermission(this@MainActivity)) {
                    showSetupSheet()
                    return@setOnClickListener
                }
                dialog.dismiss()
                requestCapture()
            }
        }
        dialog.findViewById<Button>(R.id.btnSheetSecondary).apply {
            text = "暂不"
            setOnClickListener { dialog.dismiss() }
        }
    }

    private fun createLearnerSheet(): Dialog {
        learnerSheet?.dismiss()
        val dialog = Dialog(this)
        dialog.setContentView(R.layout.dialog_learner_start)
        dialog.window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            addFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND)
            setDimAmount(0.45f)
            setGravity(Gravity.BOTTOM)
        }
        dialog.setOnDismissListener {
            if (learnerSheet === dialog) {
                learnerSheet = null
                sheetMode = SheetMode.NONE
            }
        }
        learnerSheet = dialog
        dialog.show()
        dialog.window?.setLayout(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT
        )
        return dialog
    }

    private fun requestRuntimePermissions() {
        val missing = mutableListOf<String>()
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            missing.add(Manifest.permission.RECORD_AUDIO)
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        if (missing.isEmpty()) {
            showSetupSheet()
        } else {
            requestPermissions(missing.toTypedArray(), REQ_LEARNER_PERMISSIONS)
        }
    }

    private fun openOverlaySettings() {
        Toast.makeText(
            this,
            "在设置里找到「指一下」，打开“显示在其他应用上层”",
            Toast.LENGTH_LONG
        ).show()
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

    private fun showServerConfig(firstRun: Boolean = false) {
        val pad = (20 * resources.displayMetrics.density).toInt()
        val input = EditText(this).apply {
            setText(ServerConfig.wsUrl(this@MainActivity))
            hint = "wss://signal.example.com"
            setSingleLine(true)
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI
        }
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, pad / 2, pad, 0)
            addView(input)
        }

        AlertDialog.Builder(this)
            .setTitle(if (firstRun) "先设置服务器地址" else "服务器地址")
            .setMessage(
                if (firstRun) {
                    "开源版不带官方服务器。请填你自建的信令地址（两台手机填同一个）。"
                } else {
                    "两台手机要填同一个地址。改完下次通话生效。"
                }
            )
            .setView(container)
            .setPositiveButton("保存") { _, _ ->
                val url = input.text.toString().trim()
                if (!url.startsWith("ws://") && !url.startsWith("wss://")) {
                    Toast.makeText(this, "要以 ws:// 或 wss:// 开头", Toast.LENGTH_LONG).show()
                } else {
                    ServerConfig.save(this, url)
                    IceConfig.reset()
                    Toast.makeText(this, "已保存，下次通话生效", Toast.LENGTH_LONG).show()
                }
            }
            .setNegativeButton("取消", null)
            .show()
    }

    private companion object {
        const val REQ_LEARNER_PERMISSIONS = 201
        const val REQ_CAPTURE = 200
    }
}
