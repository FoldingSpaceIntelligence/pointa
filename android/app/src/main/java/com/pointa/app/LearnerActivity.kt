package com.pointa.app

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
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.view.animation.AnimationUtils
import android.widget.Button
import android.widget.TextView
import android.widget.Toast
import android.widget.ViewFlipper

class LearnerActivity : Activity() {

    private lateinit var tvRoomTitle: TextView
    private lateinit var tvRoomSubtitle: TextView
    private lateinit var tvId: TextView
    private lateinit var tvWaiting: TextView
    private lateinit var btnCopy: Button
    private lateinit var btnShare: Button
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
    private var startRequested = false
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
                ScreenShareService.ACTION_STARTED -> {
                    startRequested = false
                    serviceStarted = true
                    tvWaiting.text = getString(R.string.learner_creating)
                }
                ScreenShareService.ACTION_ENDED -> {
                    startRequested = false
                    serviceStarted = false
                    Toast.makeText(
                        this@LearnerActivity,
                        getString(R.string.ended_peer_toast),
                        Toast.LENGTH_SHORT
                    ).show()
                    returnHome()
                }
                ScreenShareService.ACTION_ERROR -> {
                    startRequested = false
                    val code = intent.getStringExtra(ScreenShareService.EXTRA_ERROR_CODE)
                    val message = when (code) {
                        "connection_closed" -> getString(R.string.err_connection_closed)
                        "foreground_start_failed" -> getString(R.string.err_share_start_failed)
                        "rtc_init_failed" -> getString(R.string.err_rtc_init_failed)
                        else -> getString(R.string.err_room_code_failed)
                    }
                    showEnded(message)
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_learner)
        Ui.creamBars(this)

        tvRoomTitle = findViewById(R.id.tvRoomTitle)
        tvRoomSubtitle = findViewById(R.id.tvRoomSubtitle)
        tvId = findViewById(R.id.tvId)
        tvWaiting = findViewById(R.id.tvWaiting)
        btnCopy = findViewById(R.id.btnCopy)
        btnShare = findViewById(R.id.btnShare)
        btnHome = findViewById(R.id.btnHome)
        btnRequestAgain = findViewById(R.id.btnRequestAgain)
        btnBack = findViewById(R.id.btnIdCancel)
        waitDot = findViewById(R.id.waitDot)

        projectionResultCode = intent.getIntExtra(EXTRA_RESULT_CODE, RESULT_CANCELED)
        @Suppress("DEPRECATION")
        projectionResultData = intent.getParcelableExtra(EXTRA_RESULT_DATA)
        serviceStarted = savedInstanceState?.getBoolean(STATE_SERVICE_STARTED) ?: false
        startRequested = savedInstanceState?.getBoolean(STATE_START_REQUESTED) ?: false
        paired = savedInstanceState?.getBoolean(STATE_PAIRED) ?: false
        ended = savedInstanceState?.getBoolean(STATE_ENDED) ?: false
        if (projectionResultCode != RESULT_OK || projectionResultData == null) {
            Toast.makeText(this, getString(R.string.toast_no_share_permission), Toast.LENGTH_SHORT).show()
            finish()
            return
        }
        micDenied = checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED

        btnCopy.setOnClickListener { copyId() }
        btnShare.setOnClickListener { shareId() }
        btnHome.setOnClickListener { goToPhoneHome() }
        btnRequestAgain.setOnClickListener { requestHelpAgain() }
        btnBack.setOnClickListener {
            if (ended) returnHome() else stopShareAndFinish()
        }

