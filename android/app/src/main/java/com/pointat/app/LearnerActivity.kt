package com.pointat.app

import android.Manifest
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.app.Activity
import android.app.Dialog
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.animation.AnimationUtils
import android.widget.Button
import android.widget.TextView
import android.widget.Toast
import android.widget.ViewFlipper

class LearnerActivity : Activity() {

    private lateinit var tvId: TextView
    private lateinit var tvWaiting: TextView
    private lateinit var btnCopy: Button
    private lateinit var btnHome: Button
    private lateinit var btnRequestAgain: Button
    private lateinit var btnBack: Button
    private lateinit var waitDot: View

    private var projectionResultCode = RESULT_CANCELED
    private var projectionResultData: Intent? = null
    private var currentId: String? = null
    private var paired = false
    private var ended = false
    private var serviceStarted = false
    private var runtimeRequestPending = false
    private var micDenied = false
    private var dotAnimator: ObjectAnimator? = null

    private var overlayDialog: Dialog? = null
    private var guideFlipper: ViewFlipper? = null
    private var guideDots: List<View> = emptyList()
    private val guideHandler = Handler(Looper.getMainLooper())
    private var guideAdvance: Runnable? = null

    private val idReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ScreenShareService.ACTION_ID -> {
                    val id = intent.getStringExtra(ScreenShareService.EXTRA_ID) ?: return
                    showId(id)
                }
                ScreenShareService.ACTION_PAIRED -> {
                    showConnectedActions()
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
        btnHome = findViewById(R.id.btnHome)
        btnRequestAgain = findViewById(R.id.btnRequestAgain)
        btnBack = findViewById(R.id.btnIdCancel)
        waitDot = findViewById(R.id.waitDot)

        projectionResultCode = intent.getIntExtra(EXTRA_RESULT_CODE, RESULT_CANCELED)
        @Suppress("DEPRECATION")
        projectionResultData = intent.getParcelableExtra(EXTRA_RESULT_DATA)
        if (projectionResultCode != RESULT_OK || projectionResultData == null) {
            Toast.makeText(this, "没有获得屏幕共享授权", Toast.LENGTH_SHORT).show()
            finish()
            return
        }

        btnCopy.setOnClickListener { copyId() }
        btnHome.setOnClickListener { goToPhoneHome() }
        btnRequestAgain.setOnClickListener { requestHelpAgain() }
        btnBack.setOnClickListener {
            if (ended) closeApp() else stopShareAndFinish()
        }

        showOverlayBlocked()
        if (Settings.canDrawOverlays(this)) {
            ScreenShareService.currentId?.let(::showId)
        }
    }

    override fun onStart() {
        super.onStart()
        if (ScreenShareService.isRunning) setRoomVisible(true)

        val filter = IntentFilter().apply {
            addAction(ScreenShareService.ACTION_ID)
            addAction(ScreenShareService.ACTION_PAIRED)
            addAction(ScreenShareService.ACTION_ENDED)
            addAction(ScreenShareService.ACTION_ERROR)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(idReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(idReceiver, filter)
        }
        if (ScreenShareService.isConnected) showConnectedActions()
    }

    override fun onResume() {
        super.onResume()
        if (ended || runtimeRequestPending) return

        if (!Settings.canDrawOverlays(this)) {
            showOverlayGuide()
        } else {
            dismissOverlayGuide()
            continueStartFlow()
        }
    }

    override fun onStop() {
        try { unregisterReceiver(idReceiver) } catch (_: Exception) { }
        if (ScreenShareService.isRunning) setRoomVisible(false)
        super.onStop()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQ_RUNTIME_PERMISSIONS) return
        runtimeRequestPending = false
        micDenied = checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        startScreenShare()
    }

