package com.pointa.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.TextView
import android.widget.Toast

class HelpActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_help)
        Ui.creamBars(this)
        findViewById<View>(R.id.btnHelpBack).setOnClickListener { finish() }
        findViewById<View>(R.id.btnPrivacyPolicy).setOnClickListener { openPrivacyPolicy() }

        val filingNumber = findViewById<TextView>(R.id.tvFilingNumber)
        if (BuildConfig.FLAVOR == "domestic") {
            filingNumber.visibility = View.VISIBLE
            filingNumber.setOnClickListener { openFilingLink() }
        }
    }

    private fun openFilingLink() {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(getString(R.string.filing_url))))
        } catch (error: ActivityNotFoundException) {
            Toast.makeText(this, R.string.toast_filing_no_browser, Toast.LENGTH_SHORT).show()
        }
    }

    private fun openPrivacyPolicy() {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(getString(R.string.privacy_policy_url))))
        } catch (error: ActivityNotFoundException) {
            Toast.makeText(this, R.string.toast_privacy_no_browser, Toast.LENGTH_SHORT).show()
        }
    }
}
