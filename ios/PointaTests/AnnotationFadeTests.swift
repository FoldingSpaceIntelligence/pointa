import XCTest
@testable import Pointa

final class AnnotationFadeTests: XCTestCase {
    func testMarkStaysOpaqueUntilTheLast650Milliseconds() {
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 0, ttlMs: 3000), 1)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 2350, ttlMs: 3000), 1)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 2675, ttlMs: 3000), 0.5, accuracy: 0.0001)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 3000, ttlMs: 3000), 0)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 3400, ttlMs: 3000), 0)
    }

    func testShorterTTLFadesAcrossItsWholeLife() {
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 0, ttlMs: 400), 1)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 200, ttlMs: 400), 0.5, accuracy: 0.0001)
        XCTAssertEqual(AnnotationFade.opacity(ageMs: 400, ttlMs: 400), 0)
    }
}
