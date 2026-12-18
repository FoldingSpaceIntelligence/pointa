import CoreVideo
import Foundation
import WebRTC

struct WebRTCIceServer: Sendable {
    let urls: [String]
    let username: String?
    let credential: String?
}

final class WebRTCSession: NSObject {
    enum Role: Sendable {
        case learner
        case teacher
    }

    enum ConnectionState: Equatable, Sendable {
        case connecting
        case connected
        case disconnected
        case failed(String)
    }

    var onSignal: ((SignalData) -> Void)?
    var onRemoteVideoTrack: ((RTCVideoTrack) -> Void)?
    var onAnnotationData: ((Data) -> Void)?
    var onConnectionState: ((ConnectionState) -> Void)?
    var onDataChannelOpen: (() -> Void)?

    private static let factory: RTCPeerConnectionFactory = {
        RTCInitializeSSL()
        return RTCPeerConnectionFactory(
            encoderFactory: RTCDefaultVideoEncoderFactory(),
            decoderFactory: RTCDefaultVideoDecoderFactory()
        )
    }()

    private let role: Role
    private let peerConnection: RTCPeerConnection
    private let videoSource: RTCVideoSource?
    private var videoCapturer: PixelBufferVideoCapturer?
    private var dataChannel: RTCDataChannel?
    private var pendingCandidates: [RTCIceCandidate] = []
    private var hasRemoteDescription = false
    private var captureOutputSize: ScreenCaptureEncoderProfile.Size?

