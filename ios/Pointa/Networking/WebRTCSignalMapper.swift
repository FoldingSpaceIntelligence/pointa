import Foundation

enum WebRTCSdpKind: String, Sendable {
    case offer
    case answer
}

enum WebRTCSignalMappingError: LocalizedError {
    case emptySdp

    var errorDescription: String? {
        L10n("error_sdp_empty")
    }
}

enum WebRTCSignalMapper {
    static func sdp(kind: WebRTCSdpKind, value: String) throws -> SignalData {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else {
            throw WebRTCSignalMappingError.emptySdp
        }
        return try SignalData(kind: kind.rawValue, sdp: value)
    }

    static func candidate(
        sdp: String,
        sdpMid: String?,
        sdpMLineIndex: Int
    ) throws -> SignalData {
        try SignalData(
            kind: "candidate",
            sdp: sdp,
            sdpMid: sdpMid,
            sdpMLineIndex: sdpMLineIndex
        )
    }
}
