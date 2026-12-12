import AVKit
import CoreImage
import SwiftUI
import UIKit

@MainActor
protocol PointerLensControlling: AnyObject {
    var displayLayer: AVSampleBufferDisplayLayer { get }
    var onActiveChanged: ((Bool) -> Void)? { get set }
    var onError: ((String) -> Void)? { get set }

    func start() -> Bool
    func stop()
    func update(
        image: CGImage,
        target: CGPoint?,
        strokes: [StrokeAnnotation]
    )
    func updateAnnotations(
        target: CGPoint?,
        strokes: [StrokeAnnotation]
    )
}

@MainActor
final class PointerLensPiPController: NSObject, PointerLensControlling {
    let displayLayer = AVSampleBufferDisplayLayer()

    var onActiveChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    private let imageContext = CIContext(options: [.cacheIntermediates: false])
    private var controller: AVPictureInPictureController?
    private var image: CGImage?
    private var target: CGPoint?
    private var strokes: [StrokeAnnotation] = []
    private var lastRenderTime: CFTimeInterval = 0
    private var timebase: CMTimebase?

    override init() {
        super.init()
        displayLayer.videoGravity = .resizeAspect
        displayLayer.preventsCapture = true
        var timebase: CMTimebase?
        if CMTimebaseCreateWithSourceClock(
            allocator: kCFAllocatorDefault,
            sourceClock: CMClockGetHostTimeClock(),
            timebaseOut: &timebase
        ) == noErr, let timebase {
            displayLayer.controlTimebase = timebase
            CMTimebaseSetRate(timebase, rate: 1)
            self.timebase = timebase
        }

        let source = AVPictureInPictureController.ContentSource(
            sampleBufferDisplayLayer: displayLayer,
            playbackDelegate: self
        )
        let controller = AVPictureInPictureController(contentSource: source)
        controller.delegate = self
        controller.canStartPictureInPictureAutomaticallyFromInline = true
        self.controller = controller
    }

    var isActive: Bool {
        controller?.isPictureInPictureActive == true
    }

    func start() -> Bool {
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            onError?("这台设备不支持系统指点镜")
            return false
        }
        guard let controller else {
            onError?("指点镜初始化失败")
            return false
        }
        guard image != nil else {
            onError?("还没有收到可显示的屏幕画面")
            return false
        }

