import SwiftUI
import WebRTC

struct RemoteVideoView: UIViewRepresentable {
    let track: RTCVideoTrack
    var onVideoSize: ((CGSize) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator(onVideoSize: onVideoSize)
    }

    func makeUIView(context: Context) -> RTCMTLVideoView {
        let view = RTCMTLVideoView(frame: .zero)
        view.videoContentMode = .scaleAspectFit
        view.clipsToBounds = true
        view.delegate = context.coordinator
        track.add(view)
        return view
    }

    func updateUIView(_ uiView: RTCMTLVideoView, context: Context) {
        uiView.videoContentMode = .scaleAspectFit
        context.coordinator.onVideoSize = onVideoSize
    }

    static func dismantleUIView(_ uiView: RTCMTLVideoView, coordinator: ()) {
        uiView.renderFrame(nil)
    }

    final class Coordinator: NSObject, RTCVideoViewDelegate {
        var onVideoSize: ((CGSize) -> Void)?

        init(onVideoSize: ((CGSize) -> Void)?) {
            self.onVideoSize = onVideoSize
        }

        func videoView(_ videoView: RTCVideoRenderer, didChangeVideoSize size: CGSize) {
            onVideoSize?(size)
        }
    }
}