    init(role: Role, iceServers: [WebRTCIceServer]) {
        self.role = role

        let configuration = RTCConfiguration()
        configuration.iceServers = iceServers.map {
            RTCIceServer(
                urlStrings: $0.urls,
                username: $0.username,
                credential: $0.credential
            )
        }
        configuration.sdpSemantics = .unifiedPlan
        configuration.bundlePolicy = .maxBundle
        configuration.continualGatheringPolicy = .gatherContinually

        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                kRTCMediaConstraintsOfferToReceiveAudio: kRTCMediaConstraintsValueTrue,
                kRTCMediaConstraintsOfferToReceiveVideo: kRTCMediaConstraintsValueTrue
            ],
            optionalConstraints: ["DtlsSrtpKeyAgreement": kRTCMediaConstraintsValueTrue]
        )

        guard let peerConnection = Self.factory.peerConnection(
            with: configuration,
            constraints: constraints,
            delegate: nil
        ) else {
            preconditionFailure("Unable to create RTCPeerConnection")
        }
        self.peerConnection = peerConnection

        switch role {
        case .learner:
            let source = Self.factory.videoSource(forScreenCast: true)
            videoSource = source
            videoCapturer = PixelBufferVideoCapturer(delegate: source)
        case .teacher:
            videoSource = nil
        }

        super.init()
        peerConnection.delegate = self
        configureAudio()
        addMicrophone()
        if role == .learner {
            addScreenTrack()
            createAnnotationChannel()
        }
    }

    func makeOffer() async throws -> SignalData {
        guard role == .learner else {
            throw SignalingError.notConnected
        }
        let sdp: RTCSessionDescription = try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<RTCSessionDescription, Error>) in
            peerConnection.offer(for: offerAnswerConstraints) { description, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let description {
                    continuation.resume(returning: description)
                } else {
                    continuation.resume(throwing: SignalingError.notConnected)
                }
            }
        }
        try await setLocalDescription(sdp)
        return try WebRTCSignalMapper.sdp(kind: .offer, value: sdp.sdp)
    }

    func accept(remote description: SignalData) async throws {
        guard let type = descriptionSdpType(for: description.kind),
              let sdp = description.sdp else {
            throw ProtocolError.invalidMessage("unsupported remote description")
        }
        let remote = RTCSessionDescription(type: type, sdp: sdp)
        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            peerConnection.setRemoteDescription(remote) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
        hasRemoteDescription = true
        try await flushPendingCandidates()
    }

    func makeAnswer() async throws -> SignalData {
        guard role == .teacher else {
            throw SignalingError.notConnected
        }
        let sdp: RTCSessionDescription = try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<RTCSessionDescription, Error>) in
            peerConnection.answer(for: offerAnswerConstraints) { description, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let description {
                    continuation.resume(returning: description)
                } else {
                    continuation.resume(throwing: SignalingError.notConnected)
                }
            }
        }
        try await setLocalDescription(sdp)
        return try WebRTCSignalMapper.sdp(kind: .answer, value: sdp.sdp)
    }

    func addRemoteCandidate(_ signal: SignalData) async throws {
        guard signal.kind == "candidate",
              let sdp = signal.sdp,
              let index = signal.sdpMLineIndex else {
            throw ProtocolError.invalidMessage("invalid remote candidate")
        }
        let candidate = RTCIceCandidate(
            sdp: sdp,
            sdpMLineIndex: Int32(index),
            sdpMid: signal.sdpMid
        )
        if hasRemoteDescription {
            try await add(candidate)
        } else {
            pendingCandidates.append(candidate)
        }
    }

    func capture(pixelBuffer: CVPixelBuffer, timestampNs: Int64, rotation: RTCVideoRotation = ._0) {
        updateCaptureOutputFormatIfNeeded(for: pixelBuffer)
        videoCapturer?.capture(
            pixelBuffer,
            timestampNs: timestampNs,
            rotation: rotation
        )
    }

    func send(_ annotation: AnnotationMessage) {
        guard dataChannel != nil else {
            return
        }
        switch annotation {
        case .clear:
            sendJSON(["v": 1, "type": "clear"])
        case .point(let point):
            sendJSON([
                "v": 1,
                "type": "point",
                "id": point.id,
                "x": point.point.x,
                "y": point.point.y,
                "ttl": point.ttl
            ])
        case .stroke(let stroke):
            sendJSON([
                "v": 1,
                "type": "stroke",
                "id": stroke.id,
                "points": stroke.points.map { [$0.x, $0.y] },
                "width": stroke.width,
                "ttl": stroke.ttl
            ])
        }
    }

    func setMicrophoneEnabled(_ enabled: Bool) {
        peerConnection.senders
            .compactMap { $0.track as? RTCAudioTrack }
            .forEach { $0.isEnabled = enabled }
    }

    func close() {
        dataChannel?.close()
        dataChannel = nil
        peerConnection.close()
    }

    private var offerAnswerConstraints: RTCMediaConstraints {
        RTCMediaConstraints(
            mandatoryConstraints: [
                kRTCMediaConstraintsOfferToReceiveAudio: kRTCMediaConstraintsValueTrue,
                kRTCMediaConstraintsOfferToReceiveVideo: kRTCMediaConstraintsValueTrue
            ],
            optionalConstraints: nil
        )
    }

    private func configureAudio() {
        let audioSession = RTCAudioSession.sharedInstance()
        audioSession.lockForConfiguration()
        defer {
            audioSession.unlockForConfiguration()
        }
        do {
            try audioSession.setCategory(
                .playAndRecord,
                with: [.defaultToSpeaker, .allowBluetooth]
            )
            try audioSession.setMode(.videoChat)
            try audioSession.overrideOutputAudioPort(.speaker)
            try audioSession.setPreferredSampleRate(48_000)
            try audioSession.setPreferredIOBufferDuration(0.01)
            try audioSession.setActive(true)
        } catch {
            emitOnMain { [weak self] in
                self?.onConnectionState?(.failed(L10n("error_audio_session_failed", error.localizedDescription)))
            }
        }
    }

    private func addMicrophone() {
        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                "googAutoGainControl": "true",
                "googNoiseSuppression": "true",
                "googEchoCancellation": "true"
            ],
            optionalConstraints: nil
        )
        let source = Self.factory.audioSource(with: constraints)
        let track = Self.factory.audioTrack(with: source, trackId: "pointa-audio")
        peerConnection.add(track, streamIds: ["pointa"])
    }

    private func addScreenTrack() {
        guard let videoSource else {
            return
        }
        let track = Self.factory.videoTrack(
            with: videoSource,
            trackId: "pointa-screen"
        )
        peerConnection.add(track, streamIds: ["pointa"])
    }

    private func updateCaptureOutputFormatIfNeeded(for pixelBuffer: CVPixelBuffer) {
        guard let videoSource,
              let size = ScreenCaptureEncoderProfile.outputSize(
                  width: CVPixelBufferGetWidth(pixelBuffer),
                  height: CVPixelBufferGetHeight(pixelBuffer)
              ),
              size != captureOutputSize else {
            return
        }
        captureOutputSize = size
        videoSource.adaptOutputFormat(
            toWidth: Int32(size.width),
            height: Int32(size.height),
            fps: 15
        )
    }

    private func createAnnotationChannel() {
        let configuration = RTCDataChannelConfiguration()
        configuration.isOrdered = true
        guard let channel = peerConnection.dataChannel(
            forLabel: "annotations",
            configuration: configuration
        ) else {
            return
        }
        channel.delegate = self
        dataChannel = channel
    }

    private func setLocalDescription(_ description: RTCSessionDescription) async throws {
        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            peerConnection.setLocalDescription(description) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    private func add(_ candidate: RTCIceCandidate) async throws {
        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            peerConnection.add(candidate) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    private func flushPendingCandidates() async throws {
        let candidates = pendingCandidates
        pendingCandidates.removeAll()
        for candidate in candidates {
            try await add(candidate)
        }
    }

    private func descriptionSdpType(for kind: String) -> RTCSdpType? {
        switch kind {
        case "offer":
            return .offer
        case "answer":
            return .answer
        default:
            return nil
        }
    }

    private func sendJSON(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object) else {
            return
        }
        dataChannel?.sendData(RTCDataBuffer(data: data, isBinary: false))
    }

    private func emitOnMain(_ action: @escaping () -> Void) {
        if Thread.isMainThread {
            action()
        } else {
            DispatchQueue.main.async(execute: action)
        }
    }
}

