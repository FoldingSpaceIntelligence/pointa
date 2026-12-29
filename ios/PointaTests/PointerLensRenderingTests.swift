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
            targetOpacity: 1,
            strokes: [],
            strokeOpacities: [:]
        )

        let rendered = try XCTUnwrap(controller.renderedImage)
        XCTAssertEqual(
            Double(rendered.width) / Double(rendered.height),
            0.5,
            accuracy: 0.001
        )
    }

    func testFadedPointIsDimmerThanAFreshPoint() throws {
        let image = try makeImage()
        let fresh = try render(image: image, opacity: 1)
        let faded = try render(image: image, opacity: 0.2)
        XCTAssertGreaterThan(redness(of: fresh), redness(of: faded) + 200)
    }

    private func render(image: CGImage, opacity: Double) throws -> CGImage {
        let controller = PointerLensPiPController()
        controller.update(
            image: image,
            target: CGPoint(x: 0.5, y: 0.5),
            targetOpacity: opacity,
            strokes: [],
            strokeOpacities: [:]
        )
        return try XCTUnwrap(controller.renderedImage)
    }

    private func redness(of image: CGImage) -> Int {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return 0
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        var total = 0
        for index in stride(from: 0, to: pixels.count, by: 4) {
            total += Int(pixels[index])
        }
        return total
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
