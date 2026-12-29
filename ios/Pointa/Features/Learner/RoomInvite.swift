enum RoomInvite {
    static func message(roomCode: String) -> String {
        L10n("room_invite_message", roomCode)
    }
}
