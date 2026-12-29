import XCTest
@testable import Pointa

final class AnnotationOutboxTests: XCTestCase {
    func testMarksDrawnBeforeTheChannelOpensAreDeliveredInOrder() throws {
        var outbox = AnnotationOutbox()
        var channelOpen = false
        var delivered: [Data] = []

        let point = try pointMessage(id: "p-1", x: 0.2, y: 0.4)
        let stroke = try strokeMessage(id: "s-1")

        outbox.submit(try XCTUnwrap(point.wireData())) { payload in
            guard channelOpen else { return false }
            delivered.append(payload)
            return true
        }
        outbox.submit(try XCTUnwrap(stroke.wireData())) { payload in
            guard channelOpen else { return false }
            delivered.append(payload)
            return true
        }

        XCTAssertEqual(outbox.count, 2)
        XCTAssertTrue(delivered.isEmpty)

        channelOpen = true
        outbox.flush { payload in
            delivered.append(payload)
            return true
        }

        XCTAssertEqual(outbox.count, 0)
        XCTAssertEqual(delivered.count, 2)
        let first = try AnnotationMessage(jsonString: try XCTUnwrap(String(data: delivered[0], encoding: .utf8)))
        let second = try AnnotationMessage(jsonString: try XCTUnwrap(String(data: delivered[1], encoding: .utf8)))
        XCTAssertEqual(first, point)
        XCTAssertEqual(second, stroke)
    }

    func testFailedSendKeepsTheRemainderInOrder() throws {
        var outbox = AnnotationOutbox()
        let first = try XCTUnwrap(pointMessage(id: "p-1", x: 0.1, y: 0.1).wireData())
        let second = try XCTUnwrap(pointMessage(id: "p-2", x: 0.2, y: 0.2).wireData())
        let third = try XCTUnwrap(pointMessage(id: "p-3", x: 0.3, y: 0.3).wireData())
        outbox.submit(first) { _ in false }
        outbox.submit(second) { _ in false }
        outbox.submit(third) { _ in false }

        var attempts = 0
        outbox.flush { _ in
            attempts += 1
            return attempts == 1
        }

        XCTAssertEqual(attempts, 2)
        XCTAssertEqual(outbox.count, 2)

        var delivered: [String] = []
        outbox.flush { payload in
            delivered.append(String(data: payload, encoding: .utf8) ?? "")
            return true
        }

        XCTAssertEqual(delivered.count, 2)
        XCTAssertTrue(delivered[0].contains("p-2"))
        XCTAssertTrue(delivered[1].contains("p-3"))
    }

    func testQueueDropsTheOldestMarkAtCapacity() throws {
        var outbox = AnnotationOutbox(capacity: 2)
        let oldest = try XCTUnwrap(pointMessage(id: "p-old", x: 0.1, y: 0.1).wireData())
        let middle = try XCTUnwrap(pointMessage(id: "p-mid", x: 0.2, y: 0.2).wireData())
        let newest = try XCTUnwrap(pointMessage(id: "p-new", x: 0.3, y: 0.3).wireData())
        outbox.submit(oldest) { _ in false }
        outbox.submit(middle) { _ in false }
        outbox.submit(newest) { _ in false }

        var delivered: [String] = []
        outbox.flush { payload in
            delivered.append(String(data: payload, encoding: .utf8) ?? "")
            return true
        }

        XCTAssertEqual(delivered.count, 2)
        XCTAssertFalse(delivered.joined().contains("p-old"))
        XCTAssertTrue(delivered[0].contains("p-mid"))
        XCTAssertTrue(delivered[1].contains("p-new"))
    }

    func testOpenChannelSendsImmediately() throws {
        var outbox = AnnotationOutbox()
        let payload = try XCTUnwrap(pointMessage(id: "p-now", x: 0.5, y: 0.5).wireData())
        var delivered: [Data] = []
        outbox.submit(payload) { data in
            delivered.append(data)
            return true
        }
        XCTAssertEqual(outbox.count, 0)
        XCTAssertEqual(delivered, [payload])
    }

    private func pointMessage(id: String, x: Double, y: Double) throws -> AnnotationMessage {
        .point(
            PointAnnotation(
                id: id,
                point: try XCTUnwrap(AnnotationPoint(x: x, y: y)),
                ttl: 3000
            )
        )
    }

    private func strokeMessage(id: String) throws -> AnnotationMessage {
        .stroke(
            StrokeAnnotation(
                id: id,
                points: [
                    try XCTUnwrap(AnnotationPoint(x: 0.1, y: 0.2)),
                    try XCTUnwrap(AnnotationPoint(x: 0.3, y: 0.4))
                ],
                width: 7,
                ttl: 3000
            )
        )
    }
}
