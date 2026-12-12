import XCTest
@testable import Pointa

final class ProtocolMessagesTests: XCTestCase {
    func testRoomCodeRequiresExactlySixASCIIDigits() {
        XCTAssertEqual(RoomCode(" 482913 ")?.value, "482913")
        XCTAssertNil(RoomCode("48291"))
        XCTAssertNil(RoomCode("4829130"))
        XCTAssertNil(RoomCode("48A913"))
    }

    func testRegisterAndJoinMessagesMatchTheWireContract() throws {
        let register = try ClientMessage.register.encodedString()
        XCTAssertEqual(try jsonObject(register)["type"] as? String, "register")

        let room = try XCTUnwrap(RoomCode("482913"))
        let join = try ClientMessage.join(room).encodedString()
        let joinObject = try jsonObject(join)
        XCTAssertEqual(joinObject["type"] as? String, "join")
        XCTAssertEqual(joinObject["id"] as? String, "482913")
    }

    func testRegisteredAndPairedMessagesAreParsed() throws {
        let registered = try ServerMessage(
            jsonString: #"{"type":"registered","id":"482913","expiresIn":600000,"protocol":1}"#
        )
        XCTAssertEqual(
            registered,
            .registered(
                id: try XCTUnwrap(RoomCode("482913")),
                expiresIn: 600000,
                protocolVersion: 1
            )
        )

        let paired = try ServerMessage(
            jsonString: #"{"type":"paired","role":"teacher","id":"482913"}"#
        )
        XCTAssertEqual(
            paired,
            .paired(role: .teacher, id: try XCTUnwrap(RoomCode("482913")))
        )
    }

    func testSignalCandidateRoundTripsWithoutDroppingFields() throws {
        let candidate = SignalValue.object([
            "candidate": .string("candidate:1 1 UDP 1 127.0.0.1 5000 typ host"),
            "sdpMid": .string("0"),
            "sdpMLineIndex": .number(0),
        ])
        let data = try SignalData(kind: "candidate", candidate: candidate)
        let encoded = try ClientMessage.signal(data).encodedString()
        let object = try jsonObject(encoded)
        let signalObject = try XCTUnwrap(object["data"] as? [String: Any])
        XCTAssertEqual(signalObject["kind"] as? String, "candidate")
        XCTAssertNotNil(signalObject["candidate"])
    }

    func testCandidateSignalPreservesAndroidWireFields() throws {
        let data = try SignalData(
            kind: "candidate",
            sdp: "candidate:1 1 UDP 1 192.0.2.1 5000 typ host",
            sdpMid: "0",
            sdpMLineIndex: 0
        )
        let encoded = try ClientMessage.signal(data).encodedString()
        let object = try jsonObject(encoded)
        let signalObject = try XCTUnwrap(object["data"] as? [String: Any])

        XCTAssertEqual(signalObject["sdpMid"] as? String, "0")
        XCTAssertEqual(signalObject["sdpMLineIndex"] as? Int, 0)
        XCTAssertEqual(
            try ServerMessage(
                jsonString: #"{"type":"signal","data":{"kind":"candidate","sdpMid":"0","sdpMLineIndex":0,"sdp":"candidate:1 1 UDP 1 192.0.2.1 5000 typ host"}}"#
            ),
            .signal(data)
        )
    }

    func testUnknownServerMessageIsRejected() {
        XCTAssertThrowsError(
            try ServerMessage(jsonString: #"{"type":"future-message"}"#)
        ) { error in
            XCTAssertEqual(error as? ProtocolError, .unsupportedMessage("future-message"))
        }
    }

    func testAnnotationCoordinatesAndTTLAreValidated() throws {
        XCTAssertThrowsError(
            try AnnotationMessage(
                jsonString: #"{"type":"point","id":"p-1","x":0.5,"y":1.2,"ttl":3000}"#
            )
        )

        let stroke = try AnnotationMessage(
            jsonString: #"{"type":"stroke","id":"s-1","points":[[0.1,0.2],[0.2,0.3]],"width":80,"ttl":9000}"#
        )
        guard case .stroke(let value) = stroke else {
            return XCTFail("expected stroke")
        }
        XCTAssertEqual(value.width, 64)
        XCTAssertEqual(value.ttl, 3000)
    }

    private func jsonObject(_ value: String) throws -> [String: Any] {
        let data = try XCTUnwrap(value.data(using: .utf8))
        return try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )
    }
}
