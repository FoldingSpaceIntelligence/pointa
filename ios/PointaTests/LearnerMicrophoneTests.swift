import AVFoundation
import XCTest
@testable import Pointa

final class LearnerMicrophoneTests: XCTestCase {
    func testDeniedMicrophoneStillAllowsScreenSharing() {
        XCTAssertFalse(LearnerMicrophone.capturesMicrophone(.denied))
        XCTAssertTrue(LearnerMicrophone.capturesMicrophone(.granted))
        XCTAssertEqual(
            LearnerMicrophone.waitingText(microphoneAvailable: false),
            "等家人输入房间号（麦克风未开启）"
        )
        XCTAssertEqual(
            LearnerMicrophone.waitingText(microphoneAvailable: true),
            "正在等待家人输入"
        )
    }
}
