import AVFoundation
import Combine
import UIKit
import XCTest
@testable import Pointa

@MainActor
final class HomeViewModelTests: XCTestCase {
    func testPointAnnotationRefreshesPointerLensImmediately() {
        let pointerLens = RecordingPointerLens()
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: pointerLens
        )

        model.handleAnnotationData(
            Data(#"{"type":"point","x":0.42,"y":0.64}"#.utf8)
        )

        XCTAssertEqual(pointerLens.annotationUpdates.count, 1)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.target?.x, 0.42)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.target?.y, 0.64)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.targetOpacity ?? 0, 1, accuracy: 0.001)
    }

    func testMarksFadeDuringTheLast650MillisecondsThenDisappear() {
        let pointerLens = RecordingPointerLens()
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: pointerLens
        )
        let shownAt = Date()
        model.handleAnnotationData(
            Data(#"{"type":"point","id":"p-1","x":0.5,"y":0.5,"ttl":3000}"#.utf8)
        )
        model.handleAnnotationData(
            Data(#"{"type":"stroke","id":"s-1","points":[[0.1,0.2],[0.3,0.4]],"width":7,"ttl":3000}"#.utf8)
        )

        model.applyAnnotationFade(at: shownAt.addingTimeInterval(2.35))
        XCTAssertEqual(model.remotePointOpacity, 1, accuracy: 0.05)
        XCTAssertEqual(model.strokeOpacities["s-1"] ?? 0, 1, accuracy: 0.05)

        model.applyAnnotationFade(at: shownAt.addingTimeInterval(2.675))
        XCTAssertEqual(model.remotePointOpacity, 0.5, accuracy: 0.08)
        XCTAssertEqual(model.strokeOpacities["s-1"] ?? 0, 0.5, accuracy: 0.08)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.targetOpacity ?? 0, 0.5, accuracy: 0.08)
        XCTAssertEqual(
            pointerLens.annotationUpdates.last?.strokeOpacities["s-1"] ?? 0,
            0.5,
            accuracy: 0.08
        )

        model.applyAnnotationFade(at: shownAt.addingTimeInterval(3.2))
        XCTAssertNil(model.remoteAnnotationPoint)
        XCTAssertTrue(model.activeStrokes.isEmpty)
        XCTAssertNil(pointerLens.annotationUpdates.last?.target)
    }

    func testLearnerPeerLeaveStaysOnEndedRoomAndRetryStartsANewRoom() throws {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: container,
            withIntermediateDirectories: true
        )
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let stopSignal = BroadcastStopSignal(containerURL: container)
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: RecordingPointerLens(),
            broadcastStopSignal: stopSignal
        )
        model.mode = .learner

        model.handle(.peerLeft(reason: "bye"))

        guard case .ended(let message) = model.phase else {
            return XCTFail("expected the learner to stay on an ended room")
        }
        XCTAssertEqual(message, "家人已结束这次帮助")
        XCTAssertNil(model.roomCode)
        XCTAssertTrue(stopSignal.isStopRequested)

        model.requestHelpAgain()
        XCTAssertEqual(model.phase, .connecting)
        XCTAssertNil(model.roomCode)
    }

    func testTeacherPeerLeaveReturnsHome() {
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: RecordingPointerLens()
        )
        model.mode = .teacher
        model.handle(.peerLeft(reason: "bye"))
        XCTAssertEqual(model.phase, .idle)
    }

    func testEndingLearnerSessionSignalsReplayKitToStop() throws {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: container,
            withIntermediateDirectories: true
        )
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let stopSignal = BroadcastStopSignal(containerURL: container)
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: RecordingPointerLens(),
            broadcastStopSignal: stopSignal
        )

        model.endSession()

        XCTAssertTrue(stopSignal.isStopRequested)
    }

    func testPreparingTeacherModeClearsAStaleWebRTCFailure() async throws {
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "not-a-websocket-url"],
            pointerLens: RecordingPointerLens()
        )
        // Wait on the published phase instead of polling for a fixed 500 ms:
        // the first attempt on a cold simulator can take longer than that to
        // hand the invalid-URL failure back to the main actor.
        let failed = expectation(
            description: "expected the invalid connection attempt to fail"
        )
        var cancellable: AnyCancellable?
        cancellable = model.$phase
            .sink { phase in
                if case .failed = phase {
                    failed.fulfill()
                }
            }
        defer { cancellable?.cancel() }

        model.mode = .teacher
        model.updateJoinCode("123456")
        model.start()

        await fulfillment(of: [failed], timeout: 5)
        guard case .failed = model.phase else {
            return XCTFail("expected the invalid connection attempt to fail")
        }

        model.prepareForRole(.teacher)

        XCTAssertEqual(model.mode, .teacher)
        XCTAssertEqual(model.phase, .idle)
        XCTAssertEqual(model.joinCode, "")
    }

    func testHealthyWaitingSocketIsNotReopenedWhenTheAppBecomesActive() {
        XCTAssertFalse(
            LearnerRoomRecovery.shouldResume(
                appIsActive: true,
                mode: .learner,
                hasRoomCode: true,
                hasMedia: false,
                signalingIsActive: true,
                isStarting: false
            )
        )
    }

    func testWaitingRoomResumesOnlyAfterTheSocketStops() {
        XCTAssertTrue(
            LearnerRoomRecovery.shouldResume(
                appIsActive: true,
                mode: .learner,
                hasRoomCode: true,
                hasMedia: false,
                signalingIsActive: false,
                isStarting: false
            )
        )
    }
}

@MainActor
private final class RecordingPointerLens: PointerLensControlling {
    var onActiveChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?
    var annotationUpdates: [(
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    )] = []

    func attach(sourceView: UIView) {}

    func start() -> Bool {
        true
    }

    func stop() {}

    func update(
        image: CGImage,
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    ) {}

    func updateAnnotations(
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    ) {
        annotationUpdates.append((target, targetOpacity, strokes, strokeOpacities))
    }
}
