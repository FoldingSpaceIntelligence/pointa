package com.pointat.app

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.os.Bundle
import android.text.InputType
import android.view.View
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.Toast

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        Ui.creamBars(this)

        findViewById<View>(R.id.btnLearner).setOnClickListener {
            if (!ServerConfig.isConfigured(this)) {
                showServerConfig()
                return@setOnClickListener
            }
            startActivity(Intent(this, LearnerActivity::class.java))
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
}
