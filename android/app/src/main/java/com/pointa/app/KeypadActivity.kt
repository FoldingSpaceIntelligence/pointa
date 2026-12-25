package com.pointa.app

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

class KeypadActivity : Activity() {

    private val digits = StringBuilder()
    private lateinit var slotViews: List<TextView>
    private lateinit var tvError: TextView
    private val handler = Handler(Looper.getMainLooper())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_keypad)
        Ui.creamBars(this)

        tvError = findViewById(R.id.tvError)
        setError(null)
        slotViews = listOf(
            R.id.slot1, R.id.slot2, R.id.slot3,
            R.id.slot4, R.id.slot5, R.id.slot6
        ).map { findViewById(it) }

        findViewById<View>(R.id.btnBack).setOnClickListener { finish() }

        val keypad = findViewById<LinearLayout>(R.id.keypad)
        for (i in 0 until keypad.childCount) {
            val row = keypad.getChildAt(i) as? LinearLayout ?: continue
            for (j in 0 until row.childCount) {
                val key = row.getChildAt(j) as? TextView ?: continue
                val value = if (key.id == R.id.keyBackspace) "⌫" else key.text.toString()
                key.setOnClickListener { onKey(value) }
            }
        }
        render()
    }

    private fun onKey(key: String) {
        handler.removeCallbacksAndMessages(null)
        setError(null)

        if (key == "⌫") {
            if (digits.isNotEmpty()) digits.deleteCharAt(digits.length - 1)
        } else if (digits.length < 6) {
            digits.append(key)
        }
        render()

        if (digits.length == 6) {
            handler.postDelayed({ attempt() }, 80)
        }
    }

    private fun setError(message: String?) {
        tvError.text = message.orEmpty()
        tvError.visibility = if (message.isNullOrEmpty()) View.GONE else View.VISIBLE
    }

    private fun render() {
        slotViews.forEachIndexed { index, view ->
            view.text = if (index < digits.length) digits[index].toString() else ""
        }
    }

    private fun attempt() {
        val id = digits.toString()
        startActivity(Intent(this, CallActivity::class.java).putExtra(CallActivity.EXTRA_ID, id))
        finish()
    }

    private fun error(message: String) {
        setError(message)
        Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
        handler.postDelayed({
            digits.setLength(0)
            render()
        }, 500)
        handler.postDelayed({ setError(null) }, 2400)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}
