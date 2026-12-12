import SwiftUI
import WebRTC

struct RemoteVideoSurface: View {
    let track: RTCVideoTrack
    let remotePoint: PointAnnotation?
    let canAnnotate: Bool
    let onPoint: (Double, Double) -> Void

    @State private var videoSize = CGSize(width: 9, height: 16)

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
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)

                if let remotePoint {
                    Circle()
                        .stroke(Color.pointaOrange, lineWidth: 3)
                        .background(Circle().stroke(Color.white.opacity(0.9), lineWidth: 1))
                        .frame(width: 42, height: 42)
                        .position(
                            x: contentRect.minX + remotePoint.point.x * contentRect.width,
                            y: contentRect.minY + remotePoint.point.y * contentRect.height
                        )
                        .shadow(color: Color.pointaOrange.opacity(0.24), radius: 5)
                        .accessibilityHidden(true)
                }

                if canAnnotate {
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in
                                    guard contentRect.contains(value.location) else {
                                        return
                                    }
                                    onPoint(
                                        (value.location.x - contentRect.minX) / contentRect.width,
                                        (value.location.y - contentRect.minY) / contentRect.height
                                    )
                                }
                        )
                        .accessibilityLabel("共享画面")
                        .accessibilityHint("轻点需要指点给家人的位置")
                }
            }
        }
        .aspectRatio(9 / 16, contentMode: .fit)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
