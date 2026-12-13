import Foundation

enum RoomInvite {
    static let websiteURL = URL(string: "https://pointa.foldingspace.tech/")!

    static func url(roomCode: String) -> URL {
        var components = URLComponents(
            url: websiteURL,
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = [URLQueryItem(name: "room", value: roomCode)]
        return components.url!
    }

    static func message(roomCode: String) -> String {
        "指点一下：房间号 \(roomCode)\n\(url(roomCode: roomCode).absoluteString)"
    }
}
