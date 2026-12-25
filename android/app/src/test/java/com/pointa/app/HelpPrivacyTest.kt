package com.pointa.app

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class HelpPrivacyTest {
    private val layout = File("src/main/res/layout/activity_help.xml").readText()
    private val strings = File("src/main/res/values/strings.xml").readText()
    private val globalStrings = File("src/global/res/values/strings.xml").readText()
    private val help = File("src/main/java/com/pointa/app/HelpActivity.kt").readText()

    @Test
    fun `legacy help screenshots are removed from the app and help page`() {
        val legacyAssets = listOf("help_home.jpg", "help_teacher.jpg", "help_room.jpg", "help_pointer.jpg")
        for (name in legacyAssets) {
            assertFalse("legacy asset must not ship: $name", File("src/main/res/drawable-nodpi/$name").exists())
            assertFalse("layout must not reference $name", layout.contains(name.substringBefore('.')))
        }
        assertFalse(layout.contains("bg_help_shot"))
        assertFalse(layout.contains("@drawable/help_"))
    }

    @Test
    fun `help steps are localized and keep boundary and domestic filing number`() {
        val stepTitles = listOf(
            "点「我不会」",
            "把房间号发给家人",
            "家人输入房间号",
            "看屏幕，跟着红圈操作",
        )
        for ((index, title) in stepTitles.withIndex()) {
            val n = index + 1
            assertTrue("missing Chinese help step: $title", strings.contains("<string name=\"help_step${n}_title\">$title</string>"))
            assertTrue("layout must use @string/help_step${n}_title", layout.contains("@string/help_step${n}_title"))
            assertTrue("layout must use @string/help_step${n}_desc", layout.contains("@string/help_step${n}_desc"))
            assertFalse("global step title must not duplicate the numbered circle", globalStrings.contains("\"help_step${n}_title\">$n."))
        }
        assertTrue(layout.contains("@string/help_intro"))
        assertTrue(layout.contains("@string/help_boundary"))
        assertTrue(strings.contains("<string name=\"help_boundary\">只指不控 · 不录像 · 不保存屏幕历史</string>"))
        assertTrue(globalStrings.contains("Point only · No recording · No screen history saved"))
        assertTrue(layout.contains("@+id/tvFilingNumber"))
        assertTrue(layout.contains("@string/filing_number"))
        assertTrue(help.contains("R.id.tvFilingNumber"))
        assertTrue(help.contains("if (BuildConfig.FLAVOR == \"domestic\")"))
        assertTrue(help.contains("openFilingLink()"))
        assertTrue(help.contains("R.id.btnHelpBack"))
    }
}
