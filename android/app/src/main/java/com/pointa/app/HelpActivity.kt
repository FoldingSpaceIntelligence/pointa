package com.pointa.app

import android.app.Activity
import android.os.Bundle
import android.widget.Button

class HelpActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_help)
        Ui.creamBars(this)
        findViewById<Button>(R.id.btnHelpBack).setOnClickListener { finish() }
    }
}
