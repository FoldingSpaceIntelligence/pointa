import XCTest
@testable import Pointa

final class RoomInviteTests: XCTestCase {
    func testInviteIsOneLineWithRoomCodeAndNoLink() {
        let expected = PointaLanguage.code == "en"
            ? "pointa — room code 123456"
            : "指点一下，房间号 123456"
        XCTAssertEqual(
            RoomInvite.message(roomCode: "123456"),
            expected
        )
    }
}
