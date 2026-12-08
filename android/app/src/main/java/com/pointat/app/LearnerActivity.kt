package com.pointat.app

import android.Manifest
import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.annotation.TargetApi
import android.app.Activity
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.View
import android.widget.TextView
import android.widget.Toast

class LearnerActivity : Activity() {

    private lateinit var permissionView: View
    private lateinit var idView: View
    private lateinit var btnOverlay: TextView
    private lateinit var btnShare: TextView
    private lateinit var btnGenerate: TextView
    private lateinit var btnCopy: TextView
    private lateinit var tvId: TextView
    private lateinit var tvWaiting: TextView
    private lateinit var tvPermNote: TextView
    private lateinit var waitDot: View

    private var shareGranted = false
    private var currentId: String? = null
    private var dotAnimator: ObjectAnimator? = null

    private val idReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ScreenShareService.ACTION_ID -> {
                    val id = intent.getStringExtra(ScreenShareService.EXTRA_ID) ?: return
                    currentId = id
                    tvId.text = id.chunked(3).joinToString(" ")
                }
                ScreenShareService.ACTION_PAIRED -> {
                    tvWaiting.text = "家人已连上"
                    tvWaiting.setTextColor(getColor(R.color.green))
                    Toast.makeText(this@LearnerActivity, "家人已连上", Toast.LENGTH_SHORT).show()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_learner)
        Ui.creamBars(this)

        permissionView = findViewById(R.id.permissionView)
        idView = findViewById(R.id.idView)
        btnOverlay = findViewById(R.id.btnOverlay)
        btnShare = findViewById(R.id.btnShare)
        btnGenerate = findViewById(R.id.btnGenerate)
        btnCopy = findViewById(R.id.btnCopy)
        tvId = findViewById(R.id.tvId)
        tvWaiting = findViewById(R.id.tvWaiting)
        tvPermNote = findViewById(R.id.tvPermNote)
        waitDot = findViewById(R.id.waitDot)

        btnOverlay.setOnClickListener { openOverlaySettings() }
        btnShare.setOnClickListener { requestCapture() }
        btnGenerate.setOnClickListener { startFlow() }
        btnCopy.setOnClickListener { copyId() }
        findViewById<View>(R.id.btnCancel).setOnClickListener { stopShareAndFinish() }
        findViewById<View>(R.id.btnIdCancel).setOnClickListener { stopShareAndFinish() }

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
            requestPermissions(missing.toTypedArray(), REQ_PERMISSIONS)
        }

        updatePermissionUi()
    }

    override fun onStart() {
        super.onStart()
        val filter = IntentFilter().apply {
            addAction(ScreenShareService.ACTION_ID)
            addAction(ScreenShareService.ACTION_PAIRED)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(idReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(idReceiver, filter)
        }
    }

    override fun onStop() {
        try { unregisterReceiver(idReceiver) } catch (_: Exception) { }
        super.onStop()
    }

    override fun onResume() {
        super.onResume()
        if (ScreenShareService.isRunning) shareGranted = true
        updatePermissionUi()
    }

    private fun updatePermissionUi() {
        val canOverlay = Settings.canDrawOverlays(this)
        val sharing = shareGranted || ScreenShareService.isRunning

        btnOverlay.text = if (canOverlay) "已开启" else "去设置"
        btnOverlay.setTextColor(getColor(if (canOverlay) R.color.green else R.color.muted))

        btnShare.text = if (sharing) "已开启" else "开始"
        btnShare.setTextColor(getColor(if (sharing) R.color.green else R.color.ink))

        tvPermNote.visibility = if (canOverlay) View.GONE else View.VISIBLE
    }

    private fun openOverlaySettings() {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:$packageName")
        )
        try {
            startActivity(intent)
        } catch (e: Exception) {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
        }
    }

    private fun requestCapture() {
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "建议先开启悬浮窗，家人才画得出提示", Toast.LENGTH_LONG).show()
        }
        val manager = getSystemService(MediaProjectionManager::class.java)
        val intent = if (Build.VERSION.SDK_INT >= 34) {
            modernCaptureIntent(manager)
        } else {
            manager.createScreenCaptureIntent()
        }
        startActivityForResult(intent, REQ_CAPTURE)
    }

    @TargetApi(34)
    private fun modernCaptureIntent(manager: MediaProjectionManager): Intent {
        return manager.createScreenCaptureIntent(
            MediaProjectionConfig.createConfigForDefaultDisplay()
        )
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CAPTURE) return

        if (resultCode == RESULT_OK && data != null) {
            shareGranted = true
            val service = Intent(this, ScreenShareService::class.java).apply {
                action = ScreenShareService.ACTION_START
                putExtra(ScreenShareService.EXTRA_RESULT_CODE, resultCode)
                putExtra(ScreenShareService.EXTRA_RESULT_DATA, data)
            }
            startForegroundService(service)
            updatePermissionUi()
            Toast.makeText(this, "正在连接家人…", Toast.LENGTH_SHORT).show()
            revealId()
        } else {
            Toast.makeText(this, "没有共享屏幕，无法继续", Toast.LENGTH_SHORT).show()
        }
    }

    private fun startFlow() {
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "先把「显示在其它应用上层」打开，再点一次", Toast.LENGTH_LONG).show()
            openOverlaySettings()
            return
        }
        if (!shareGranted && !ScreenShareService.isRunning) {
            requestCapture()
            return
        }
        revealId()
    }

    private fun revealId() {
        val id = ScreenShareService.currentId
        currentId = id
        tvId.text = id?.chunked(3)?.joinToString(" ") ?: "……"

        permissionView.visibility = View.GONE
        idView.visibility = View.VISIBLE

        dotAnimator?.cancel()
        dotAnimator = ObjectAnimator.ofFloat(waitDot, View.ALPHA, 1f, 0.2f).apply {
            duration = 700
            repeatMode = ValueAnimator.REVERSE
            repeatCount = ValueAnimator.INFINITE
            start()
        }

        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "悬浮窗未开启，家人暂时画不出提示", Toast.LENGTH_LONG).show()
        }
    }

    private fun copyId() {
        val id = currentId ?: run {
            Toast.makeText(this, "数字还没出来，稍等一下", Toast.LENGTH_SHORT).show()
            return
        }
        val clipboard = getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(ClipData.newPlainText("指一下数字", id))
        Toast.makeText(this, "数字已复制", Toast.LENGTH_SHORT).show()
        btnCopy.text = "已复制"
        btnCopy.setTextColor(getColor(R.color.green))
        btnCopy.postDelayed({
            btnCopy.text = "复制数字"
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

    private companion object {
        const val REQ_CAPTURE = 200
        const val REQ_PERMISSIONS = 201
    }
}
