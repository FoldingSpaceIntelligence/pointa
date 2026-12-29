import Foundation
import AVFoundation
import UIKit
import WebRTC

enum LearnerRoomRecovery {
    static func shouldResume(
        appIsActive: Bool,
        mode: HomeViewModel.Mode,
        hasRoomCode: Bool,
        hasMedia: Bool,
        signalingIsActive: Bool,
        isStarting: Bool
    ) -> Bool {
        appIsActive &&
            mode == .learner &&
            hasRoomCode &&
            !hasMedia &&
            !signalingIsActive &&
            !isStarting
    }
}

@MainActor
final class HomeViewModel: ObservableObject {
    enum Mode: String, CaseIterable, Identifiable {
        case learner
        case teacher

        var id: String { rawValue }

        var title: String {
            switch self {
            case .learner:
                return L10n("role_learner_title")
            case .teacher:
                return L10n("role_teacher_title")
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
                return L10n("phase_idle")
            case .connecting:
                return L10n("phase_connecting")
            case .waiting:
                return L10n("phase_waiting")
            case .paired:
                return L10n("phase_paired")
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
    @Published private(set) var remoteVideoSize: CGSize?
    @Published private(set) var remoteAnnotationPoint: PointAnnotation?
    @Published private(set) var activeStrokes: [StrokeAnnotation] = []
    @Published private(set) var isMicrophoneMuted = false
    @Published private(set) var isScreenSharing = false
    @Published private(set) var localScreenImage: UIImage?
    @Published private(set) var isPointerLensActive = false
    @Published private(set) var pointerLensError: String?

    private var signaling: SignalingClient?
    private var webRTC: WebRTCSession?
    private let replayKitReceiver = ReplayKitFrameReceiver()
    private var pendingMediaSignals: [SignalData] = []
    private var annotationExpiryTask: Task<Void, Never>?
    private var strokeExpiryTasks: [String: Task<Void, Never>] = [:]
    private var screenSharingExpiryTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var reconnectAttempts = 0
    private var appIsActive = true
    private let pointerLens: any PointerLensControlling
    private let broadcastStopSignal: BroadcastStopSignal
    private static let customServerKey = "pointa.ios.customServerURL"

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

    init(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        pointerLens: (any PointerLensControlling)? = nil,
        broadcastStopSignal: BroadcastStopSignal = BroadcastStopSignal()
    ) {
        serverURL = ServerConfiguration.bundledURL?.absoluteString
            ?? environment["POINTAT_SERVER_URL"]
            ?? UserDefaults.standard.string(forKey: Self.customServerKey)
            ?? ""
        self.pointerLens = pointerLens ?? PointerLensPiPController()
        self.broadcastStopSignal = broadcastStopSignal

        self.pointerLens.onActiveChanged = { [weak self] active in
            self?.isPointerLensActive = active
        }
        self.pointerLens.onError = { [weak self] message in
            self?.pointerLensError = message
        }
    }

    func attachPointerLensSourceView(_ view: UIView) {
        pointerLens.attach(sourceView: view)
    }

    func saveServerURL(_ value: String) {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        serverURL = normalized
        UserDefaults.standard.set(normalized, forKey: Self.customServerKey)
    }

    func start() {
        guard canStart else {
            return
        }
        reconnectTask?.cancel()
        reconnectTask = nil
        reconnectAttempts = 0
        let room = mode == .teacher ? RoomCode(joinCode) : nil
        isStarting = true
        roomCode = nil
        phase = .connecting
        isScreenSharing = false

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
                handleSignalingFailure(error.localizedDescription)
            }
            isStarting = false
        }
    }

    func appDidBecomeActive() {
        appIsActive = true
        guard LearnerRoomRecovery.shouldResume(
            appIsActive: appIsActive,
            mode: mode,
            hasRoomCode: roomCode != nil,
            hasMedia: webRTC != nil,
            signalingIsActive: signaling != nil,
            isStarting: isStarting
        ) else {
            return
        }
        reconnectAttempts = 0
        resumeLearnerRoom()
    }

    func appDidEnterBackground() {
        appIsActive = false
        reconnectTask?.cancel()
        reconnectTask = nil
    }

