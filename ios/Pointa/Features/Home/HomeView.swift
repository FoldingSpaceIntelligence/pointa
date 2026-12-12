import SwiftUI

struct HomeView: View {
    @ObservedObject var model: HomeViewModel
    let navigate: (AppRoute) -> Void

    @State private var pendingMode: HomeViewModel.Mode?
    @State private var showServerSettings = false
    @State private var showLearnerBroadcastPrompt = false

    private var displayName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? "指点一下"
    }

    private var version: String {
        let value = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return "\(displayName) v\(value ?? "0.1.0")"
    }

    var body: some View {
        VStack(spacing: 0) {
            wordmark
            Text("看见她的屏幕，直接指给她看")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Color.pointaMuted)
                .padding(.top, 14)

            Spacer(minLength: 28)

            roleCard(
                title: "我不会",
                subtitle: "家人会看到屏幕，但不能控制",
                symbol: "questionmark",
                foreground: .white,
                background: Color.pointaGreen,
                iconBackground: Color.white.opacity(0.15)
            ) {
                choose(.learner)
            }

            roleCard(
                title: "我来教",
                subtitle: "输入对方的数字",
                symbol: "pencil",
                foreground: Color.pointaInk,
                background: Color.white,
                iconBackground: Color.pointaCreamDeep
            ) {
                choose(.teacher)
            }
            .padding(.top, 14)

            Spacer(minLength: 34)

            Button {
                navigate(.pointerLens)
            } label: {
                Text("不录像 · 不控制手机")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.pointaMuted)
            }
            .buttonStyle(.plain)

            Text(version)
                .font(.system(size: 11))
                .foregroundStyle(Color.pointaMuted)
                .padding(.top, 6)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.pointaCanvas.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $showServerSettings) {
            ServerSettingsView(
                currentValue: model.serverURL,
                onSave: { value in
                    model.saveServerURL(value)
                    showServerSettings = false
                    let mode = pendingMode
                    pendingMode = nil
                    if let mode {
                        proceed(to: mode)
                    }
                },
                onCancel: {
                    pendingMode = nil
                    showServerSettings = false
                }
            )
            .presentationDetents([.height(380)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showLearnerBroadcastPrompt) {
            learnerBroadcastPrompt
                .presentationDetents([.height(330)])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
        }
        .onAppear {
            model.startReplayKitReceiver()
        }
        .onChange(of: model.isScreenSharing) { _, sharing in
            guard sharing, showLearnerBroadcastPrompt else {
                return
            }
            showLearnerBroadcastPrompt = false
            Task {
                try? await Task.sleep(for: .milliseconds(350))
                navigate(.learner)
            }
        }
    }

    private var wordmark: some View {
        HStack(spacing: 8) {
            BrandMarkView(size: 22)
            Text("指点一下")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.pointaInk)
                .tracking(0.8)
        }
        .padding(.top, 12)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 1.2) {
            pendingMode = nil
            showServerSettings = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("指点一下")
        .accessibilityHint("长按设置服务器地址")
    }

    private func roleCard(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        background: Color,
        iconBackground: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(foreground)
                    .frame(width: 46, height: 46)
                    .background(iconBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 28, weight: .bold))
                    Text(subtitle)
                        .font(.system(size: 12))
                        .opacity(0.72)
                }
                .foregroundStyle(foreground)

                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay {
                if background == Color.white {
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.pointaLine, lineWidth: 1)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(RoleCardButtonStyle())
        .accessibilityLabel("\(title)，\(subtitle)")
    }

    private func choose(_ mode: HomeViewModel.Mode) {
        model.mode = mode
        if model.needsServerURL {
            pendingMode = mode
            showServerSettings = true
        } else {
            proceed(to: mode)
        }
    }

    private func proceed(to mode: HomeViewModel.Mode) {
        model.mode = mode
        switch mode {
        case .learner:
            if model.isScreenSharing {
                navigate(.learner)
            } else {
                showLearnerBroadcastPrompt = true
            }
        case .teacher:
            navigate(.teacher)
        }
    }

    private var learnerBroadcastPrompt: some View {
        VStack(spacing: 18) {
            VStack(spacing: 7) {
                Text("先开始共享屏幕")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Text("点击下方录制按钮，在系统弹窗里选择“指点一下”，完成后会自动进入房间号页面")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.pointaMuted)
                    .multilineTextAlignment(.center)
            }

            BroadcastStartButton()

            Button("取消") {
                showLearnerBroadcastPrompt = false
                model.mode = .learner
            }
            .font(.system(size: 14))
            .foregroundStyle(Color.pointaMuted)
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 14)
        .background(Color.pointaCanvas.ignoresSafeArea())
    }
}

struct BrandMarkView: View {
    let size: CGFloat

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Circle()
                .stroke(Color.pointaInk, lineWidth: size * 0.06)
                .frame(width: size * 0.72, height: size * 0.72)
                .offset(x: -size * 0.1, y: size * 0.22)
            Circle()
                .fill(Color.pointaCoral)
                .frame(width: size * 0.28, height: size * 0.28)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct RoleCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}
