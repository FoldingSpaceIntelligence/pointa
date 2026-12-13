import XCTest
@testable import Pointa

final class CallVideoLayoutTests: XCTestCase {
    func testTeacherVideoUsesTheAvailableScreenInsteadOfAHeavilyInsetCard() {
        XCTAssertEqual(CallVideoLayout.horizontalInset, 0)
        XCTAssertEqual(CallVideoLayout.topInset, 0)
        XCTAssertEqual(CallVideoLayout.bottomInset, 72)
        XCTAssertEqual(CallVideoLayout.cornerRadius, 10)
    }
}
