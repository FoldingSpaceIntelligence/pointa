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

        if (!ServerConfig.isConfigured(this)) {
            showServerConfig(PendingAction.NONE, firstRun = true)
        }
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
        val save = dialog.findViewById<Button>(R.id.btnServerSave)
        val cancel = dialog.findViewById<Button>(R.id.btnServerCancel)

        input.setText(ServerConfig.wsUrl(this))
        dialog.findViewById<TextView>(R.id.tvServerTitle).text =
            if (firstRun) "连接自建服务器" else "服务器地址"
        dialog.findViewById<TextView>(R.id.tvServerBody).text =
            if (firstRun) {
                "开源版不内置服务器。两台手机需要填写同一个信令地址。"
            } else {
                "修改后，下一次共享会使用新地址。两台手机必须填写同一个服务器。"
            }
        save.text = if (pendingAction == PendingAction.NONE) "保存" else "保存并继续"

        save.setOnClickListener {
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

        serverDialog = dialog
        dialog.show()
        dialog.window?.setLayout(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT
        )
    }

    private companion object {
        const val REQ_CAPTURE = 200
    }
}
