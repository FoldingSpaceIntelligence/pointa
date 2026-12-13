import SwiftUI

enum CallVideoLayout {
    static let horizontalInset: CGFloat = 0
    static let topInset: CGFloat = 0
    static let bottomInset: CGFloat = 72
    static let cornerRadius: CGFloat = 10
}

struct SessionCallView: View {
    @ObservedObject var model: HomeViewModel
    let onReturnHome: () -> Void

    @State private var waitExpired = false
    @State private var returnedHome = false
    @State private var controlsVisible = true
    @State private var hintVisible = true
    @State private var hideControlsTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let track = model.remoteVideoTrack {
                RemoteVideoSurface(
                    track: track,
                    remotePoint: model.remoteAnnotationPoint,
                    remotePointOpacity: model.remotePointOpacity,
                    strokes: model.activeStrokes,
                    strokeOpacities: model.strokeOpacities,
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
                            .fill(model.phase == .paired ? Color.pointaGreen : Color.orange)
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

                if hintVisible {
                    Text("拖动 = 画　·　轻点 = 点")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.black.opacity(0.48))
                        .clipShape(Capsule())
                        .padding(.bottom, 112)
                        .transition(.opacity)
                }

                Group {
                    if controlsVisible {
                        HStack(spacing: 20) {
                            Button {
                                model.toggleMicrophone()
                                scheduleControlsHide()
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
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    } else {
                        HStack {
                            Spacer()
                            Button {
                                showControls()
                            } label: {
                                Text("控制")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Color.white)
                                    .frame(width: 52, height: 40)
                                    .background(Color.black.opacity(0.58))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("显示通话控制")
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, controlsVisible ? 20 : 24)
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
        .task {
            try? await Task.sleep(for: .seconds(TeacherCallHint.visibleSeconds))
            withAnimation(.easeOut(duration: 0.6)) {
                hintVisible = false
            }
        }
        .onAppear {
            if model.phase == .paired {
                scheduleControlsHide()
            }
        }
        .onDisappear {
            hideControlsTask?.cancel()
        }
        .onChange(of: model.phase) { _, phase in
            switch phase {
            case .idle:
                returnHome()
            case .paired:
                scheduleControlsHide()
            default:
                break
            }
        }
    }

    private func scheduleControlsHide() {
        hideControlsTask?.cancel()
        hideControlsTask = Task {
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled, model.phase == .paired else {
                return
            }
            withAnimation(.easeOut(duration: 0.2)) {
                controlsVisible = false
            }
        }
    }

    private func showControls() {
        withAnimation(.easeOut(duration: 0.18)) {
            controlsVisible = true
        }
        scheduleControlsHide()
    }

    private func returnHome() {
        guard !returnedHome else {
            return
        }
        returnedHome = true
        onReturnHome()
    }

    private var statusText: String {
        CallConnectionStatus.text(phase: model.phase, signalingNote: model.signalingNote)
    }
}
