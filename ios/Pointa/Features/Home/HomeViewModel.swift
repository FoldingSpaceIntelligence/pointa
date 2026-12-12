import Foundation
import WebRTC

@MainActor
final class HomeViewModel: ObservableObject {
    enum Mode: String, CaseIterable, Identifiable {
        case learner
        case teacher

        var id: String { rawValue }

        var title: String {
            switch self {
            case .learner:
                return "我不会"
            case .teacher:
                return "我来教"
            }
        }
    }

    enum Phase: Equatable {
        case idle
        case connecting
        case waiting
        case paired
        case failed(String)

        var title: String {
            switch self {
            case .idle:
                return "未连接"
            case .connecting:
                return "正在连接"
            case .waiting:
                return "等待家人加入"
            case .paired:
                return "已经连上家人"
            case .failed(let message):
                return message
            }
        }
    }

    @Published var mode: Mode = .learner
    @Published var serverURL: String
    @Published var joinCode = ""
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var roomCode: RoomCode?
    @Published private(set) var isStarting = false
    @Published private(set) var remoteVideoTrack: RTCVideoTrack?
    @Published private(set) var remoteAnnotationPoint: PointAnnotation?

    private var signaling: SignalingClient?
    private var webRTC: WebRTCSession?
    private let replayKitReceiver = ReplayKitFrameReceiver()
    private var pendingMediaSignals: [SignalData] = []
    private var annotationExpiryTask: Task<Void, Never>?

