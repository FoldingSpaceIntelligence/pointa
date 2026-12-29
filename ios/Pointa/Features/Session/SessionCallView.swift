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
    @State private var hideControlsTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color.pointaDark.ignoresSafeArea()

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
                            Text(L10n("call_no_video"))
                        } else {
                            ProgressView()
                                .tint(Color.white)
                            Text(L10n("call_receiving_video"))
                        }
                    }
                    .font(PointaFont.scaled(14, relativeTo: .body))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(Color.black.opacity(0.72))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(Color.white)
                    Text(model.phase.title)
                        .font(PointaFont.scaled(14, relativeTo: .body))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
            }

            VStack {
                HStack {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(statusDotColor)
                            .frame(width: 7, height: 7)
                        Text(statusText)
                            .font(PointaFont.scaled(12.5, weight: .medium, relativeTo: .caption1))
                            .foregroundStyle(Color.white)
                            .lineLimit(2)
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.58))
                    .clipShape(Capsule())
                    Spacer()
                }
                .padding(.top, 18)
                .padding(.horizontal, 18)

                Spacer()

                VStack(spacing: 6) {
                    Text(L10n("call_hint_gesture"))
                        .font(PointaFont.scaled(12.5, weight: .medium, relativeTo: .caption1))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.48))
                        .clipShape(Capsule())
                    Text(L10n("call_hint_ttl"))
                        .font(PointaFont.scaled(12.5, weight: .medium, relativeTo: .caption1))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.48))
                        .clipShape(Capsule())
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 112)

                Group {
                    if controlsVisible {
                        HStack(spacing: 28) {
                            Button {
                                model.toggleMicrophone()
                                scheduleControlsHide()
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: model.isMicrophoneMuted ? "mic.slash.fill" : "mic.fill")
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundStyle(Color.white)
                                        .frame(width: 56, height: 56)
                                        .background(Color.white.opacity(0.16))
                                        .clipShape(Circle())
                                    Text(L10n("call_action_mute"))
                                        .font(PointaFont.scaled(12, weight: .medium, relativeTo: .caption1))
                                        .foregroundStyle(Color.white.opacity(0.9))
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(
                                L10n(model.isMicrophoneMuted ? "call_mic_a11y_on" : "call_mic_a11y_off")
                            )

                            Button {
                                model.endSession()
                                returnHome()
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "phone.down.fill")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                        .frame(width: 56, height: 56)
                                        .background(Color.pointaCoral)
                                        .clipShape(Circle())
                                    Text(L10n("call_action_end"))
                                        .font(PointaFont.scaled(12, weight: .medium, relativeTo: .caption1))
                                        .foregroundStyle(Color.white.opacity(0.9))
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(L10n("call_hangup_a11y"))
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    } else {
                        HStack {
                            Spacer()
                            Button {
                                showControls()
                            } label: {
                                Label(L10n("call_controls"), systemImage: PointaSymbol.controls)
                                    .font(PointaFont.scaled(14, weight: .semibold, relativeTo: .body))
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 16)
                                    .frame(minHeight: 48)
                                    .background(Color.black.opacity(0.58))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(L10n("call_a11y_show_controls"))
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

    private var statusDotColor: Color {
        switch model.phase {
        case .paired:
            return Color.pointaGreen
        case .failed:
            return Color.pointaError
        default:
            // Inline amber for the connecting state on the dark call surface.
            return Color(red: 224 / 255, green: 160 / 255, blue: 0)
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
        switch model.phase {
        case .paired:
            return L10n("call_status_connected")
        case .failed(let message):
            return message
        default:
            return L10n("call_status_connecting")
        }
    }
}
