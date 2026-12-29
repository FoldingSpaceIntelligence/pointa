package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class HelpPrivacyLinkTest {
    private val chineseStrings = "src/main/res/values/strings.xml"
    private val englishStrings = "src/global/res/values/strings.xml"

    private fun parse(resFile: String): Element = DocumentBuilderFactory.newInstance()
        .newDocumentBuilder()
        .parse(File(resFile))
        .documentElement

    private fun string(resFile: String, name: String): String {
        val nodes = parse(resFile).getElementsByTagName("string")
        for (index in 0 until nodes.length) {
            val element = nodes.item(index) as Element
            if (element.getAttribute("name") == name) return element.textContent
        }
        error("Missing string resource: $name in $resFile")
    }

    @Test
    fun `privacy link copy and URLs are localized per flavor`() {
        assertEquals("隐私与权限说明", string(chineseStrings, "help_privacy_link"))
        assertEquals("Privacy & permissions", string(englishStrings, "help_privacy_link"))
        assertEquals(
            "https://pointa.foldingspace.tech/privacy.html",
            string(chineseStrings, "privacy_policy_url"),
        )
        assertEquals(
            "https://pointa.foldingspace.tech/privacy-en.html",
            string(englishStrings, "privacy_policy_url"),
        )
        assertEquals(
            "没有找到可用的浏览器，请手动打开隐私政策页面",
            string(chineseStrings, "toast_privacy_no_browser"),
        )
        assertEquals(
            "No browser available. Please open the privacy policy page manually.",
            string(englishStrings, "toast_privacy_no_browser"),
        )
    }

    @Test
    fun `help layout exposes the privacy button and keeps boundary and filing line`() {
        val doc = parse("src/main/res/layout/activity_help.xml")
        val buttons = doc.getElementsByTagName("Button")
        var privacy: Element? = null
        for (index in 0 until buttons.length) {
            val element = buttons.item(index) as Element
            if (element.getAttribute("android:id") == "@+id/btnPrivacyPolicy") privacy = element
        }
        assertNotNull("Help screen is missing @+id/btnPrivacyPolicy", privacy)
        assertEquals("@string/help_privacy_link", privacy!!.getAttribute("android:text"))
        assertEquals("48dp", privacy.getAttribute("android:layout_height"))

        val layout = File("src/main/res/layout/activity_help.xml").readText()
        assertTrue(layout.contains("@string/help_boundary"))
        assertTrue(string(chineseStrings, "help_boundary").contains("只指不控 · 不录像 · 不保存屏幕历史"))
        assertTrue(string(englishStrings, "help_boundary").contains("Point only · No recording · No screen history saved"))
        assertTrue(layout.contains("@+id/tvFilingNumber"))
        assertTrue(layout.contains("@string/filing_number"))
    }

    @Test
    fun `help screen opens the policy URL with an external view intent`() {
        val source = File("src/main/java/com/pointa/app/HelpActivity.kt").readText()
        assertTrue(source.contains("R.id.btnPrivacyPolicy"))
        assertTrue(source.contains("Intent.ACTION_VIEW"))
        assertTrue(source.contains("R.string.privacy_policy_url"))
        assertTrue(source.contains("ActivityNotFoundException"))
        assertTrue(source.contains("R.string.toast_privacy_no_browser"))
    }
}
