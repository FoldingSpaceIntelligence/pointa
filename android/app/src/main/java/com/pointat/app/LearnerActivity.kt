package com.pointat.app

import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.app.Activity
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import android.view.View
import android.widget.Button
import android.widget.TextView
import android.widget.Toast

/**
 * Room screen shown after Android has approved screen sharing for this session.
 * Permissions and start-sharing confirmation live on MainActivity, so repeat use
 * goes directly from the home sheet to this room.
 */
class LearnerActivity : Activity() {

    private lateinit var tvId: TextView
    private lateinit var tvWaiting: TextView
    private lateinit var btnCopy: Button
    private lateinit var btnBack: Button
    private lateinit var waitDot: View

    private var currentId: String? = null
    private var paired = false
    private var ended = false
    private var dotAnimator: ObjectAnimator? = null

    private val idReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ScreenShareService.ACTION_ID -> {
                    val id = intent.getStringExtra(ScreenShareService.EXTRA_ID) ?: return
                    showId(id)
                }
                ScreenShareService.ACTION_PAIRED -> {
                    paired = true
                    dotAnimator?.cancel()
                    waitDot.alpha = 1f
                    tvWaiting.text = "家人已连上，可以切回要操作的 App"
                    tvWaiting.setTextColor(getColor(R.color.green))
                }
                ScreenShareService.ACTION_ENDED -> {
                    showEnded("本次帮助已结束")
                }
                ScreenShareService.ACTION_ERROR -> {
                    val code = intent.getStringExtra(ScreenShareService.EXTRA_ERROR_CODE)
                    showEnded(if (code == "connection_closed") "无法连接服务器" else "房间号生成失败")
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_learner)
        Ui.creamBars(this)

        tvId = findViewById(R.id.tvId)
        tvWaiting = findViewById(R.id.tvWaiting)
        btnCopy = findViewById(R.id.btnCopy)
        btnBack = findViewById(R.id.btnIdCancel)
        waitDot = findViewById(R.id.waitDot)

        btnCopy.setOnClickListener { copyId() }
        btnBack.setOnClickListener { stopShareAndFinish() }

        ScreenShareService.currentId?.let(::showId)
    }

    override fun onStart() {
        super.onStart()
        setRoomVisible(true)
        val filter = IntentFilter().apply {
            addAction(ScreenShareService.ACTION_ID)
            addAction(ScreenShareService.ACTION_PAIRED)
            addAction(ScreenShareService.ACTION_ENDED)
            addAction(ScreenShareService.ACTION_ERROR)
        }
        if (android.os.Build.VERSION.SDK_INT >= 33) {
            registerReceiver(idReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(idReceiver, filter)
        }
    }

    override fun onStop() {
        try { unregisterReceiver(idReceiver) } catch (_: Exception) { }
        setRoomVisible(false)
        super.onStop()
    }

    private fun showId(id: String) {
        if (ended) return
        currentId = id
        tvId.text = id.chunked(3).joinToString(" ")
        btnCopy.visibility = View.VISIBLE
        if (!paired) {
            tvWaiting.text = "等家人输入房间号"
            startWaitingDot()
        }
    }

    private fun setRoomVisible(visible: Boolean) {
        if (!ScreenShareService.isRunning) return
        startService(
            Intent(this, ScreenShareService::class.java)
                .setAction(ScreenShareService.ACTION_SET_ROOM_VISIBLE)
                .putExtra(ScreenShareService.EXTRA_ROOM_VISIBLE, visible)
        )
    }

    private fun startWaitingDot() {
        dotAnimator?.cancel()
        waitDot.alpha = 1f
        dotAnimator = ObjectAnimator.ofFloat(waitDot, View.ALPHA, 1f, 0.2f).apply {
            duration = 700
            repeatMode = ValueAnimator.REVERSE
            repeatCount = ValueAnimator.INFINITE
            start()
        }
    }

    private fun showEnded(message: String) {
        if (ended) return
        ended = true
        dotAnimator?.cancel()
        tvId.text = message
        tvId.textSize = 24f
        tvWaiting.text = "点下方按钮返回首页"
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnBack.text = "返回首页"
    }

    private fun copyId() {
        val id = currentId ?: run {
            Toast.makeText(this, "房间号还在生成，稍等一下", Toast.LENGTH_SHORT).show()
            return
        }
        val clipboard = getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(ClipData.newPlainText("指一下房间号", id))
        Toast.makeText(this, "房间号已复制", Toast.LENGTH_SHORT).show()
        btnCopy.text = "已复制"
        btnCopy.setTextColor(getColor(R.color.green))
        btnCopy.postDelayed({
            btnCopy.text = "复制房间号"
            btnCopy.setTextColor(getColor(R.color.ink))
        }, 1600)
    }

    private fun stopShareAndFinish() {
        ScreenShareService.stop(this)
        finish()
    }

    @Suppress("DEPRECATION")
    override fun onBackPressed() {
        if (ScreenShareService.isRunning) ScreenShareService.stop(this)
        super.onBackPressed()
    }

    override fun onDestroy() {
        dotAnimator?.cancel()
        super.onDestroy()
    }
}