    private fun continueStartFlow() {
        if (ended || serviceStarted || runtimeRequestPending) return

        if (!Settings.canDrawOverlays(this)) {
            showOverlayBlocked()
            showOverlayGuide()
            return
        }

        val missing = mutableListOf<String>()
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            missing.add(Manifest.permission.RECORD_AUDIO)
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS)
        }

        if (missing.isNotEmpty()) {
            runtimeRequestPending = true
            prepareRoom()
            requestPermissions(missing.toTypedArray(), REQ_RUNTIME_PERMISSIONS)
        } else {
            micDenied = false
            startScreenShare()
        }
    }

    private fun startScreenShare() {
        if (ended || serviceStarted) return
        val resultData = projectionResultData ?: run {
            showEnded("屏幕共享授权已失效")
            return
        }

        prepareRoom()
        tvWaiting.text = "正在生成房间号…"
        startForegroundService(
            Intent(this, ScreenShareService::class.java).apply {
                action = ScreenShareService.ACTION_START
                putExtra(ScreenShareService.EXTRA_RESULT_CODE, projectionResultCode)
                putExtra(ScreenShareService.EXTRA_RESULT_DATA, resultData)
            }
        )
        serviceStarted = true
        tvWaiting.postDelayed({ if (!ended) setRoomVisible(true) }, 350)
    }

    private fun prepareRoom() {
        tvId.text = "正在生成…"
        tvId.textSize = 48f
        tvWaiting.text = "正在准备房间…"
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.GONE
        btnBack.text = "取消并停止共享"
    }

    private fun showOverlayBlocked() {
        if (serviceStarted || ended) return
        tvId.text = "先开启悬浮窗"
        tvId.textSize = 24f
        tvWaiting.text = "手动开启后才能生成房间号"
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.GONE
        btnBack.text = "停止共享并返回"
    }

    private fun showOverlayGuide() {
        if (overlayDialog?.isShowing == true) return

        val dialog = Dialog(this)
        dialog.setContentView(R.layout.dialog_overlay_guide)
        dialog.setCancelable(false)
        dialog.window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            addFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND)
            setDimAmount(0.55f)
            setGravity(Gravity.BOTTOM)
        }

        guideFlipper = dialog.findViewById<ViewFlipper>(R.id.guideFlipper).apply {
            inAnimation = AnimationUtils.loadAnimation(this@LearnerActivity, R.anim.guide_in)
            outAnimation = AnimationUtils.loadAnimation(this@LearnerActivity, R.anim.guide_out)
            displayedChild = 0
        }
        guideDots = listOf(
            dialog.findViewById(R.id.guideDot1),
            dialog.findViewById(R.id.guideDot2),
            dialog.findViewById(R.id.guideDot3)
        )
        updateGuideDots(0)
        startGuideAnimation()

        dialog.findViewById<Button>(R.id.btnOpenOverlay).setOnClickListener {
            Toast.makeText(
                this,
                "在设置里找到「指一下」，打开显示在上层的开关",
                Toast.LENGTH_LONG
            ).show()
            dialog.dismiss()
            openOverlaySettings()
        }
        dialog.findViewById<Button>(R.id.btnStopWithoutOverlay).setOnClickListener {
            stopShareAndFinish()
        }
        dialog.setOnDismissListener {
            stopGuideAnimation()
            if (overlayDialog === dialog) overlayDialog = null
        }

        overlayDialog = dialog
        dialog.show()
        dialog.window?.setLayout(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT
        )
    }

    private fun dismissOverlayGuide() {
        overlayDialog?.dismiss()
        overlayDialog = null
        stopGuideAnimation()
    }

    private fun startGuideAnimation() {
        stopGuideAnimation()
        val advance = object : Runnable {
            override fun run() {
                val flipper = guideFlipper ?: return
                if (overlayDialog?.isShowing != true) return
                flipper.showNext()
                updateGuideDots(flipper.displayedChild)
                guideHandler.postDelayed(this, 3000)
            }
        }
        guideAdvance = advance
        guideHandler.postDelayed(advance, 3000)
    }

    private fun stopGuideAnimation() {
        guideAdvance?.let { guideHandler.removeCallbacks(it) }
        guideAdvance = null
    }

    private fun updateGuideDots(index: Int) {
        guideDots.forEachIndexed { i, dot ->
            dot.setBackgroundResource(
                if (i == index) R.drawable.bg_dot_active else R.drawable.bg_dot_inactive
            )
        }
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

    private fun showId(id: String) {
        if (ended) return
        dismissOverlayGuide()
        currentId = id
        tvId.text = id.chunked(3).joinToString(" ")
        tvId.textSize = 48f
        btnCopy.visibility = View.VISIBLE
        btnRequestAgain.visibility = View.GONE
        btnHome.visibility = if (paired || ScreenShareService.isConnected) View.VISIBLE else View.GONE
        if (!paired) {
            tvWaiting.text =
                if (micDenied) "等家人输入房间号（麦克风未开启）" else "等家人输入房间号"
            tvWaiting.setTextColor(getColor(R.color.muted))
            startWaitingDot()
        }
    }

    private fun showConnectedActions() {
        paired = true
        dotAnimator?.cancel()
        waitDot.alpha = 1f
        tvWaiting.text = "家人已连上，可以切回要操作的 App"
        tvWaiting.setTextColor(getColor(R.color.green))
        btnHome.visibility = View.VISIBLE
        btnRequestAgain.visibility = View.GONE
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
        tvWaiting.text = "可以再次请求帮助，或关闭应用"
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.VISIBLE
        btnBack.text = "关闭应用"
        dismissOverlayGuide()
    }

    private fun goToPhoneHome() {
        startActivity(
            Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_HOME)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }

    private fun requestHelpAgain() {
        ended = true
        dismissOverlayGuide()
        ScreenShareService.stop(this)
        startActivity(
            Intent(this, MainActivity::class.java)
                .putExtra(MainActivity.EXTRA_REQUEST_CAPTURE, true)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        )
        finish()
    }

    private fun closeApp() {
        ended = true
        dismissOverlayGuide()
        ScreenShareService.stop(this)
        finishAffinity()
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
        ended = true
        dismissOverlayGuide()
        ScreenShareService.stop(this)
        finish()
    }

    @Suppress("DEPRECATION")
    override fun onBackPressed() {
        stopShareAndFinish()
    }

    override fun onDestroy() {
        dotAnimator?.cancel()
        stopGuideAnimation()
        super.onDestroy()
    }

    companion object {
        const val EXTRA_RESULT_CODE = "projection_result_code"
        const val EXTRA_RESULT_DATA = "projection_result_data"
        private const val REQ_RUNTIME_PERMISSIONS = 301
    }
}
