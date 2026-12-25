import CoreGraphics
import Foundation

enum TeacherCallHint {
    static let visibleSeconds: TimeInterval = 8
}

enum TeacherMarkGesture {
    static let tapMaxDuration: TimeInterval = 0.32
    static let touchSlop: CGFloat = 8

    enum Kind: Equatable {
        case point
        case stroke
        case ignore
    }

    static func classify(distance: CGFloat, duration: TimeInterval, slop: CGFloat = touchSlop) -> Kind {
        if distance > slop {
            return .stroke
        }
        if duration < tapMaxDuration {
            return .point
        }
        return .ignore
    }
}
