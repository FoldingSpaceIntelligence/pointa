package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class FilingNumberTest {
    private val androidNs = "http://schemas.android.com/apk/res/android"

    private fun parse(path: String): Element = DocumentBuilderFactory.newInstance()
        .apply { isNamespaceAware = true }
        .newDocumentBuilder()
        .parse(File(path))
        .documentElement

    private fun Element.androidAttr(name: String): String = getAttributeNS(androidNs, name)

    @Test
    fun `filing number is exact and reachable only on the domestic help page`() {
        val strings = File("src/main/res/values/strings.xml").readText()
        assertTrue(strings.contains("<string name=\"filing_number\">粤ICP备2026013551号-7A</string>"))
        assertTrue(strings.contains("<string name=\"filing_url\">https://beian.miit.gov.cn</string>"))
        assertTrue(strings.contains("toast_filing_no_browser"))

        val layout = parse("src/main/res/layout/activity_help.xml")
        val nodes = layout.getElementsByTagName("*")
        var filing: Element? = null
        for (i in 0 until nodes.length) {
            val node = nodes.item(i) as? Element ?: continue
            if (node.androidAttr("id") == "@+id/tvFilingNumber") filing = node
        }
        requireNotNull(filing)
        assertEquals("@string/filing_number", filing.androidAttr("text"))
        assertEquals("gone", filing.androidAttr("visibility"))
        assertEquals("48dp", filing.androidAttr("minHeight"))
        assertEquals("true", filing.androidAttr("clickable"))
        assertFalse(filing.androidAttr("text").contains(" "))

        val help = File("src/main/java/com/pointa/app/HelpActivity.kt").readText()
        assertTrue(help.contains("if (BuildConfig.FLAVOR == \"domestic\")"))
        assertTrue(help.contains("filingNumber.visibility = View.VISIBLE"))
        assertTrue(help.contains("Intent(Intent.ACTION_VIEW, Uri.parse(getString(R.string.filing_url)))"))
        assertTrue(help.contains("catch (error: ActivityNotFoundException)"))
        assertTrue(help.contains("Toast.makeText(this, R.string.toast_filing_no_browser, Toast.LENGTH_SHORT).show()"))
    }
}
