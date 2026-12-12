import CoreGraphics

enum PointerLensGeometry {
    static func focusedRegion(
        target: CGPoint,
        zoom: CGFloat,
        sourceAspect: CGFloat,
        viewportAspect: CGFloat
    ) -> CGRect {
        let safeZoom = max(1, zoom)
        let safeSourceAspect = max(0.01, sourceAspect)
        let safeViewportAspect = max(0.01, viewportAspect)

        var width = min(1, 1 / safeZoom)
        var height = width * safeSourceAspect / safeViewportAspect
        if height > 1 {
            height = 1
            width = min(1, height * safeViewportAspect / safeSourceAspect)
        }

        let x = min(max(target.x - width / 2, 0), 1 - width)
        let y = min(max(target.y - height / 2, 0), 1 - height)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    static func lensPoint(for point: CGPoint, region: CGRect) -> CGPoint {
        guard region.width > 0, region.height > 0 else {
            return .zero
        }
        return CGPoint(
            x: min(max((point.x - region.minX) / region.width, 0), 1),
            y: min(max((point.y - region.minY) / region.height, 0), 1)
        )
    }

    static func clampedLensFrame(_ frame: CGRect, in container: CGRect) -> CGRect {
        let width = min(max(frame.width, 1), container.width)
        let height = min(max(frame.height, 1), container.height)
        let maxX = container.maxX - width
        let maxY = container.maxY - height
        return CGRect(
            x: min(max(frame.minX, container.minX), maxX),
            y: min(max(frame.minY, container.minY), maxY),
            width: width,
            height: height
        )
    }

    static func videoContentRect(videoSize: CGSize, in container: CGRect) -> CGRect {
        guard videoSize.width > 0,
              videoSize.height > 0,
              container.width > 0,
              container.height > 0 else {
            return .zero
        }
        let videoAspect = videoSize.width / videoSize.height
        let containerAspect = container.width / container.height
        if videoAspect > containerAspect {
            let height = container.width / videoAspect
            return CGRect(
                x: container.minX,
                y: container.midY - height / 2,
                width: container.width,
                height: height
            )
        }
        let width = container.height * videoAspect
        return CGRect(
            x: container.midX - width / 2,
            y: container.minY,
            width: width,
            height: container.height
        )
    }
}
