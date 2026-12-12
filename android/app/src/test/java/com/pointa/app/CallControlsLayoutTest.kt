package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class CallControlsLayoutTest {
    private val androidNamespace = "http://schemas.android.com/apk/res/android"
    private val layout = DocumentBuilderFactory.newInstance()
        .apply { isNamespaceAware = true }
        .newDocumentBuilder()
        .parse(File("src/main/res/layout/activity_call.xml"))
        .documentElement

    @Test
    fun `teacher controls use compact floating button sizes`() {
        val controls = layout.byId("teacherControls")
        val mic = layout.byId("btnMic")
        val hangup = layout.byId("btnHangup")
        val collapsed = layout.byId("btnShowControls")

        assertEquals("30dp", controls.androidAttribute("layout_marginBottom"))
        assertFalse(controls.hasAttributeNS(androidNamespace, "background"))
        assertFalse(controls.hasAttributeNS(androidNamespace, "padding"))

        assertEquals("58dp", mic.androidAttribute("layout_width"))
        assertEquals("58dp", mic.androidAttribute("layout_height"))
        assertEquals("15dp", mic.androidAttribute("padding"))

        assertEquals("60dp", hangup.androidAttribute("layout_width"))
        assertEquals("60dp", hangup.androidAttribute("layout_height"))
        assertEquals("26dp", hangup.androidAttribute("layout_marginStart"))
        assertEquals("16dp", hangup.androidAttribute("padding"))
        assertEquals("84dp", collapsed.androidAttribute("layout_marginBottom"))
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
