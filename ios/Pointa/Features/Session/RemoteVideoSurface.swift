import SwiftUI
import WebRTC

struct RemoteVideoSurface: View {
    let track: RTCVideoTrack
    let remotePoint: PointAnnotation?
    var remotePointOpacity: Double = 1
    let strokes: [StrokeAnnotation]
    var strokeOpacities: [String: Double] = [:]
    let canAnnotate: Bool
    var cornerRadius: CGFloat = 12
    let onVideoSize: (CGSize) -> Void
    let onPoint: (Double, Double) -> Void
    let onStroke: ([CGPoint]) -> Void

    @State private var videoSize = CGSize(width: 9, height: 16)
    @State private var previewPoints: [CGPoint] = []

    var body: some View {
        GeometryReader { proxy in
            let container = CGRect(origin: .zero, size: proxy.size)
            let contentRect = PointerLensGeometry.videoContentRect(
                videoSize: videoSize,
                in: container
            )
            ZStack(alignment: .topLeading) {
                RemoteVideoView(track: track) { size in
                    if size.width > 0, size.height > 0 {
                        videoSize = size
                        onVideoSize(size)
                    }
                }
                .frame(
                    width: max(1, contentRect.width),
                    height: max(1, contentRect.height)
                )
                .position(x: contentRect.midX, y: contentRect.midY)

                if let remotePoint {
                    Circle()
                        .stroke(Color.pointaOrange, lineWidth: 3)
                        .background(Circle().stroke(Color.white.opacity(0.9), lineWidth: 1))
                        .frame(width: 42, height: 42)
                        .opacity(remotePointOpacity)
                        .position(
                            x: contentRect.minX + remotePoint.point.x * contentRect.width,
                            y: contentRect.minY + remotePoint.point.y * contentRect.height
                        )
                        .shadow(color: Color.pointaOrange.opacity(0.24), radius: 5)
                        .accessibilityHidden(true)
                }

                annotationCanvas(contentRect: contentRect)
                    .allowsHitTesting(false)

                if canAnnotate {
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    guard contentRect.contains(value.location) else {
                                        return
                                    }
                                    previewPoints.append(normalized(value.location, in: contentRect))
                                }
                                .onEnded { value in
                                    guard contentRect.contains(value.location) else {
                                        previewPoints.removeAll()
                                        return
                                    }
                                    let points = previewPoints
                                    previewPoints.removeAll()
                                    if points.count > 1, pathLength(points) > 0.015 {
                                        onStroke(points)
                                    } else {
                                        let point = normalized(value.location, in: contentRect)
                                        onPoint(point.x, point.y)
                                    }
                                }
                        )
                        .accessibilityLabel("共享画面")
                        .accessibilityHint("轻点需要指点给家人的位置")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private func annotationCanvas(contentRect: CGRect) -> some View {
        Canvas { context, _ in
            for stroke in strokes {
                draw(
                    stroke.points,
                    opacity: strokeOpacities[stroke.id] ?? 1,
                    in: contentRect,
                    context: &context
                )
            }
            if previewPoints.count > 1 {
                draw(previewPoints, opacity: 1, in: contentRect, context: &context)
            }
        }
    }

    private func draw(
        _ points: [AnnotationPoint],
        opacity: Double,
        in contentRect: CGRect,
        context: inout GraphicsContext
    ) {
        draw(
            points.map { CGPoint(x: $0.x, y: $0.y) },
            opacity: opacity,
            in: contentRect,
            context: &context
        )
    }

    private func draw(
        _ points: [CGPoint],
        opacity: Double,
        in contentRect: CGRect,
        context: inout GraphicsContext
    ) {
        guard let first = points.first else {
            return
        }
        var path = Path()
        path.move(to: viewPoint(first, in: contentRect))
        for point in points.dropFirst() {
            path.addLine(to: viewPoint(point, in: contentRect))
        }
        context.stroke(
            path,
            with: .color(Color.pointaOrange.opacity(opacity)),
            style: StrokeStyle(
                lineWidth: 7,
                lineCap: .round,
                lineJoin: .round
            )
        )
    }

    private func normalized(_ point: CGPoint, in contentRect: CGRect) -> CGPoint {
        CGPoint(
            x: min(max((point.x - contentRect.minX) / contentRect.width, 0), 1),
            y: min(max((point.y - contentRect.minY) / contentRect.height, 0), 1)
        )
    }

    private func viewPoint(_ point: CGPoint, in contentRect: CGRect) -> CGPoint {
        CGPoint(
            x: contentRect.minX + point.x * contentRect.width,
            y: contentRect.minY + point.y * contentRect.height
        )
    }

    private func pathLength(_ points: [CGPoint]) -> CGFloat {
        guard points.count > 1 else {
            return 0
        }
        return zip(points, points.dropFirst()).reduce(0) { partial, pair in
            partial + hypot(
                pair.1.x - pair.0.x,
                pair.1.y - pair.0.y
            )
        }
    }
}