extension WebRTCSession: RTCPeerConnectionDelegate {
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange stateChanged: RTCSignalingState) {}

    func peerConnection(_ peerConnection: RTCPeerConnection, didAdd stream: RTCMediaStream) {
        if let track = stream.videoTracks.first {
            emitOnMain { [weak self] in
                self?.onRemoteVideoTrack?(track)
            }
        }
    }

    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove stream: RTCMediaStream) {}

    func peerConnectionShouldNegotiate(_ peerConnection: RTCPeerConnection) {}

    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceConnectionState) {
        switch newState {
        case .checking, .new:
            emitOnMain { [weak self] in self?.onConnectionState?(.connecting) }
        case .connected, .completed:
            emitOnMain { [weak self] in self?.onConnectionState?(.connected) }
        case .disconnected:
            emitOnMain { [weak self] in self?.onConnectionState?(.disconnected) }
        case .failed:
            emitOnMain { [weak self] in
                self?.onConnectionState?(.failed(L10n("error_webrtc_network_failed")))
            }
        default:
            break
        }
    }

    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceGatheringState) {}

    func peerConnection(_ peerConnection: RTCPeerConnection, didGenerate candidate: RTCIceCandidate) {
        guard let signal = try? WebRTCSignalMapper.candidate(
            sdp: candidate.sdp,
            sdpMid: candidate.sdpMid,
            sdpMLineIndex: Int(candidate.sdpMLineIndex)
        ) else {
            return
        }
        emitOnMain { [weak self] in self?.onSignal?(signal) }
    }

    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove candidates: [RTCIceCandidate]) {}

    func peerConnection(_ peerConnection: RTCPeerConnection, didOpen dataChannel: RTCDataChannel) {
        dataChannel.delegate = self
        self.dataChannel = dataChannel
        emitOnMain { [weak self] in self?.onDataChannelOpen?() }
    }

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didAdd receiver: RTCRtpReceiver,
        streams: [RTCMediaStream]
    ) {
        if let track = receiver.track as? RTCVideoTrack {
            emitOnMain { [weak self] in
                self?.onRemoteVideoTrack?(track)
            }
        }
    }
}

extension WebRTCSession: RTCDataChannelDelegate {
    func dataChannelDidChangeState(_ dataChannel: RTCDataChannel) {
        if dataChannel.readyState == .open {
            emitOnMain { [weak self] in self?.onDataChannelOpen?() }
        }
    }

    func dataChannel(
        _ dataChannel: RTCDataChannel,
        didReceiveMessageWith buffer: RTCDataBuffer
    ) {
        emitOnMain { [weak self] in self?.onAnnotationData?(buffer.data) }
    }
}

private final class PixelBufferVideoCapturer: RTCVideoCapturer {
    func capture(
        _ pixelBuffer: CVPixelBuffer,
        timestampNs: Int64,
        rotation: RTCVideoRotation
    ) {
        let frame = RTCVideoFrame(
            buffer: RTCCVPixelBuffer(pixelBuffer: pixelBuffer),
            rotation: rotation,
            timeStampNs: timestampNs
        )
        delegate?.capturer(self, didCapture: frame)
    }
}