    var needsServerURL: Bool {
        serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var canStart: Bool {
        guard !isStarting, !needsServerURL else {
            return false
        }
        if mode == .teacher {
            return RoomCode(joinCode) != nil
        }
        return true
    }

    var shouldShowEndSession: Bool {
        phase != .idle || roomCode != nil
    }

    init(environment: [String: String] = ProcessInfo.processInfo.environment) {
        serverURL = ServerConfiguration.bundledURL?.absoluteString
            ?? environment["POINTAT_SERVER_URL"]
            ?? ""
    }

    func start() {
        guard canStart else {
            return
        }
        let room = mode == .teacher ? RoomCode(joinCode) : nil
        isStarting = true
        roomCode = nil
        phase = .connecting

        let client = makeClient()
        signaling?.disconnect()
        signaling = client

        Task {
            do {
                try await client.connect(
                    rawURL: serverURL,
                    role: mode == .learner ? .learner : .teacher,
                    roomCode: room
                )
            } catch {
                phase = .failed(error.localizedDescription)
                signaling = nil
            }
            isStarting = false
        }
    }

    func endSession() {
        let client = signaling
        signaling = nil
        webRTC?.close()
        webRTC = nil
        replayKitReceiver.stop()
        remoteVideoTrack = nil
        remoteAnnotationPoint = nil
        annotationExpiryTask?.cancel()
        pendingMediaSignals.removeAll()
        roomCode = nil
        phase = .idle
        Task {
            await client?.end()
        }
    }

    func updateJoinCode(_ rawValue: String) {
        joinCode = String(rawValue.filter(\.isNumber).prefix(6))
    }

    func sendPoint(x: Double, y: Double) {
        guard let point = AnnotationPoint(x: x, y: y) else {
            return
        }
        let annotation = PointAnnotation(
            id: "p-\(Int(Date().timeIntervalSince1970 * 1000))",
            point: point,
            ttl: 3000
        )
        webRTC?.send(.point(annotation))
        present(annotation)
    }

    func startReplayKitReceiver() {
        replayKitReceiver.start { [weak self] pixelBuffer, timestamp in
            self?.webRTC?.capture(
                pixelBuffer: pixelBuffer,
                timestampNs: timestamp
            )
        }
    }

    private func makeClient() -> SignalingClient {
        SignalingClient(
            onConnected: { [weak self] in
                guard let self else {
                    return
                }
                if self.mode == .teacher {
                    self.phase = .connecting
                } else {
                    self.phase = .waiting
                }
            },
            onMessage: { [weak self] message in
                self?.handle(message)
            },
            onFailure: { [weak self] message in
                self?.phase = .failed(message)
                self?.roomCode = nil
                self?.isStarting = false
            },
            onClosed: { [weak self] in
                guard let self, self.phase != .idle else {
                    return
                }
                self.phase = .idle
            }
        )
    }

    private func handle(_ message: ServerMessage) {
        switch message {
        case .registered(let id, _, _):
            roomCode = id
            phase = .waiting
        case .paired(_, let id):
            roomCode = id
            phase = .connecting
            startMedia(role: messageRole(message))
        case .peerLeft:
            roomCode = nil
            phase = .idle
            signaling?.disconnect()
            signaling = nil
        case .expired:
            roomCode = nil
            phase = .idle
        case .error(let code):
            roomCode = nil
            phase = .failed(Self.message(for: code))
        case .signal(let data):
            pendingMediaSignals.append(data)
            Task {
                await processPendingMediaSignals()
            }
        case .hello:
            break
        }
    }

    private func messageRole(_ message: ServerMessage) -> PairRole {
        if case .paired(let role, _) = message {
            return role
        }
        return mode == .learner ? .learner : .teacher
    }

    private func startMedia(role: PairRole) {
        webRTC?.close()
        webRTC = nil
        remoteVideoTrack = nil
        pendingMediaSignals.removeAll()
        let serverURL = serverURL

        Task {
            let iceServers = await IceConfigurationLoader.load(for: serverURL)
            let session = WebRTCSession(
                role: role == .learner ? .learner : .teacher,
                iceServers: iceServers
            )
            session.onSignal = { [weak self] signal in
                guard let self else {
                    return
                }
                Task {
                    try? await self.signaling?.signal(signal)
                }
            }
            session.onRemoteVideoTrack = { [weak self] track in
                self?.remoteVideoTrack = track
            }
            session.onAnnotationData = { [weak self] data in
                self?.handleAnnotationData(data)
            }
            session.onDataChannelOpen = { [weak self] in
                self?.phase = .paired
            }
            session.onConnectionState = { [weak self] state in
                switch state {
                case .connected:
                    self?.phase = .paired
                case .disconnected:
                    self?.phase = .connecting
                case .failed(let message):
                    self?.phase = .failed(message)
                case .connecting:
                    self?.phase = .connecting
                }
            }
            webRTC = session

            if role == .learner {
                do {
                    let offer = try await session.makeOffer()
                    try await signaling?.signal(offer)
                } catch {
                    phase = .failed(error.localizedDescription)
                }
            }
            await processPendingMediaSignals()
        }
    }

    private func processPendingMediaSignals() async {
        guard let session = webRTC, !pendingMediaSignals.isEmpty else {
            return
        }
        let signals = pendingMediaSignals
        pendingMediaSignals.removeAll()

        for signal in signals {
            do {
                switch signal.kind {
                case "offer":
                    try await session.accept(remote: signal)
                    let answer = try await session.makeAnswer()
                    try await signaling?.signal(answer)
                case "answer":
                    try await session.accept(remote: signal)
                case "candidate":
                    try await session.addRemoteCandidate(signal)
                case "capabilities":
                    break
                default:
                    break
                }
            } catch {
                phase = .failed(error.localizedDescription)
            }
        }
    }

    private func handleAnnotationData(_ data: Data) {
        guard let raw = String(data: data, encoding: .utf8),
              let message = try? AnnotationMessage(jsonString: raw) else {
            return
        }
        switch message {
        case .point(let point):
            present(point)
        case .clear:
            remoteAnnotationPoint = nil
            annotationExpiryTask?.cancel()
        case .stroke:
            break
        }
    }

    private func present(_ annotation: PointAnnotation) {
        annotationExpiryTask?.cancel()
        remoteAnnotationPoint = annotation
        let ttl = annotation.ttl
        annotationExpiryTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(ttl))
            guard !Task.isCancelled else {
                return
            }
            self?.remoteAnnotationPoint = nil
        }
    }

    private static func message(for code: String) -> String {
        switch code {
        case "not_found":
            return "数字不存在或已经过期"
        case "already_paired":
            return "这通连接已经结束"
        case "rate_limited":
            return "尝试次数太多，请稍后再试"
        case "not_in_session":
            return "双方还没有连接"
        default:
            return "信令错误：\(code)"
        }
    }
}
