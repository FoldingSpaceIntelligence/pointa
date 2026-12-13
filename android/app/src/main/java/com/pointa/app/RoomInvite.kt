package com.pointa.app

object RoomInvite {
    private const val WEBSITE = "https://pointa.foldingspace.tech/"

    fun url(roomCode: String): String = "$WEBSITE?room=$roomCode"

    fun message(roomCode: String): String =
        "指点一下：房间号 $roomCode\n${url(roomCode)}"
}