        prepareRoom()
        if (ended) {
            showEnded(getString(R.string.ended_default))
        } else if (Settings.canDrawOverlays(this)) {
            ScreenShareService.currentId?.let(::showId)
        }
    }

    override fun onStart() {
        super.onStart()
        if (ScreenShareService.isRunning) setRoomVisible(true)

        val filter = IntentFilter().apply {
            addAction(ScreenShareService.ACTION_ID)
            addAction(ScreenShareService.ACTION_PAIRED)
            addAction(ScreenShareService.ACTION_STARTED)
            addAction(ScreenShareService.ACTION_ENDED)
            addAction(ScreenShareService.ACTION_ERROR)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(idReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(idReceiver, filter)
        }
        if (ScreenShareService.isConnected || ScreenShareService.isPaired) {
            showConnectedActions()
        }
        if (serviceStarted && !ScreenShareService.isRunning) {
            showEnded(getString(R.string.ended_share_stopped))
        }
    }

    override fun onResume() {
        super.onResume()
        if (ended || startRequested) return
        if (ScreenShareService.isRunning) {
            serviceStarted = true
            ScreenShareService.currentId?.let(::showId)
            return
        }
        if (serviceStarted && !ScreenShareService.isRunning) {
            showEnded(getString(R.string.ended_share_stopped))
            return
        }

        if (!Settings.canDrawOverlays(this)) {
            showOverlayGuide()
        } else {
            dismissOverlayGuide()
            startScreenShare()
        }
    }

    override fun onStop() {
        try { unregisterReceiver(idReceiver) } catch (_: Exception) { }
        if (ScreenShareService.isRunning) setRoomVisible(false)
        super.onStop()
    }

    private fun startScreenShare() {
        if (ended || serviceStarted || startRequested) return
        val resultData = projectionResultData ?: run {
            showEnded(getString(R.string.ended_permission_expired))
            return
        }

        prepareRoom()
        tvWaiting.text = getString(R.string.learner_creating)
        startRequested = true
        try {
            startForegroundService(
                Intent(this, ScreenShareService::class.java).apply {
                    action = ScreenShareService.ACTION_START
                    putExtra(ScreenShareService.EXTRA_RESULT_CODE, projectionResultCode)
                    putExtra(ScreenShareService.EXTRA_RESULT_DATA, resultData)
                }
            )
        } catch (_: Exception) {
            startRequested = false
            showEnded(getString(R.string.err_share_start_failed))
        }
    }

    private fun prepareRoom() {
        tvRoomTitle.text = getString(R.string.preparing_title)
        chrome(stopIcon = true, dot = R.drawable.bg_dot_amber)
        tvId.textSize = 24f
        tvRoomSubtitle.text = getString(R.string.preparing_sub)
        tvId.text = getString(R.string.learner_code_placeholder)
        tvId.textSize = 46f
        tvWaiting.text = getString(R.string.preparing_room)
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.GONE
        btnBack.text = getString(R.string.learner_stop_sharing)
    }

    private fun showOverlayBlocked() {
        if (serviceStarted || ended) return
        tvRoomTitle.text = getString(R.string.overlay_first_title)
        chrome(stopIcon = true, dot = R.drawable.bg_dot_amber)
        tvId.textSize = 24f
        tvRoomSubtitle.text = getString(R.string.overlay_first_sub)
        tvId.text = getString(R.string.overlay_first_id)
        tvId.textSize = 24f
        tvWaiting.text = getString(R.string.overlay_first_wait)
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.GONE
        btnBack.text = getString(R.string.learner_stop_and_back)
    }

    private fun showOverlayGuide() {
        if (overlayDialog?.isShowing == true) return

        val dialog = Dialog(this)
        dialog.setContentView(R.layout.dialog_overlay_guide)
        dialog.setCancelable(false)
        Ui.styleBottomSheet(dialog, dialog.findViewById(R.id.overlayGuideSheet), 0.55f)

        guideFlipper = dialog.findViewById<ViewFlipper>(R.id.guideFlipper).apply {
            inAnimation = AnimationUtils.loadAnimation(this@LearnerActivity, R.anim.guide_in)
            outAnimation = AnimationUtils.loadAnimation(this@LearnerActivity, R.anim.guide_out)
            displayedChild = 0
        }
        val guideDotRow = dialog.findViewById<ViewGroup>(R.id.guideDots)
        guideDots = (0 until guideDotRow.childCount).map { guideDotRow.getChildAt(it) }
        updateGuideDots(0)
        startGuideAnimation()

        dialog.findViewById<Button>(R.id.btnOpenOverlay).setOnClickListener {
            Toast.makeText(
                this,
                getString(R.string.overlay_first_hint),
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
        dialog.findViewById<View>(R.id.overlayGuideSheet).requestApplyInsets()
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
                guideHandler.postDelayed(this, 3200)
            }
        }
        guideAdvance = advance
        guideHandler.postDelayed(advance, 3200)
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
        if (paired || ScreenShareService.isConnected || ScreenShareService.isPaired) {
            showConnectedActions()
            return
        }
        dismissOverlayGuide()
        tvRoomTitle.text = getString(R.string.learner_room_title)
        chrome(stopIcon = true, dot = R.drawable.bg_dot_green)
        tvId.textSize = 48f
        tvRoomSubtitle.text = getString(R.string.learner_room_sub)
        currentId = id
        tvId.text = id.chunked(3).joinToString(" ")
        tvId.textSize = 46f
        btnCopy.visibility = View.VISIBLE
        btnShare.visibility = View.VISIBLE
        btnRequestAgain.visibility = View.GONE
        btnHome.visibility = if (paired || ScreenShareService.isConnected) View.VISIBLE else View.GONE
        if (!paired) {
            tvWaiting.text =
                if (micDenied) getString(R.string.waiting_room_mic_off) else getString(R.string.waiting_room)
            tvWaiting.setTextColor(getColor(R.color.muted))
            startWaitingDot()
        }
    }

    private fun showConnectedActions() {
        if (ended) return
        paired = true
        currentId = null
        dotAnimator?.cancel()
        waitDot.alpha = 1f
        dismissOverlayGuide()
        tvRoomTitle.text = getString(R.string.connected_title)
        chrome(stopIcon = true, dot = R.drawable.bg_dot_green)
        tvRoomSubtitle.text = getString(R.string.connected_sub)
        tvId.text = getString(R.string.connected_id)
        tvId.textSize = 24f
        tvWaiting.text = getString(R.string.connected_wait)
        tvWaiting.setTextColor(getColor(R.color.green))
        btnCopy.visibility = View.GONE
        btnShare.visibility = View.GONE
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

    /**
     * State chrome shared by every learner state (redesign 2026-12-26): the bottom button is a
     * red "stop" while a session is alive and a plain "back to home" once it has ended; the
     * status dot follows the state instead of staying green.
     */
    private fun chrome(stopIcon: Boolean, dot: Int) {
        btnBack.setCompoundDrawablesRelativeWithIntrinsicBounds(
            if (stopIcon) R.drawable.ic_stop else 0, 0, 0, 0
        )
        btnBack.setTextColor(getColor(if (stopIcon) R.color.orange_deep else R.color.ink))
        waitDot.setBackgroundResource(dot)
    }

    private fun showEnded(message: String) {
        ended = true
        paired = false
        currentId = null
        dotAnimator?.cancel()
        tvRoomTitle.text = getString(R.string.ended_title)
        chrome(stopIcon = false, dot = R.drawable.bg_dot_inactive)
        tvId.textSize = 24f
        tvRoomSubtitle.text = getString(R.string.ended_sub)
        tvId.text = message
        tvId.textSize = 24f
        tvWaiting.text = getString(R.string.ended_wait)
        tvWaiting.setTextColor(getColor(R.color.muted))
        btnCopy.visibility = View.GONE
        btnHome.visibility = View.GONE
        btnRequestAgain.visibility = View.VISIBLE
        btnBack.text = getString(R.string.ended_home_button)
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

    private fun returnHome() {
        ended = true
        dismissOverlayGuide()
        ScreenShareService.stop(this)
        startActivity(
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        )
        finish()
    }

    private fun copyId() {
        val id = currentId ?: run {
            Toast.makeText(this, getString(R.string.toast_room_still_creating), Toast.LENGTH_SHORT).show()
            return
        }
        val clipboard = getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(ClipData.newPlainText(getString(R.string.clipboard_label), id))
        Toast.makeText(this, getString(R.string.toast_room_copied), Toast.LENGTH_SHORT).show()
        btnCopy.text = getString(R.string.learner_copied)
        btnCopy.setTextColor(getColor(R.color.ink))
        btnCopy.postDelayed({
            btnCopy.text = getString(R.string.learner_copy)
            btnCopy.setTextColor(getColor(R.color.ink))
        }, 1600)
    }

    private fun shareId() {
        val id = currentId ?: run {
            Toast.makeText(this, getString(R.string.toast_room_still_creating), Toast.LENGTH_SHORT).show()
            return
        }
        val share = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_SUBJECT, getString(R.string.share_subject, id))
            putExtra(Intent.EXTRA_TEXT, RoomInvite.message(getString(R.string.room_invite_message), id))
        }
        startActivity(Intent.createChooser(share, getString(R.string.share_chooser_title)))
    }

    private fun stopShareAndFinish() {
        ended = true
        dismissOverlayGuide()
        ScreenShareService.stop(this)
        finish()
    }

    @Suppress("DEPRECATION")
    override fun onBackPressed() {
        if (ended) returnHome() else stopShareAndFinish()
    }

    override fun onDestroy() {
        dotAnimator?.cancel()
        stopGuideAnimation()
        super.onDestroy()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putBoolean(STATE_SERVICE_STARTED, serviceStarted)
        outState.putBoolean(STATE_START_REQUESTED, startRequested)
        outState.putBoolean(STATE_PAIRED, paired)
        outState.putBoolean(STATE_ENDED, ended)
        super.onSaveInstanceState(outState)
    }

    companion object {
        const val EXTRA_RESULT_CODE = "projection_result_code"
        const val EXTRA_RESULT_DATA = "projection_result_data"
        private const val STATE_SERVICE_STARTED = "service_started"
        private const val STATE_START_REQUESTED = "start_requested"
        private const val STATE_PAIRED = "paired"
        private const val STATE_ENDED = "ended"
    }
}
