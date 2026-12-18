package com.pointa.app

object RoomInvite {
    fun message(template: String, roomCode: String): String =
        String.format(template, roomCode)
}