        render(force: true)
        guard controller.isPictureInPicturePossible else {
            onError?("系统暂时无法启动指点镜，请稍后重试")
            return false
        }
        controller.startPictureInPicture()
        return true
    }

    func stop() {
        controller?.stopPictureInPicture()
        image = nil
        target = nil
        strokes.removeAll()
        displayLayer.flush()
        onActiveChanged?(false)
    }

    func update(
        image: CGImage,
        target: CGPoint?,
        strokes: [StrokeAnnotation]
    ) {
        self.image = image
        self.target = target
        self.strokes = strokes
        render(force: false)
    }

    func updateAnnotations(target: CGPoint?, strokes: [StrokeAnnotation]) {
        self.target = target
        self.strokes = strokes
        render(force: true)
    }

    private func render(force: Bool) {
        guard let image else {
            return
        }
        let now = CACurrentMediaTime()
        guard force || now - lastRenderTime >= 0.16 else {
            return
        }
        lastRenderTime = now

        let size = CGSize(width: image.width, height: image.height)
        let region = target.map {
            PointerLensGeometry.focusedRegion(
                target: $0,
                zoom: 2.2,
                sourceAspect: size.width / size.height,
                viewportAspect: size.width / size.height
            )
        } ?? CGRect(x: 0, y: 0, width: 1, height: 1)
        let renderer = UIGraphicsImageRenderer(size: size)
        let output = renderer.image { context in
            let sourceRect = CGRect(
                x: region.minX * size.width,
                y: region.minY * size.height,
                width: max(1, region.width * size.width),
                height: max(1, region.height * size.height)
            ).integral
            let cropped = image.cropping(to: sourceRect) ?? image
            UIImage(cgImage: cropped).draw(in: CGRect(origin: .zero, size: size))
            drawAnnotations(in: context.cgContext, size: size, region: region)
        }
        guard let outputImage = output.cgImage else {
            return
        }
        enqueue(outputImage)
    }

    private func drawAnnotations(
        in context: CGContext,
        size: CGSize,
        region: CGRect
    ) {
        let scale = max(size.width, size.height) / 390
        context.setLineCap(.round)
        context.setLineJoin(.round)

        for stroke in strokes {
            guard let first = stroke.points.first else {
                continue
            }
            let path = CGMutablePath()
            path.move(to: point(first, in: size, region: region))
            for value in stroke.points.dropFirst() {
                path.addLine(to: point(value, in: size, region: region))
            }

            context.addPath(path)
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.9).cgColor)
            context.setLineWidth(max(4, (stroke.width + 4) * scale * 0.35))
            context.strokePath()

            context.addPath(path)
            context.setStrokeColor(UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: 1).cgColor)
            context.setLineWidth(max(3, stroke.width * scale * 0.32))
            context.strokePath()
        }

        if let target {
            let lensTarget = PointerLensGeometry.lensPoint(for: target, region: region)
            let center = CGPoint(
                x: lensTarget.x * size.width,
                y: lensTarget.y * size.height
            )
            let radius = 20 * scale
            let rect = CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            )
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.92).cgColor)
            context.setLineWidth(5 * scale)
            context.strokeEllipse(in: rect)
            context.setStrokeColor(UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: 1).cgColor)
            context.setLineWidth(3 * scale)
            context.strokeEllipse(in: rect)
            context.setFillColor(UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: 1).cgColor)
            context.fillEllipse(
                in: CGRect(
                    x: center.x - 3 * scale,
                    y: center.y - 3 * scale,
                    width: 6 * scale,
                    height: 6 * scale
                )
            )
        }
    }

    private func point(
        _ value: AnnotationPoint,
        in size: CGSize,
        region: CGRect
    ) -> CGPoint {
        let point = PointerLensGeometry.lensPoint(
            for: CGPoint(x: value.x, y: value.y),
            region: region
        )
        return CGPoint(x: point.x * size.width, y: point.y * size.height)
    }

    private func enqueue(_ image: CGImage) {
        let width = image.width
        let height = image.height
        var pixelBuffer: CVPixelBuffer?
        let attributes: [CFString: Any] = [
            kCVPixelBufferIOSurfacePropertiesKey: [:]
        ]
        guard CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            attributes as CFDictionary,
            &pixelBuffer
        ) == kCVReturnSuccess, let pixelBuffer else {
            return
        }

        imageContext.render(
            CIImage(cgImage: image),
            to: pixelBuffer,
            bounds: CGRect(x: 0, y: 0, width: width, height: height),
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )

        var format: CMVideoFormatDescription?
        guard CMVideoFormatDescriptionCreateForImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescriptionOut: &format
        ) == noErr, let format else {
            return
        }

        var timing = CMSampleTimingInfo(
            duration: .invalid,
            presentationTimeStamp: CMClockGetTime(CMClockGetHostTimeClock()),
            decodeTimeStamp: .invalid
        )
        var sampleBuffer: CMSampleBuffer?
        guard CMSampleBufferCreateReadyWithImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescription: format,
            sampleTiming: &timing,
            sampleBufferOut: &sampleBuffer
        ) == noErr, let sampleBuffer else {
            return
        }

        if displayLayer.status == .failed {
            displayLayer.flush()
        }
        CMSetAttachments(
            sampleBuffer,
            attachments: [
                kCMSampleAttachmentKey_DisplayImmediately: true
            ] as CFDictionary,
            attachmentMode: kCMAttachmentMode_ShouldPropagate
        )
        displayLayer.enqueue(sampleBuffer)
    }
}

extension PointerLensPiPController: AVPictureInPictureControllerDelegate {
    nonisolated func pictureInPictureControllerDidStartPictureInPicture(
        _ pictureInPictureController: AVPictureInPictureController
    ) {
        Task { @MainActor in
            onActiveChanged?(true)
        }
    }

    nonisolated func pictureInPictureControllerDidStopPictureInPicture(
        _ pictureInPictureController: AVPictureInPictureController
    ) {
        Task { @MainActor in
            onActiveChanged?(false)
        }
    }

    nonisolated func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: Error
    ) {
        Task { @MainActor in
            onError?(error.localizedDescription)
        }
    }
}

extension PointerLensPiPController: @preconcurrency AVPictureInPictureSampleBufferPlaybackDelegate {
    func pictureInPictureControllerTimeRangeForPlayback(
        _ pictureInPictureController: AVPictureInPictureController
    ) -> CMTimeRange {
        CMTimeRange(start: .zero, duration: .positiveInfinity)
    }

    func pictureInPictureControllerIsPlaybackPaused(
        _ pictureInPictureController: AVPictureInPictureController
    ) -> Bool {
        false
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        setPlaying playing: Bool
    ) {}

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        didTransitionToRenderSize newRenderSize: CMVideoDimensions
    ) {}

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        skipByInterval skipInterval: CMTime,
        completion completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}

final class PointerLensPiPHostView: UIView {
    private let displayLayer: AVSampleBufferDisplayLayer

    init(displayLayer: AVSampleBufferDisplayLayer) {
        self.displayLayer = displayLayer
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        layer.addSublayer(displayLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        displayLayer.frame = bounds
    }
}

struct PointerLensPiPHost: UIViewRepresentable {
    let displayLayer: AVSampleBufferDisplayLayer

    func makeUIView(context: Context) -> PointerLensPiPHostView {
        PointerLensPiPHostView(displayLayer: displayLayer)
    }

    func updateUIView(_ uiView: PointerLensPiPHostView, context: Context) {}
}
