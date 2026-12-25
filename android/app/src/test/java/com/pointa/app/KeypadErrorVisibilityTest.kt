package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class KeypadErrorVisibilityTest {
    private val androidNamespace = "http://schemas.android.com/apk/res/android"
    private val source = File("src/main/java/com/pointa/app/KeypadActivity.kt").readText()
    private val layout = DocumentBuilderFactory.newInstance()
        .apply { isNamespaceAware = true }
        .newDocumentBuilder()
        .parse(File("src/main/res/layout/activity_keypad.xml"))
        .documentElement

    @Test
    fun `keypad error visibility and text have one writer`() {
        assertEquals("@drawable/ic_alert", layout.byId("tvError").androidAttribute("drawableStart"))

        assertTrue(source.contains("private fun setError(message: String?)"))
        assertTrue(source.contains("tvError.text = message.orEmpty()"))
        assertTrue(source.contains("tvError.visibility = if (message.isNullOrEmpty()) View.GONE else View.VISIBLE"))

        assertEquals(1, Regex("""tvError\.text\s*=""").findAll(source).count())
        assertEquals(1, Regex("""tvError\.visibility\s*=""").findAll(source).count())
    }

    @Test
    fun `keypad clears the empty state on create and key press and clears the timed error`() {
        val onCreate = section("override fun onCreate", "private fun onKey")
        assertTrue(onCreate.indexOf("setError(null)") > onCreate.indexOf("tvError = findViewById(R.id.tvError)"))

        val onKey = section("private fun onKey", "private fun setError")
        assertTrue(onKey.contains("setError(null)"))
        assertFalse(onKey.contains("tvError.text"))

        val error = section("private fun error(message: String)", "override fun onDestroy")
        assertTrue(error.contains("setError(message)"))
        assertTrue(error.contains("handler.postDelayed({ setError(null) }, 2400)"))
        assertFalse(error.contains("tvError.text"))
    }

    private fun section(start: String, end: String): String {
        val from = source.indexOf(start)
        assertTrue("Missing section start: $start", from >= 0)
        val to = source.indexOf(end, from + start.length)
        assertTrue("Missing section end: $end", to > from)
        return source.substring(from, to)
    }

    private fun Element.androidAttribute(name: String): String =
        getAttributeNS(androidNamespace, name)

    private fun Element.byId(id: String): Element {
        val elements = getElementsByTagName("*")
        for (index in 0 until elements.length) {
            val element = elements.item(index) as? Element ?: continue
            if (element.androidAttribute("id") == "@+id/$id") return element
        }
        error("Missing view id: $id")
    }
}
