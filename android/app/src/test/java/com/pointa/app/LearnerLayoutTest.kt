package com.pointa.app

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class LearnerLayoutTest {
    private val layout = File("src/main/res/layout/activity_learner.xml").readText()
    private val zh = File("src/main/res/values/strings.xml").readText()
    private val en = File("src/global/res/values/strings.xml").readText()

    @Test
    fun `fade wording is accurate and apostrophes are typographic`() {
        assertTrue(en.contains("<string name=\"demo_strip_text\">Circle the spot,\\nit fades after about 3 seconds</string>"))
        assertTrue(en.contains("Red marks fade after about 3 seconds."))
        assertFalse(en.contains("fade in about 3 seconds"))
        assertTrue(en.contains("<string name=\"role_teacher_title\">I’ll help</string>"))
        assertTrue(en.contains("taps “I’ll help”"))
        assertTrue(en.contains("<string name=\"err_not_found\">That room code is wrong or has expired</string>"))
    }

    @Test
    fun `unused legacy help screenshot descriptions are removed`() {
        assertFalse(zh.contains("help_shot_"))
        assertFalse(en.contains("help_shot_"))
    }

    @Test
    fun `learner copy and share buttons stack full width without overflowing`() {
        val copy = layout.substringAfter("android:id=\"@+id/btnCopy\"").substringBefore("/>")
        val share = layout.substringAfter("android:id=\"@+id/btnShare\"").substringBefore("/>")
        for (button in listOf(copy, share)) {
            assertTrue(button.contains("android:layout_width=\"match_parent\""))
            assertTrue(button.contains("android:layout_height=\"52dp\""))
            assertTrue(button.contains("android:minWidth=\"0dp\""))
        }
        assertTrue(share.contains("android:layout_marginTop=\"10dp\""))
        assertFalse(share.contains("android:layout_marginStart=\"10dp\""))
        // The two buttons live in a vertical container.
        val container = layout.substringBefore("android:id=\"@+id/btnCopy\"").substringAfterLast("<LinearLayout")
        assertTrue(container.contains("android:orientation=\"vertical\""))
        assertTrue(layout.contains("android:text=\"@string/learner_copy\""))
        assertTrue(layout.contains("android:text=\"@string/learner_share\""))
        assertTrue(en.contains("<string name=\"learner_copy\">Copy room code</string>"))
        assertTrue(en.contains("<string name=\"learner_share\">Share room code</string>"))
        assertTrue(zh.contains("<string name=\"learner_copy\">复制房间号</string>"))
        assertTrue(zh.contains("<string name=\"learner_share\">分享房间号</string>"))
    }
}
