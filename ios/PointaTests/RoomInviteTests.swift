import XCTest
@testable import Pointa

final class RoomInviteTests: XCTestCase {
    func testInviteUsesWebsiteLinkWithRoomCode() {
        let url = RoomInvite.url(roomCode: "123456")

        XCTAssertEqual(url.host, "pointa.foldingspace.tech")
        XCTAssertEqual(
            URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "room" })?.value,
            "123456"
        )
        XCTAssertTrue(RoomInvite.message(roomCode: "123456").contains("123456"))
    }
}
