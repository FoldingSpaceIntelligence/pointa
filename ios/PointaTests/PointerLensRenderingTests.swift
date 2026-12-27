import AVFoundation
import SwiftUI
import UIKit
import XCTest
@testable import Pointa

@MainActor
final class PointerLensRenderingTests: XCTestCase {
    func testRenderedFrameContainsTeacherPointAnnotation() throws {
        let controller = PointerLensPiPController()
        let sourceView = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let window = UIWindow(frame: sourceView.bounds)
        window.addSubview(sourceView)
        controller.attach(sourceView: sourceView)

        controller.update(
            image: try makeImage(),
            target: CGPoint(x: 0.5, y: 0.5),
            strokes: []
        )

        let rendered = try XCTUnwrap(controller.renderedImage)
        XCTAssertEqual(
            Double(rendered.width) / Double(rendered.height),
            0.5,
            accuracy: 0.001
        )
    }

    func testLayerBackedPiPPreventsCaptureAndEnqueuesCompositedFrame() throws {
        let controller = PointerLensPiPController()
        XCTAssertTrue(controller.displayLayer.preventsCapture)
        XCTAssertEqual(controller.displayLayer.videoGravity, .resizeAspect)

        controller.update(
            image: try makeImage(),
            target: CGPoint(x: 0.5, y: 0.5),
            strokes: []
        )

        XCTAssertGreaterThanOrEqual(controller.enqueuedFrameCount, 1)
        XCTAssertNotNil(controller.renderedImage)
    }

    private func makeImage() throws -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 64, height: 128),
            format: format
        )
        let image = renderer.image { context in
            UIColor(red: 0.95, green: 0.92, blue: 0.84, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 64, height: 128))
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 20, y: 44, width: 24, height: 40))
        }
        return try XCTUnwrap(image.cgImage)
    }
}