    func endSession() {
        if mode == .learner {
            broadcastStopSignal.requestStop()
        }
        let client = signaling
        signaling = nil
        reconnectTask?.cancel()
        reconnectTask = nil
        reconnectAttempts = 0
        webRTC?.close()
        webRTC = nil
        replayKitReceiver.stop()
        remoteVideoTrack = nil
        remoteVideoSize = nil
        remoteAnnotationPoint = nil
        activeStrokes.removeAll()
        isMicrophoneMuted = false
        isScreenSharing = false
        localScreenImage = nil
        isPointerLensActive = false
        pointerLensError = nil
        pointerLens.stop()
        annotationExpiryTask?.cancel()
        strokeExpiryTasks.values.forEach { $0.cancel() }
        strokeExpiryTasks.removeAll()
        screenSharingExpiryTask?.cancel()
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

    func prepareForRole(_ role: Mode) {
        if phase != .idle || roomCode != nil || isScreenSharing {
            endSession()
        }
        joinCode = ""
        mode = role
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

    func sendStroke(points: [CGPoint], width: Double = 7) {
        let annotationPoints = points.compactMap {
            AnnotationPoint(x: $0.x, y: $0.y)
        }
        guard !annotationPoints.isEmpty else {
            return
        }
        let annotation = StrokeAnnotation(
            id: "s-\(Int(Date().timeIntervalSince1970 * 1000))",
            points: annotationPoints,
            width: min(max(width, 1), 64),
            ttl: 3000
        )
        webRTC?.send(.stroke(annotation))
        present(annotation)
    }

    func toggleMicrophone() {
        isMicrophoneMuted.toggle()
        webRTC?.setMicrophoneEnabled(!isMicrophoneMuted)
    }

    func updateRemoteVideoSize(_ size: CGSize) {
        guard size.width > 0, size.height > 0 else {
            return
        }
        remoteVideoSize = size
    }

    func startReplayKitReceiver() {
        replayKitReceiver.start { [weak self] pixelBuffer, timestamp, cgImage in
            self?.markScreenSharingFrame()
            self?.localScreenImage = UIImage(cgImage: cgImage)
            self?.pointerLens.update(
                image: cgImage,
                target: self?.pointerLensTarget,
                strokes: self?.activeStrokes ?? []
            )
            self?.webRTC?.capture(
                pixelBuffer: pixelBuffer,
                timestampNs: timestamp
            )
        }
    }

    @discardableResult
    func startPointerLens() -> Bool {
        pointerLensError = nil
        if !pointerLens.start(), pointerLensError == nil {
            pointerLensError = L10n("pointer_lens_error_generic")
            return false
        }
        return pointerLensError == nil
    }

    private var pointerLensTarget: CGPoint? {
        remoteAnnotationPoint.map {
            CGPoint(x: $0.point.x, y: $0.point.y)
        }
    }

    private func refreshPointerLensAnnotations() {
        pointerLens.updateAnnotations(
            target: pointerLensTarget,
            strokes: activeStrokes
        )
    }

    private func markScreenSharingFrame() {
        isScreenSharing = true
        screenSharingExpiryTask?.cancel()
        screenSharingExpiryTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(8))
            guard !Task.isCancelled else {
                return
            }
            self?.isScreenSharing = false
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
                self?.handleSignalingFailure(message)
            },
            onClosed: { [weak self] in
                guard let self, self.phase != .idle else {
                    return
                }
                if self.webRTC != nil {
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
            reconnectAttempts = 0
            phase = .waiting
        case .paired(_, let id):
            roomCode = id
            reconnectAttempts = 0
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
        remoteVideoSize = nil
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

    func handleAnnotationData(_ data: Data) {
        guard let raw = String(data: data, encoding: .utf8),
              let message = try? AnnotationMessage(jsonString: raw) else {
            return
        }
        switch message {
        case .point(let point):
            present(point)
        case .clear:
            remoteAnnotationPoint = nil
            activeStrokes.removeAll()
            strokeExpiryTasks.values.forEach { $0.cancel() }
            strokeExpiryTasks.removeAll()
            annotationExpiryTask?.cancel()
            refreshPointerLensAnnotations()
        case .stroke(let stroke):
            present(stroke)
        }
    }

    private func present(_ annotation: PointAnnotation) {
        annotationExpiryTask?.cancel()
        remoteAnnotationPoint = annotation
        refreshPointerLensAnnotations()
        let ttl = annotation.ttl
        annotationExpiryTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(ttl))
            guard !Task.isCancelled else {
                return
            }
            self?.remoteAnnotationPoint = nil
            self?.refreshPointerLensAnnotations()
        }
    }

    private func present(_ stroke: StrokeAnnotation) {
        strokeExpiryTasks[stroke.id]?.cancel()
        activeStrokes.removeAll { $0.id == stroke.id }
        activeStrokes.append(stroke)
        refreshPointerLensAnnotations()

        strokeExpiryTasks[stroke.id] = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(stroke.ttl))
            guard !Task.isCancelled else {
                return
            }
            self?.activeStrokes.removeAll { $0.id == stroke.id }
            self?.strokeExpiryTasks[stroke.id] = nil
            self?.refreshPointerLensAnnotations()
        }
    }

    private func handleSignalingFailure(_ message: String) {
        signaling = nil
        isStarting = false
        if mode == .learner, roomCode != nil, webRTC == nil {
            phase = .connecting
            scheduleLearnerResume(lastError: message)
            return
        }
        roomCode = nil
        phase = .failed(message)
    }

    private func scheduleLearnerResume(lastError: String) {
        guard appIsActive, reconnectAttempts < 4 else {
            if !appIsActive, roomCode != nil {
                phase = .connecting
            } else {
                phase = .failed(lastError)
            }
            return
        }
        reconnectTask?.cancel()
        reconnectAttempts += 1
        let attempt = reconnectAttempts
        reconnectTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500 * attempt))
            guard !Task.isCancelled else {
                return
            }
            self?.resumeLearnerRoom()
        }
    }

    private func resumeLearnerRoom() {
        guard appIsActive,
              mode == .learner,
              let roomCode,
              webRTC == nil,
              !isStarting else {
            return
        }
        isStarting = true
        phase = .connecting
        let client = makeClient()
        signaling?.disconnect()
        signaling = client
        let serverURL = serverURL

        Task {
            do {
                try await client.connect(
                    rawURL: serverURL,
                    role: .learner,
                    roomCode: roomCode
                )
            } catch {
                handleSignalingFailure(error.localizedDescription)
            }
            isStarting = false
        }
    }

    private static func message(for code: String) -> String {
        switch code {
        case "not_found":
            return L10n("error_not_found")
        case "already_paired":
            return L10n("error_already_paired")
        case "rate_limited":
            return L10n("error_rate_limited")
        case "not_in_session":
            return L10n("error_not_in_session")
        default:
            return L10n("error_signaling_code", code)
        }
    }
}
