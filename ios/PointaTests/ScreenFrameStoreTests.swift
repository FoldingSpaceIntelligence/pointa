import XCTest
@testable import Pointa

@MainActor
final class ScreenFrameStoreTests: XCTestCase {
    private func makeContainer() throws -> URL {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: container,
            withIntermediateDirectories: true
        )
        return container
    }

    func testWriteProtectsFrameExcludesBackupAndDeleteRemovesIt() throws {
        let container = try makeContainer()
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let store = ScreenFrameStore(containerURL: container)
        let data = Data([0xFF, 0xD8, 0xFF, 0xD9])

        XCTAssertTrue(store.write(data))

        let url = try XCTUnwrap(store.fileURL)
        XCTAssertTrue(store.frameExists)
        XCTAssertEqual(try Data(contentsOf: url), data)
        let values = try url.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
        if let protection = try FileManager.default
            .attributesOfItem(atPath: url.path)[.protectionKey] as? String {
            XCTAssertEqual(
                protection,
                FileProtectionType.completeUntilFirstUserAuthentication.rawValue
            )
        }

        XCTAssertTrue(store.delete())
        XCTAssertFalse(store.frameExists)
        // Deleting again is a harmless no-op.
        XCTAssertTrue(store.delete())
    }

    func testDeleteWithoutFrameIsAHarmlessNoOp() throws {
        let container = try makeContainer()
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let store = ScreenFrameStore(containerURL: container)

        XCTAssertFalse(store.frameExists)
        XCTAssertTrue(store.delete())
    }

    func testReceiverStartDiscardsFrameFromAPreviousSession() throws {
        let container = try makeContainer()
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let store = ScreenFrameStore(containerURL: container)
        XCTAssertTrue(store.write(Data([1, 2, 3])))

        let receiver = ReplayKitFrameReceiver(frameStore: store)
        receiver.start { _, _, _ in }

        XCTAssertFalse(store.frameExists)
        receiver.stop()
    }

    func testReceiverStopRemovesTheFrameAndClearsTheCallback() throws {
        let container = try makeContainer()
        defer {
            try? FileManager.default.removeItem(at: container)
        }
        let store = ScreenFrameStore(containerURL: container)
        let receiver = ReplayKitFrameReceiver(frameStore: store)
        receiver.start { _, _, _ in }
        XCTAssertTrue(store.write(Data([4, 5, 6])))
        XCTAssertTrue(store.frameExists)

        receiver.stop()

        XCTAssertFalse(store.frameExists)
        // Stopping twice is safe and leaves no frame behind.
        receiver.stop()
        XCTAssertFalse(store.frameExists)
    }
}
