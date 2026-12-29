import AVFoundation

enum LearnerMicrophone {
    static let unavailableWaitingText = "等家人输入房间号（麦克风未开启）"
    static let availableWaitingText = "正在等待家人输入"

    static func capturesMicrophone(_ permission: AVAudioSession.RecordPermission) -> Bool {
        switch permission {
        case .denied:
            return false
        case .granted, .undetermined:
            return true
        @unknown default:
            return false
        }
    }

    static func waitingText(microphoneAvailable: Bool) -> String {
        microphoneAvailable ? availableWaitingText : unavailableWaitingText
    }
}
