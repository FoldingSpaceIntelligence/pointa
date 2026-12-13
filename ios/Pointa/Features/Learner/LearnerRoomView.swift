import SwiftUI
import UIKit

struct LearnerRoomView: View {
    @ObservedObject var model: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var copied = false
    @State private var hadSession = false
    @State private var showHomeHint = false
    @State private var hideHomeHintTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color.pointaCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                if let endedMessage {
                    endedCard(endedMessage)
                        .padding(.top, 24)
                } else if model.phase == .paired {
                    connectedCard
                        .padding(.top, 24)
                } else {
                    roomCard
                        .padding(.top, 24)
                }

                Spacer(minLength: 22)

                statusRow

                if endedMessage == nil {
                    shareSection
                        .padding(.top, 16)
                }

                controls
                    .padding(.top, 18)
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 24)

            PointerLensPiPHost(onAttach: model.attachPointerLensSourceView)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            if showHomeHint {
                VStack {
                    Spacer()
                    Text("指点镜已启动，请从屏幕底部上滑回到桌面")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(Color.pointaInk.opacity(0.88))
                        .clipShape(Capsule())
                        .padding(.bottom, 22)
                }
                .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if model.phase == .idle {
                model.start()
            }
        }
        .onChange(of: model.phase) { _, phase in
            if phase == .paired {
                hadSession = true
            } else if phase == .idle, hadSession {
                dismiss()
            }
        }
        .onDisappear {
            hideHomeHintTask?.cancel()
        }
    }

    private var endedMessage: String? {
        if case .ended(let message) = model.phase {
            return message
        }
        return nil
    }

    private var headerTitle: String {
        if endedMessage != nil {
            return "本次帮助已结束"
        }
        return model.phase == .paired ? "家人已连接" : "把房间号告诉家人"
    }

    private var headerSubtitle: String {
        if endedMessage != nil {
            return "旧房间号已经失效"
        }
        return model.phase == .paired
            ? "现在可以开始共享屏幕"
            : "家人输入房间号，就能看到你的屏幕"
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text(headerTitle)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.pointaInk)
            Text(headerSubtitle)
            .font(.system(size: 14))
            .foregroundStyle(Color.pointaMuted)
            .multilineTextAlignment(.center)
        }
    }

    private var roomCard: some View {
        VStack(spacing: 20) {
            Text(model.roomCode?.grouped ?? "正在生成…")
                .font(.system(size: 48, weight: .light, design: .rounded))
                .foregroundStyle(Color.pointaInk)
                .tracking(3)
                .contentTransition(.numericText())
                .accessibilityLabel(model.roomCode.map { "房间号 \($0.value)" } ?? "正在生成房间号")

            if let roomCode = model.roomCode {
                HStack(spacing: 10) {
                    Button {
                        UIPasteboard.general.string = roomCode.value
                        copied = true
                        Task {
                            try? await Task.sleep(for: .seconds(1.5))
                            copied = false
                        }
                    } label: {
                        Text(copied ? "已复制" : "复制房间号")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(copied ? Color.pointaGreen : Color.pointaInk)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 46)
                            .background(Color.pointaCanvas)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    ShareLink(item: RoomInvite.message(roomCode: roomCode.value)) {
                        Label("分享", systemImage: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 16)
                        .frame(minHeight: 46)
                        .background(Color.pointaGreen)
                        .clipShape(Capsule())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func endedCard(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.pointaInk)
            Text("可以再次请求帮助，或返回首页")
                .font(.system(size: 12))
                .foregroundStyle(Color.pointaMuted)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var connectedCard: some View {
        HStack(spacing: 14) {
            Image(systemName: model.isScreenSharing ? "record.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(Color.pointaGreen)

            VStack(alignment: .leading, spacing: 3) {
                Text(model.isScreenSharing ? "正在共享屏幕" : "连接已经建立")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Text(
                    model.isScreenSharing
                        ? "家人现在能看到并指点你的屏幕"
                        : "点击下方按钮开启系统屏幕广播"
                )
                .font(.system(size: 12))
                .foregroundStyle(Color.pointaMuted)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var statusRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(waitDotColor)
                .frame(width: 6, height: 6)
            Text(waitingText)
                .font(.system(size: 14))
                .foregroundStyle(Color.pointaMuted)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var shareSection: some View {
        if !model.isScreenSharing {
            BroadcastStartButton()
        } else {
            VStack(spacing: 10) {
                if model.phase == .paired {
                    if model.isPointerLensActive {
                        Text("指点镜已经显示")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.pointaGreen)
                        Text("现在从屏幕底部上滑回到桌面，家人的圈画会显示在系统指点镜里")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.pointaMuted)
                            .multilineTextAlignment(.center)
                    } else {
                        Button {
                            if model.startPointerLens() {
                                showHomeHint = true
                                hideHomeHintTask?.cancel()
                                hideHomeHintTask = Task {
                                    try? await Task.sleep(for: .seconds(5))
                                    guard !Task.isCancelled else {
                                        return
                                    }
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        showHomeHint = false
                                    }
                                }
                            }
                        } label: {
                            Label(
                                "启动指点镜",
                                systemImage: "pip.enter"
                            )
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Color.pointaGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    Text("共享已经开启")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.pointaGreen)
                    Text("等待家人输入房间号并连接")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.pointaMuted)
                }

                if let error = model.pointerLensError {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.pointaCoral)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    @ViewBuilder
    private var controls: some View {
        if endedMessage != nil {
            VStack(spacing: 12) {
                Button {
                    model.requestHelpAgain()
                } label: {
                    Text("再次请求帮助")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.pointaGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    model.endSession()
                    dismiss()
                } label: {
                    Text("返回首页")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.pointaMuted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        } else if model.phase == .paired {
            HStack(spacing: 20) {
                Button {
                    model.toggleMicrophone()
                } label: {
                    Image(systemName: model.isMicrophoneMuted ? "mic.slash.fill" : "mic.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color.pointaInk)
                        .frame(width: 56, height: 56)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(Color.pointaLine, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(model.isMicrophoneMuted ? "打开麦克风" : "关闭麦克风")

                Button {
                    model.endSession()
                    dismiss()
                } label: {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .frame(width: 58, height: 58)
                        .background(Color.pointaCoral)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("挂断")
            }
        } else {
            Button {
                model.endSession()
                dismiss()
            } label: {
                Text("取消并停止共享")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.pointaMuted)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        }
    }

    private var waitingText: String {
        if let note = model.signalingNote {
            return note
        }
        switch model.phase {
        case .ended(let message), .failed(let message):
            return message
        case .paired:
            return model.isScreenSharing ? "屏幕共享中" : "已连接，等待开始共享"
        case .waiting:
            return LearnerMicrophone.waitingText(
                microphoneAvailable: model.isMicrophoneAvailable
            )
        default:
            return "正在生成房间号…"
        }
    }

    private var waitDotColor: Color {
        if case .failed = model.phase {
            return Color.pointaCoral
        }
        if case .ended = model.phase {
            return Color.pointaCoral
        }
        if model.phase == .paired || model.isScreenSharing {
            return Color.pointaGreen
        }
        return Color.pointaMuted
    }

}
