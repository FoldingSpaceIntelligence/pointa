import Foundation

enum AnnotationFade {
    static let durationMs = 650

    /// Full opacity until the last 650ms, then a linear fade. Age at or past `ttlMs` is gone.
    static func opacity(ageMs: Int, ttlMs: Int) -> Double {
        let ttl = max(ttlMs, 1)
        let fade = min(durationMs, ttl)
        let solidUntil = ttl - fade
        if ageMs <= solidUntil {
            return 1
        }
        if ageMs >= ttl {
            return 0
        }
        return 1 - Double(ageMs - solidUntil) / Double(fade)
    }
}
