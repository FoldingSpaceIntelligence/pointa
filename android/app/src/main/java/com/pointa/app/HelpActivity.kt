package com.pointa.app

import android.app.Activity
import android.os.Bundle
import android.view.View
import android.widget.Button

class HelpActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_help)
        Ui.creamBars(this)
        findViewById<Button>(R.id.btnHelpBack).setOnClickListener { finish() }
        if (!resources.getBoolean(R.bool.help_show_screenshots)) {
            listOf(
                R.id.helpShotLearner,
                R.id.helpShotRoom,
                R.id.helpShotKeypad,
                R.id.helpShotPointer,
            ).forEach { id ->
                findViewById<View>(id).visibility = View.GONE
            }
        }
    }
}
