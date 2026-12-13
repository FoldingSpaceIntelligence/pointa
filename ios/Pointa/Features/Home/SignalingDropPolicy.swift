import Foundation

enum SignalingDropPolicy {
    static let weakMediaStatus = "信号弱，画面继续"

    enum Outcome: Equatable {
        case ignore
        case keepEstablishedMedia
        case resumeLearnerRoom
        case fail
    }

    static func outcome(
        sessionEnded: Bool,
        hasMedia: Bool,
        isLearner: Bool,
        hasRoomCode: Bool
    ) -> Outcome {
        if sessionEnded {
            return .ignore
        }
        if hasMedia {
            return .keepEstablishedMedia
        }
        if isLearner && hasRoomCode {
            return .resumeLearnerRoom
        }
        return .fail
    }
}

enum CallConnectionStatus {
    static func text(phase: HomeViewModel.Phase, signalingNote: String?) -> String {
        if let signalingNote, !signalingNote.isEmpty {
            return signalingNote
        }
        switch phase {
        case .paired:
            return "已连接"
        case .ended(let message), .failed(let message):
            return message
        default:
            return "连接中…"
        }
    }
}
