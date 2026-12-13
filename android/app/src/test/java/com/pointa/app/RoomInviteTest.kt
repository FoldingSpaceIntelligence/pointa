package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class RoomInviteTest {
    @Test
    fun `invite contains room code and website link`() {
        val message = RoomInvite.message("123456")

        assertEquals(
            "指点一下：房间号 123456\nhttps://pointa.foldingspace.tech/?room=123456",
            message
        )
    }
}
