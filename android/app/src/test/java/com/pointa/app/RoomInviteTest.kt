package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class RoomInviteTest {
    private fun string(resFile: String, name: String): String {
        val doc = DocumentBuilderFactory.newInstance().newDocumentBuilder()
            .parse(File(resFile))
            .documentElement
        val nodes = doc.getElementsByTagName("string")
        for (index in 0 until nodes.length) {
            val element = nodes.item(index) as Element
            if (element.getAttribute("name") == name) return element.textContent
        }
        error("Missing string resource: $name in $resFile")
    }

    @Test
    fun `invite message formats the localized templates with the room code`() {
        assertEquals(
            "指点一下，房间号 123456",
            RoomInvite.message(
                string("src/main/res/values/strings.xml", "room_invite_message"),
                "123456",
            ),
        )
        assertEquals(
            "pointa — room code 123456",
            RoomInvite.message(
                string("src/global/res/values/strings.xml", "room_invite_message"),
                "123456",
            ),
        )
    }
}
