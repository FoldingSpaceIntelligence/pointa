package com.pointa.app

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class HelpPrivacyTest {
    private val layout = File("src/main/res/layout/activity_help.xml").readText()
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

        val stepTitles = listOf(
            "点「我不会」",
            "把房间号发给家人",
            "家人输入房间号",
            "看屏幕，跟着红圈操作",
        )
        for (title in stepTitles) {
            assertTrue("missing help step: $title", layout.contains(title))
        }
    }

    @Test
    fun `help page keeps the boundary statement and domestic filing number`() {
        assertTrue(layout.contains("只指不控 · 不录像 · 不保存屏幕历史"))
        assertTrue(layout.contains("@+id/tvFilingNumber"))
        assertTrue(layout.contains("@string/filing_number"))
        assertTrue(help.contains("R.id.tvFilingNumber"))
        assertTrue(help.contains("if (BuildConfig.FLAVOR == \"domestic\")"))
        assertTrue(help.contains("openFilingLink()"))
        assertTrue(help.contains("R.id.btnHelpBack"))
    }
}
