import Foundation

/// Owns the single latest-screen JPEG shared between the broadcast extension and the app.
/// The frame is short-lived session data: it is written with file protection, excluded
/// from backups, and deleted whenever sharing stops or a new session starts.
struct ScreenFrameStore {
    static let fileName = "pointa-screen-frame.jpg"

    private let containerURL: URL?

    init(containerURL: URL? = nil) {
        self.containerURL = containerURL ?? FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroupIdentifier
        )
    }

    var fileURL: URL? {
        containerURL?.appendingPathComponent(Self.fileName)
    }

    var frameExists: Bool {
        guard let fileURL else {
            return false
        }
        return FileManager.default.fileExists(atPath: fileURL.path)
    }

    /// Writes atomically with file protection and marks the frame excluded from backups.
    @discardableResult
    func write(_ data: Data) -> Bool {
        guard let fileURL else {
            return false
        }
        do {
            try data.write(
                to: fileURL,
                options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
            )
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var target = fileURL
            try? target.setResourceValues(values)
            return true
        } catch {
            return false
        }
    }

    /// Removes the shared frame. Returns true when no frame file remains.
    @discardableResult
    func delete() -> Bool {
        guard let fileURL else {
            return true
        }
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return true
        }
        do {
            try FileManager.default.removeItem(at: fileURL)
        } catch {
            // Fall through to the existence check.
        }
        return !FileManager.default.fileExists(atPath: fileURL.path)
    }

    private static var appGroupIdentifier: String {
        Bundle.main.object(forInfoDictionaryKey: "PointaAppGroup") as? String ?? ""
    }
}
