import CoreImage
import Foundation
import ImageIO

@MainActor
final class ReplayKitFrameReceiver {
    private let imageContext = CIContext(options: [.cacheIntermediates: false])
    private var timer: Timer?
    private var lastModificationDate: Date?
    private var onFrame: ((CVPixelBuffer, Int64, CGImage) -> Void)?

    func start(onFrame: @escaping (CVPixelBuffer, Int64, CGImage) -> Void) {
        stop()
        self.onFrame = onFrame
        discardStaleFrame()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.readLatestFrame()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        lastModificationDate = nil
        onFrame = nil
    }

    private func readLatestFrame() {
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupIdentifier
        ) else {
            return
        }
        let url = container.appendingPathComponent("pointa-screen-frame.jpg")
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let modificationDate = attributes[.modificationDate] as? Date,
              modificationDate != lastModificationDate,
              let data = try? Data(contentsOf: url),
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return
        }
        let image = CIImage(cgImage: cgImage)
        lastModificationDate = modificationDate

        let width = Int(image.extent.width)
        let height = Int(image.extent.height)
        guard width > 0, height > 0 else {
            return
        }
        var pixelBuffer: CVPixelBuffer?
        let pixelAttributes: [CFString: Any] = [
            kCVPixelBufferIOSurfacePropertiesKey: [:]
        ]
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            pixelAttributes as CFDictionary,
            &pixelBuffer
        )
        guard status == kCVReturnSuccess, let pixelBuffer else {
            return
        }
        imageContext.render(
            image,
            to: pixelBuffer,
            bounds: image.extent,
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )
        onFrame?(
            pixelBuffer,
            Int64(Date().timeIntervalSince1970 * 1_000_000_000),
            cgImage
        )
    }

    private func discardStaleFrame() {
        lastModificationDate = nil
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupIdentifier
        ) else {
            return
        }
        let url = container.appendingPathComponent("pointa-screen-frame.jpg")
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
        }
        if FileManager.default.fileExists(atPath: url.path) {
            lastModificationDate = Date()
        }
    }

    private var appGroupIdentifier: String {
        Bundle.main.object(forInfoDictionaryKey: "PointaAppGroup") as? String ?? ""
    }
}
