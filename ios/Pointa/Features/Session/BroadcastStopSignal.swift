import Foundation

struct BroadcastStopSignal {
    static let stopFileName = "pointa-stop-broadcast"
    static let notificationName = "tech.foldingspace.pointa.stop-broadcast"

    private let containerURL: URL?

    init(containerURL: URL? = nil) {
        self.containerURL = containerURL ?? FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroupIdentifier
        )
    }

    func beginBroadcast() {
        guard let stopURL else {
            return
        }
        try? FileManager.default.removeItem(at: stopURL)
    }

    func requestStop() {
        guard let stopURL else {
            return
        }
        try? Data().write(to: stopURL, options: .atomic)
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(Self.notificationName as CFString),
            nil,
            nil,
            true
        )
    }

    var isStopRequested: Bool {
        guard let stopURL else {
            return false
        }
        return FileManager.default.fileExists(atPath: stopURL.path)
    }

    private var stopURL: URL? {
        containerURL?.appendingPathComponent(Self.stopFileName)
    }

    private static var appGroupIdentifier: String {
        Bundle.main.object(forInfoDictionaryKey: "PointaAppGroup") as? String ?? ""
    }
}
