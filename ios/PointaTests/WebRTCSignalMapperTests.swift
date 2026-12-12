import XCTest
@testable import Pointa

final class WebRTCSignalMapperTests: XCTestCase {
    func testOfferAndAnswerUseTheSharedSignalEnvelope() throws {
        let offer = try WebRTCSignalMapper.sdp(kind: .offer, value: "v=0\r\n")
        XCTAssertEqual(offer.kind, "offer")
        XCTAssertEqual(offer.sdp, "v=0\r\n")

        let answer = try WebRTCSignalMapper.sdp(kind: .answer, value: "v=0\r\nanswer")
        XCTAssertEqual(answer.kind, "answer")
        XCTAssertEqual(answer.sdp, "v=0\r\nanswer")
    }

    func testCandidateUsesAndroidCompatibleTopLevelFields() throws {
        let candidate = try WebRTCSignalMapper.candidate(
            sdp: "candidate:1 1 UDP 1 192.0.2.1 5000 typ host",
            sdpMid: "audio",
            sdpMLineIndex: 1
        )

        XCTAssertEqual(candidate.kind, "candidate")
        XCTAssertEqual(candidate.sdpMid, "audio")
        XCTAssertEqual(candidate.sdpMLineIndex, 1)
    }

    func testEmptySdpIsRejected() {
        XCTAssertThrowsError(try WebRTCSignalMapper.sdp(kind: .offer, value: ""))
    }
}
