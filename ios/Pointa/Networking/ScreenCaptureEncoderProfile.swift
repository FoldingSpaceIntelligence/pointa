import Foundation

enum ScreenCaptureEncoderProfile {
    struct Size: Equatable {
        let width: Int
        let height: Int
    }

    static let maxLongEdge = 1280

    static func outputSize(width: Int, height: Int) -> Size? {
        guard width > 0, height > 0 else {
            return nil
        }
        let scale = min(1, Double(maxLongEdge) / Double(max(width, height)))
        let scaledWidth = even(max(2, Int((Double(width) * scale).rounded())))
        let scaledHeight = even(max(2, Int((Double(height) * scale).rounded())))
        return Size(width: scaledWidth, height: scaledHeight)
    }

    private static func even(_ value: Int) -> Int {
        value.isMultiple(of: 2) ? value : value - 1
    }
}
