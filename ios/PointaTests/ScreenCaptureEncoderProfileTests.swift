import XCTest
@testable import Pointa

final class ScreenCaptureEncoderProfileTests: XCTestCase {
    func testPortraitReplayKitFrameStaysPortrait() throws {
        let size = try XCTUnwrap(
            ScreenCaptureEncoderProfile.outputSize(width: 720, height: 1560)
        )

        XCTAssertLessThan(size.width, size.height)
        XCTAssertEqual(size.height, 1280)
        XCTAssertEqual(size.width % 2, 0)
    }

    func testLandscapeReplayKitFrameStaysLandscape() throws {
        let size = try XCTUnwrap(
            ScreenCaptureEncoderProfile.outputSize(width: 1920, height: 1080)
        )

        XCTAssertGreaterThan(size.width, size.height)
        XCTAssertEqual(size.width, 1280)
        XCTAssertEqual(size.height, 720)
    }
}
