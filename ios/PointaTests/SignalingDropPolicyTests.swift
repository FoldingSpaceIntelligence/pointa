import XCTest
@testable import Pointa

final class SignalingDropPolicyTests: XCTestCase {
    func testEstablishedMediaSurvivesASignalingDrop() {
        XCTAssertEqual(
            SignalingDropPolicy.outcome(
                sessionEnded: false,
                hasMedia: true,
                isLearner: false,
                hasRoomCode: true
            ),
            .keepEstablishedMedia
        )
        XCTAssertEqual(
            SignalingDropPolicy.outcome(
                sessionEnded: false,
                hasMedia: true,
                isLearner: true,
                hasRoomCode: true
            ),
            .keepEstablishedMedia
        )
        XCTAssertEqual(
            CallConnectionStatus.text(phase: .paired, signalingNote: SignalingDropPolicy.weakMediaStatus),
            "信号弱，画面继续"
        )
    }

    func testWaitingLearnerWithoutMediaCanResume() {
        XCTAssertEqual(
            SignalingDropPolicy.outcome(
                sessionEnded: false,
                hasMedia: false,
                isLearner: true,
                hasRoomCode: true
            ),
            .resumeLearnerRoom
        )
    }

    func testTeacherWithoutMediaFailsAndEndedSessionsAreIgnored() {
        XCTAssertEqual(
            SignalingDropPolicy.outcome(
                sessionEnded: false,
                hasMedia: false,
                isLearner: false,
                hasRoomCode: true
            ),
            .fail
        )
        XCTAssertEqual(
            SignalingDropPolicy.outcome(
                sessionEnded: true,
                hasMedia: true,
                isLearner: true,
                hasRoomCode: true
            ),
            .ignore
        )
        XCTAssertEqual(CallConnectionStatus.text(phase: .paired, signalingNote: nil), "已连接")
    }
}
