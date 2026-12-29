import AVKit
import CoreImage
import SwiftUI
import UIKit

@MainActor
protocol PointerLensControlling: AnyObject {
    var onActiveChanged: ((Bool) -> Void)? { get set }
    var onError: ((String) -> Void)? { get set }

    func attach(sourceView: UIView)
    func start() -> Bool
    func stop()
    func update(
        image: CGImage,
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    )
    func updateAnnotations(
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    )
}

@MainActor
final class PointerLensPiPController: NSObject, PointerLensControlling {
    var onActiveChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    private weak var sourceView: UIView?
    private var controller: AVPictureInPictureController?
    private let videoCallViewController = AVPictureInPictureVideoCallViewController()
    private let imageView = UIImageView()
    private var image: CGImage?
    private var target: CGPoint?
    private var targetOpacity: CGFloat = 1
    private var strokes: [StrokeAnnotation] = []
    private var strokeOpacities: [String: CGFloat] = [:]
    private var lastRenderTime: CFTimeInterval = 0
    private(set) var renderedImage: CGImage?

    override init() {
        super.init()
        configureContentView()
    }

    var isActive: Bool {
        controller?.isPictureInPictureActive == true
    }

    func attach(sourceView: UIView) {
        guard self.sourceView !== sourceView else {
            return
        }
        self.sourceView = sourceView
        rebuildController()
    }

    func start() -> Bool {
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            onError?("这台设备不支持系统指点镜")
            return false
        }
        guard sourceView?.window != nil else {
            onError?("指点镜还没有准备好")
            return false
        }
        guard image != nil else {
            onError?("还没有收到可显示的屏幕画面")
            return false
        }

        render(force: true)
        guard let controller else {
            rebuildController()
            guard self.controller != nil else {
                onError?("指点镜初始化失败")
                return false
            }
            return start()
        }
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
        targetOpacity = 1
        strokes.removeAll()
        strokeOpacities.removeAll()
        renderedImage = nil
        imageView.image = nil
        onActiveChanged?(false)
    }

    func update(
        image: CGImage,
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    ) {
        self.image = image
        self.target = target
        self.targetOpacity = CGFloat(targetOpacity)
        self.strokes = strokes
        self.strokeOpacities = strokeOpacities.mapValues { CGFloat($0) }
        render(force: false)
    }

    func updateAnnotations(
        target: CGPoint?,
        targetOpacity: Double,
        strokes: [StrokeAnnotation],
        strokeOpacities: [String: Double]
    ) {
        self.target = target
        self.targetOpacity = CGFloat(targetOpacity)
        self.strokes = strokes
        self.strokeOpacities = strokeOpacities.mapValues { CGFloat($0) }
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
        let renderer = UIGraphicsImageRenderer(size: size)
        let output = renderer.image { context in
            UIImage(cgImage: image).draw(in: CGRect(origin: .zero, size: size))
            drawAnnotations(in: context.cgContext, size: size)
        }
        guard let outputImage = output.cgImage else {
            return
        }
        renderedImage = outputImage
        imageView.image = UIImage(cgImage: outputImage)
        let aspect = size.width / max(1, size.height)
        videoCallViewController.preferredContentSize = aspect >= 1
            ? CGSize(width: 640, height: 360)
            : CGSize(width: 360, height: 640)
    }

    private func drawAnnotations(
        in context: CGContext,
        size: CGSize
    ) {
        let scale = max(size.width, size.height) / 390
        context.setLineCap(.round)
        context.setLineJoin(.round)

        for stroke in strokes {
            guard let first = stroke.points.first else {
                continue
            }
            let path = CGMutablePath()
            path.move(to: point(first, in: size))
            for value in stroke.points.dropFirst() {
                path.addLine(to: point(value, in: size))
            }

            let opacity = strokeOpacities[stroke.id] ?? 1
            context.addPath(path)
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.9 * opacity).cgColor)
            context.setLineWidth(max(4, (stroke.width + 4) * scale * 0.35))
            context.strokePath()

            context.addPath(path)
            context.setStrokeColor(
                UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: opacity).cgColor
            )
            context.setLineWidth(max(3, stroke.width * scale * 0.32))
            context.strokePath()
        }

        if let target {
            let opacity = targetOpacity
            let center = CGPoint(
                x: target.x * size.width,
                y: target.y * size.height
            )
            let radius = 20 * scale
            let rect = CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            )
            context.setStrokeColor(UIColor.white.withAlphaComponent(0.92 * opacity).cgColor)
            context.setLineWidth(5 * scale)
            context.strokeEllipse(in: rect)
            context.setStrokeColor(
                UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: opacity).cgColor
            )
            context.setLineWidth(3 * scale)
            context.strokeEllipse(in: rect)
            context.setFillColor(
                UIColor(red: 1, green: 77 / 255, blue: 46 / 255, alpha: opacity).cgColor
            )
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
        in size: CGSize
    ) -> CGPoint {
        CGPoint(x: value.x * size.width, y: value.y * size.height)
    }

    private func configureContentView() {
        videoCallViewController.loadViewIfNeeded()
        let view = videoCallViewController.view!
        view.backgroundColor = .black
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func rebuildController() {
        controller?.delegate = nil
        controller = nil
        guard let sourceView, sourceView.window != nil else {
            return
        }
        let contentSource = AVPictureInPictureController.ContentSource(
            activeVideoCallSourceView: sourceView,
            contentViewController: videoCallViewController
        )
        let controller = AVPictureInPictureController(contentSource: contentSource)
        controller.delegate = self
        controller.canStartPictureInPictureAutomaticallyFromInline = true
        self.controller = controller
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

final class PointerLensPiPHostView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

struct PointerLensPiPHost: UIViewRepresentable {
    let onAttach: (UIView) -> Void

    func makeUIView(context: Context) -> PointerLensPiPHostView {
        let view = PointerLensPiPHostView()
        onAttach(view)
        return view
    }

    func updateUIView(_ uiView: PointerLensPiPHostView, context: Context) {
        onAttach(uiView)
    }
}
