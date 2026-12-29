import XCTest
@testable import Pointa

final class TeacherMarkGestureTests: XCTestCase {
    func testShortTapIsAPointAndMovementIsAStroke() {
        XCTAssertEqual(TeacherMarkGesture.classify(distance: 2, duration: 0.1), .point)
        XCTAssertEqual(TeacherMarkGesture.classify(distance: 12, duration: 0.1), .stroke)
        XCTAssertEqual(TeacherMarkGesture.classify(distance: 2, duration: 0.32), .ignore)
        XCTAssertEqual(TeacherCallHint.visibleSeconds, 8)
    }

    func testRoomCodeIsGroupedInThrees() throws {
        let code = try XCTUnwrap(RoomCode("482913"))
        XCTAssertEqual(code.grouped, "482 913")
    }
}
