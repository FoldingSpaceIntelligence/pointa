import XCTest
@testable import Pointa

final class PointerLensGeometryTests: XCTestCase {
    func testFocusRegionCentersNormalAnnotationAndPreservesViewportAspect() {
        let region = PointerLensGeometry.focusedRegion(
            target: CGPoint(x: 0.5, y: 0.5),
            zoom: 2,
            sourceAspect: 0.5,
            viewportAspect: 0.8
        )

        XCTAssertEqual(region.midX, 0.5, accuracy: 0.0001)
        XCTAssertEqual(region.midY, 0.5, accuracy: 0.0001)
        XCTAssertEqual(region.width, 0.5, accuracy: 0.0001)
        XCTAssertEqual(
            region.width * 0.5 / region.height,
            0.8,
            accuracy: 0.0001
        )
    }

    func testFocusRegionClampsAtTopRightEdge() {
        let region = PointerLensGeometry.focusedRegion(
            target: CGPoint(x: 0.96, y: 0.04),
            zoom: 2,
            sourceAspect: 0.5,
            viewportAspect: 0.8
        )

        XCTAssertLessThanOrEqual(region.maxX, 1.0001)
        XCTAssertGreaterThanOrEqual(region.minX, -0.0001)
        XCTAssertLessThanOrEqual(region.maxY, 1.0001)
        XCTAssertGreaterThanOrEqual(region.minY, -0.0001)
        XCTAssertLessThanOrEqual(region.midX, 0.96)
        XCTAssertGreaterThanOrEqual(region.midY, 0.04)
    }

    func testAnnotationMapsToLensCoordinates() {
        let region = CGRect(x: 0.4, y: 0.1, width: 0.2, height: 0.25)
        let point = PointerLensGeometry.lensPoint(
            for: CGPoint(x: 0.45, y: 0.2),
            region: region
        )

        XCTAssertEqual(point.x, 0.25, accuracy: 0.0001)
        XCTAssertEqual(point.y, 0.4, accuracy: 0.0001)
    }

    func testLensFrameStaysInsideContainerAfterDrag() {
        let container = CGRect(x: 0, y: 0, width: 390, height: 844)
        let frame = CGRect(x: 320, y: 760, width: 190, height: 230)
        let clamped = PointerLensGeometry.clampedLensFrame(frame, in: container)

        XCTAssertGreaterThanOrEqual(clamped.minX, container.minX)
        XCTAssertGreaterThanOrEqual(clamped.minY, container.minY)
        XCTAssertLessThanOrEqual(clamped.maxX, container.maxX)
        XCTAssertLessThanOrEqual(clamped.maxY, container.maxY)
    }

    func testVideoContentRectLetterboxesPortraitFrameInWideContainer() {
        let rect = PointerLensGeometry.videoContentRect(
            videoSize: CGSize(width: 1080, height: 2340),
            in: CGRect(x: 0, y: 0, width: 390, height: 300)
        )

        XCTAssertEqual(rect.height, 300, accuracy: 0.0001)
        XCTAssertEqual(rect.width, 138.4615, accuracy: 0.001)
        XCTAssertEqual(rect.midX, 195, accuracy: 0.0001)
        XCTAssertEqual(rect.midY, 150, accuracy: 0.0001)
    }
}
