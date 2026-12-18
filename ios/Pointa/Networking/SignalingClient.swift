import Foundation
import os

enum SignalingError: LocalizedError {
    case invalidURL
    case missingRoomCode
    case notConnected

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return L10n("error_signaling_url")
        case .missingRoomCode:
            return L10n("error_room_code_length")
        case .notConnected:
            return L10n("error_signaling_not_connected")
        }
    }
}

@MainActor
final class SignalingClient {
    private let logger = Logger(subsystem: "com.pointa.app", category: "signaling")
    private let session: URLSession
    private let onConnected: () -> Void
    private let onMessage: (ServerMessage) -> Void
    private let onFailure: (String) -> Void
    private let onClosed: () -> Void
    private var socket: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?

    init(
        session: URLSession = .shared,
        onConnected: @escaping () -> Void,
        onMessage: @escaping (ServerMessage) -> Void,
        onFailure: @escaping (String) -> Void,
        onClosed: @escaping () -> Void
    ) {
        self.session = session
        self.onConnected = onConnected
        self.onMessage = onMessage
        self.onFailure = onFailure
        self.onClosed = onClosed
    }

    func connect(rawURL: String, role: PairRole, roomCode: RoomCode? = nil) async throws {
        guard let url = Self.validatedURL(rawURL) else {
            throw SignalingError.invalidURL
        }
        let initialMessage: ClientMessage
        switch role {
        case .learner:
            initialMessage = roomCode.map(ClientMessage.resume) ?? .register
        case .teacher:
            guard let roomCode else {
                throw SignalingError.missingRoomCode
            }
            initialMessage = .join(roomCode)
        }

        disconnect()
        let task = session.webSocketTask(with: url)
        socket = task
        task.resume()
        receiveTask = Task { [weak self] in
            await self?.receiveLoop(on: task)
        }
        try await send(initialMessage)
        onConnected()
    }

    func signal(_ data: SignalData) async throws {
        try await send(.signal(data))
    }

    func end() async {
        if socket != nil {
            try? await send(.bye)
        }
        disconnect()
    }

    func disconnect() {
        let oldSocket = socket
        socket = nil
        receiveTask?.cancel()
        receiveTask = nil
        oldSocket?.cancel(with: .goingAway, reason: nil)
    }

    private func send(_ message: ClientMessage) async throws {
        guard let socket else {
            throw SignalingError.notConnected
        }
        let encoded = try message.encodedString()
        try await socket.send(.string(encoded))
    }

    private func receiveLoop(on task: URLSessionWebSocketTask) async {
        while !Task.isCancelled {
            do {
                let message = try await task.receive()
                let rawValue: String
                switch message {
                case .string(let value):
                    rawValue = value
                case .data(let data):
                    guard let value = String(data: data, encoding: .utf8) else {
                        onFailure(L10n("error_signal_decode"))
                        continue
                    }
                    rawValue = value
                @unknown default:
                    onFailure(L10n("error_signal_unknown"))
                    continue
                }
                onMessage(try ServerMessage(jsonString: rawValue))
            } catch {
                guard socket === task else {
                    return
                }
                socket = nil
                receiveTask = nil
                logger.error("WebSocket receive failed: \(error.localizedDescription, privacy: .public)")
                onFailure(error.localizedDescription)
                return
            }
        }
    }

    private static func validatedURL(_ rawValue: String) -> URL? {
        guard let url = URL(string: rawValue.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.host != nil else {
            return nil
        }
        #if DEBUG
        let schemes = ["wss", "ws"]
        #else
        let schemes = ["wss"]
        #endif
        guard let scheme = url.scheme, schemes.contains(scheme) else {
            return nil
        }
        return url
    }
}
