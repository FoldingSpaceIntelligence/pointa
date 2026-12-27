import SwiftUI

enum CallVideoLayout {
    static let horizontalInset: CGFloat = 0
    static let topInset: CGFloat = 0
    static let bottomInset: CGFloat = 72
    static let cornerRadius: CGFloat = 22
}

struct SessionCallView: View {
    @ObservedObject var model: HomeViewModel
    let onReturnHome: () -> Void

    @State private var waitExpired = false
    @State private var returnedHome = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let track = model.remoteVideoTrack {
                RemoteVideoSurface(
                    track: track,
                    remotePoint: model.remoteAnnotationPoint,
                    strokes: model.activeStrokes,
                    canAnnotate: model.mode == .teacher,
                    cornerRadius: CallVideoLayout.cornerRadius,
                    onVideoSize: model.updateRemoteVideoSize,
                    onPoint: model.sendPoint,
                    onStroke: { model.sendStroke(points: $0) }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, CallVideoLayout.horizontalInset)
                .padding(.top, CallVideoLayout.topInset)
                .padding(.bottom, CallVideoLayout.bottomInset)

                if model.remoteVideoSize == nil {
                    VStack(spacing: 10) {
                        if waitExpired {
                            Image(systemName: "wifi.exclamationmark")
                                .font(.system(size: 24, weight: .medium))
                            Text("还没有收到对方画面")
                        } else {
                            ProgressView()
                                .tint(Color.white)
                            Text("正在接收画面…")
                        }
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(Color.black.opacity(0.72))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(Color.white)
                    Text(model.phase.title)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            }

            VStack {
                HStack {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(statusDotColor)
                            .frame(width: 6, height: 6)
                        Text(statusText)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.white)
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.black.opacity(0.58))
                    .clipShape(Capsule())
                    Spacer()
                }
                .padding(.top, 18)
                .padding(.horizontal, 18)

                Spacer()

                Text("拖动画圈 · 轻点点按")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.white.opacity(0.75))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.black.opacity(0.48))
                    .clipShape(Capsule())
                    .padding(.bottom, 112)

                // Mic / hang-up stay on screen for the whole call (mirrors Android #64):
                // no auto-collapse into a "控制" pill.
                HStack(spacing: 20) {
                    Button {
                        model.toggleMicrophone()
                    } label: {
                        Image(systemName: model.isMicrophoneMuted ? "mic.slash.fill" : "mic.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Color.white)
                            .frame(width: 48, height: 48)
                            .background(Color.white.opacity(0.16))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(model.isMicrophoneMuted ? "打开麦克风" : "关闭麦克风")

                    Button {
                        model.endSession()
                        returnHome()
                    } label: {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .frame(width: 48, height: 48)
                            .background(Color.pointaCoral)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("挂断")
                }
                .padding(.bottom, 20)
            }
        }
        .navigationBarBackButtonHidden(true)
        .statusBarHidden()
        .task(id: model.remoteVideoTrack != nil) {
            waitExpired = false
            guard model.remoteVideoTrack != nil else {
                return
            }
            try? await Task.sleep(for: .seconds(8))
            if model.remoteVideoSize == nil {
                waitExpired = true
            }
        }
        .onChange(of: model.phase) { _, phase in
            if phase == .idle {
                returnHome()
            }
        }
    }

    private func returnHome() {
        guard !returnedHome else {
            return
        }
        returnedHome = true
        onReturnHome()
    }

    private var statusText: String {
        switch model.phase {
        case .paired:
            return "已连接"
        case .failed(let message):
            return message
        default:
            return "连接中…"
        }
    }

    /// Mirrors Android #64: live when paired, amber while connecting, coral once ended / failed.
    private var statusDotColor: Color {
        switch model.phase {
        case .paired:
            return Color.pointaLive
        case .failed:
            return Color.pointaCoral
        default:
            return Color(red: 1, green: 159 / 255, blue: 10 / 255)
        }
    }
}
