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
        view.isEnabled = true
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ uiView: RTCMTLVideoView, context: Context) {
        uiView.videoContentMode = .scaleAspectFit
        uiView.isEnabled = true
        context.coordinator.onVideoSize = onVideoSize
        context.coordinator.attach(track, to: uiView)
    }

    static func dismantleUIView(_ uiView: RTCMTLVideoView, coordinator: Coordinator) {
        coordinator.detach(from: uiView)
        uiView.renderFrame(nil)
    }

    final class Coordinator: NSObject, RTCVideoViewDelegate {
        var onVideoSize: ((CGSize) -> Void)?
        private var track: RTCVideoTrack?

        init(onVideoSize: ((CGSize) -> Void)?) {
            self.onVideoSize = onVideoSize
        }

        func attach(_ nextTrack: RTCVideoTrack, to view: RTCMTLVideoView) {
            guard track !== nextTrack else {
                return
            }
            track?.remove(view)
            track = nextTrack
            nextTrack.add(view)
        }

        func detach(from view: RTCMTLVideoView) {
            track?.remove(view)
            track = nil
        }

        func videoView(_ videoView: RTCVideoRenderer, didChangeVideoSize size: CGSize) {
            onVideoSize?(size)
        }
    }
}
