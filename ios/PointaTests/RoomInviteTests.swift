import XCTest
@testable import Pointa

final class RoomInviteTests: XCTestCase {
    func testInviteIsOneLineWithRoomCodeAndNoLink() {
        XCTAssertEqual(
            RoomInvite.message(roomCode: "123456"),
            "指点一下，房间号 123456"
        )
    }
}
