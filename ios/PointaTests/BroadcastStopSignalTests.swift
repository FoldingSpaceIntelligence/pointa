import XCTest
@testable import Pointa

final class BroadcastStopSignalTests: XCTestCase {
    func testStartingBroadcastClearsAStaleStopRequest() throws {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: container,
            withIntermediateDirectories: true
        )
        defer {
            try? FileManager.default.removeItem(at: container)
        }

        let stopURL = container.appendingPathComponent(BroadcastStopSignal.stopFileName)
        try Data().write(to: stopURL)

        let signal = BroadcastStopSignal(containerURL: container)
        signal.beginBroadcast()

        XCTAssertFalse(FileManager.default.fileExists(atPath: stopURL.path))
    }

    func testRequestStopLeavesAStopSignalForTheBroadcastExtension() throws {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: container,
            withIntermediateDirectories: true
        )
        defer {
            try? FileManager.default.removeItem(at: container)
        }

        let signal = BroadcastStopSignal(containerURL: container)
        XCTAssertFalse(signal.isStopRequested)
        signal.requestStop()

        let stopURL = container.appendingPathComponent(BroadcastStopSignal.stopFileName)
        XCTAssertTrue(FileManager.default.fileExists(atPath: stopURL.path))
        XCTAssertTrue(signal.isStopRequested)
    }
}
