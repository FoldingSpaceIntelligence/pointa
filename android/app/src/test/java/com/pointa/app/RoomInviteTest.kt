package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class RoomInviteTest {
    @Test
    fun `invite is one line with the room code and no link`() {
        val message = RoomInvite.message("123456")

        assertEquals("指点一下，房间号 123456", message)
    }
}
