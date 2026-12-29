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
        case ended(String)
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
            case .ended(let message), .failed(let message):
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
    @Published private(set) var remotePointOpacity = 1.0
    @Published private(set) var activeStrokes: [StrokeAnnotation] = []
    @Published private(set) var strokeOpacities: [String: Double] = [:]
    @Published private(set) var isMicrophoneMuted = false
    @Published private(set) var isMicrophoneAvailable = true
    @Published private(set) var isScreenSharing = false
    @Published private(set) var localScreenImage: UIImage?
    @Published private(set) var isPointerLensActive = false
    @Published private(set) var signalingNote: String?
    @Published private(set) var pointerLensError: String?

    private var signaling: SignalingClient?
    private var webRTC: WebRTCSession?
    private let replayKitReceiver = ReplayKitFrameReceiver()
    private var pendingMediaSignals: [SignalData] = []
    private var pointShownAt: Date?
    private var strokeShownAt: [String: Date] = [:]
    private var annotationClock: Task<Void, Never>?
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
        if mode == .learner {
            prepareLearnerMicrophone()
        }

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
        releaseCall(stopBroadcast: mode == .learner, next: .idle)
    }

    func requestHelpAgain() {
        guard mode == .learner, case .ended = phase else {
            return
        }
        start()
    }

    private func prepareLearnerMicrophone() {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            isMicrophoneAvailable = true
        case .denied:
            isMicrophoneAvailable = false
        case .undetermined:
            session.requestRecordPermission { [weak self] granted in
                Task { @MainActor in
                    self?.isMicrophoneAvailable = granted
                    if !granted {
                        self?.webRTC?.setMicrophoneEnabled(false)
                    }
                }
            }
        @unknown default:
            isMicrophoneAvailable = false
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
                targetOpacity: self?.remotePointOpacity ?? 1,
                strokes: self?.activeStrokes ?? [],
                strokeOpacities: self?.strokeOpacities ?? [:]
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
            pointerLensError = "系统暂时无法启动指点镜"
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
            targetOpacity: remotePointOpacity,
            strokes: activeStrokes,
            strokeOpacities: strokeOpacities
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

    func handle(_ message: ServerMessage) {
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
            releaseCall(
                stopBroadcast: mode == .learner,
                next: mode == .learner ? .ended("家人已结束这次帮助") : .idle
            )
        case .expired:
            releaseCall(
                stopBroadcast: mode == .learner,
                next: mode == .learner ? .ended("旧房间号已经失效") : .idle
            )
        case .error(let code):
            let message = Self.message(for: code)
            if mode == .learner {
                releaseCall(stopBroadcast: true, next: .ended(message))
            } else {
                signalingNote = nil
                roomCode = nil
                phase = .failed(message)
            }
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
            let capturesMicrophone = role == .teacher || self.isMicrophoneAvailable
            let session = WebRTCSession(
                role: role == .learner ? .learner : .teacher,
                iceServers: iceServers,
                capturesMicrophone: capturesMicrophone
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
                guard let self, !self.callHasFinished else {
                    return
                }
                self.phase = .paired
            }
            session.onConnectionState = { [weak self] state in
                guard let self, !self.callHasFinished else {
                    return
                }
                switch state {
                case .connected:
                    self.phase = .paired
                case .disconnected:
                    self.phase = .connecting
                case .failed(let message):
                    if self.mode == .learner {
                        self.releaseCall(stopBroadcast: true, next: .ended(message))
                    } else {
                        self.phase = .failed(message)
                    }
                case .connecting:
                    self.phase = .connecting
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
            clearAnnotations()
        case .stroke(let stroke):
            present(stroke)
        }
    }

    func applyAnnotationFade(at now: Date) {
        if let point = remoteAnnotationPoint, let shownAt = pointShownAt {
            let opacity = AnnotationFade.opacity(
                ageMs: ageMs(from: shownAt, to: now),
                ttlMs: point.ttl
            )
            if opacity <= 0 {
                remoteAnnotationPoint = nil
                pointShownAt = nil
                remotePointOpacity = 1
            } else {
                remotePointOpacity = opacity
            }
        } else {
            remotePointOpacity = 1
        }

        var kept: [StrokeAnnotation] = []
        var opacities: [String: Double] = [:]
        for stroke in activeStrokes {
            guard let shownAt = strokeShownAt[stroke.id] else {
                continue
            }
            let opacity = AnnotationFade.opacity(
                ageMs: ageMs(from: shownAt, to: now),
                ttlMs: stroke.ttl
            )
            if opacity <= 0 {
                strokeShownAt[stroke.id] = nil
                continue
            }
            kept.append(stroke)
            opacities[stroke.id] = opacity
        }
        activeStrokes = kept
        strokeOpacities = opacities
        refreshPointerLensAnnotations()
    }

    private func present(_ annotation: PointAnnotation) {
        remoteAnnotationPoint = annotation
        pointShownAt = Date()
        remotePointOpacity = 1
        refreshPointerLensAnnotations()
        armAnnotationClock()
    }

    private func present(_ stroke: StrokeAnnotation) {
        activeStrokes.removeAll { $0.id == stroke.id }
        activeStrokes.append(stroke)
        strokeShownAt[stroke.id] = Date()
        strokeOpacities[stroke.id] = 1
        refreshPointerLensAnnotations()
        armAnnotationClock()
    }

    private func clearAnnotations() {
        annotationClock?.cancel()
        annotationClock = nil
        remoteAnnotationPoint = nil
        pointShownAt = nil
        remotePointOpacity = 1
        activeStrokes.removeAll()
        strokeShownAt.removeAll()
        strokeOpacities.removeAll()
        refreshPointerLensAnnotations()
    }

    private func armAnnotationClock() {
        annotationClock?.cancel()
        annotationClock = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else {
                    return
                }
                guard let wait = self.millisecondsUntilFadeUpdate() else {
                    return
                }
                try? await Task.sleep(for: .milliseconds(wait))
                guard !Task.isCancelled else {
                    return
                }
                self.applyAnnotationFade(at: Date())
            }
        }
    }

    private func millisecondsUntilFadeUpdate() -> Int? {
        let now = Date()
        var waits: [Int] = []
        func consider(shownAt: Date, ttlMs: Int) {
            let age = ageMs(from: shownAt, to: now)
            let ttl = max(ttlMs, 1)
            let fade = min(AnnotationFade.durationMs, ttl)
            let solidUntil = ttl - fade
            if age >= ttl {
                waits.append(0)
            } else if age >= solidUntil {
                waits.append(50)
            } else {
                waits.append(max(1, solidUntil - age))
            }
        }
        if let point = remoteAnnotationPoint, let shownAt = pointShownAt {
            consider(shownAt: shownAt, ttlMs: point.ttl)
        }
        for stroke in activeStrokes {
            if let shownAt = strokeShownAt[stroke.id] {
                consider(shownAt: shownAt, ttlMs: stroke.ttl)
            }
        }
        return waits.min()
    }

    private func ageMs(from shownAt: Date, to now: Date) -> Int {
        max(0, Int((now.timeIntervalSince(shownAt) * 1000).rounded()))
    }

    private func handleSignalingFailure(_ message: String) {
        switch SignalingDropPolicy.outcome(
            sessionEnded: callHasFinished,
            hasMedia: webRTC != nil,
            isLearner: mode == .learner,
            hasRoomCode: roomCode != nil
        ) {
        case .ignore:
            return
        case .keepEstablishedMedia:
            signaling = nil
            isStarting = false
            signalingNote = SignalingDropPolicy.weakMediaStatus
            if phase != .paired {
                phase = .paired
            }
        case .resumeLearnerRoom:
            signaling = nil
            isStarting = false
            signalingNote = nil
            phase = .connecting
            scheduleLearnerResume(lastError: message)
        case .fail:
            if mode == .learner {
                releaseCall(stopBroadcast: true, next: .ended(message))
            } else {
                signaling = nil
                isStarting = false
                roomCode = nil
                signalingNote = nil
                phase = .failed(message)
            }
        }
    }

    private var callHasFinished: Bool {
        switch phase {
        case .idle, .ended:
            return true
        default:
            return false
        }
    }

    private func releaseCall(stopBroadcast: Bool, next: Phase) {
        if stopBroadcast {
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
        clearAnnotations()
        isMicrophoneMuted = false
        isScreenSharing = false
        localScreenImage = nil
        isPointerLensActive = false
        pointerLensError = nil
        signalingNote = nil
        pointerLens.stop()
        screenSharingExpiryTask?.cancel()
        pendingMediaSignals.removeAll()
        roomCode = nil
        isStarting = false
        phase = next
        Task {
            await client?.end()
        }
    }

    private func scheduleLearnerResume(lastError: String) {
        guard appIsActive, reconnectAttempts < 4 else {
            if !appIsActive, roomCode != nil {
                phase = .connecting
            } else if mode == .learner {
                releaseCall(stopBroadcast: true, next: .ended(lastError))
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
