package com.pointat.app

import android.app.Activity
import android.app.Dialog
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private enum class PendingAction { NONE, LEARNER, TEACHER }

    private var serverDialog: Dialog? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        Ui.creamBars(this)

        findViewById<TextView>(R.id.tvVersion).text = "指一下 v${BuildConfig.VERSION_NAME}"

        findViewById<View>(R.id.btnLearner).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig(PendingAction.LEARNER)
                return@setOnClickListener
            }
            requestCapture()
        }
        findViewById<View>(R.id.btnTeacher).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig(PendingAction.TEACHER)
                return@setOnClickListener
            }
            startActivity(Intent(this, KeypadActivity::class.java))
        }

        // Hidden developer entry for switching between local and self-hosted servers.
        findViewById<View>(R.id.wordmark).setOnLongClickListener {
            showServerConfig(PendingAction.NONE)
            true
        }

        handleEntryIntent(intent)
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
            startActivity(
                Intent(this, LearnerActivity::class.java)
                    .putExtra(LearnerActivity.EXTRA_RESULT_CODE, resultCode)
                    .putExtra(LearnerActivity.EXTRA_RESULT_DATA, data)
            )
        } else {
            Toast.makeText(this, "已取消共享", Toast.LENGTH_SHORT).show()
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
            requestCapture -> findViewById<View>(R.id.btnLearner).post { requestCapture() }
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
        dialog.window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            addFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND)
            setDimAmount(0.45f)
            setGravity(Gravity.BOTTOM)
        }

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
                title.text = if (firstRun) "连接自建服务器" else "设置自定义服务器"
                body.text = if (firstRun) {
                    "开源版不内置服务器。两台手机需要填写同一个信令地址。"
                } else {
                    "当前使用你自己设置的服务器。两台手机必须填写同一个地址。"
                }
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
                save.text = if (pendingAction == PendingAction.NONE) "保存" else "保存并继续"
                cancel.text = "取消"
            } else {
                title.text = "服务器地址"
                body.text = "当前使用 App 内置服务器，地址已隐藏。普通用户无需修改。"
                input.setText("wss://••••••••••••••••")
                input.clearFocus()
                input.isEnabled = false
                input.alpha = 1f
                input.isLongClickable = false
                save.text = "设置自定义服务器"
                cancel.text = "关闭"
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
                error.text = "地址需要以 ws:// 或 wss:// 开头"
                error.visibility = View.VISIBLE
                return@setOnClickListener
            }

            ServerConfig.save(this, url)
            IceConfig.reset()
            serverDialog?.dismiss()
            serverDialog = null
            Toast.makeText(this, "服务器地址已保存", Toast.LENGTH_SHORT).show()
            when (pendingAction) {
                PendingAction.LEARNER -> requestCapture()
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
    }

    companion object {
        const val EXTRA_REQUEST_CAPTURE = "request_learner_capture"
        private const val REQ_CAPTURE = 200
    }
}
