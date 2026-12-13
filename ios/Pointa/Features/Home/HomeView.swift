import SwiftUI

struct HomeView: View {
    @ObservedObject var model: HomeViewModel
    let navigate: (AppRoute) -> Void

    @State private var pendingMode: HomeViewModel.Mode?
    @State private var showServerSettings = false
    @State private var learnerNavigationScheduled = false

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

            learnerRoleCard(
                title: "我不会",
                subtitle: "点击后开始共享屏幕",
                symbol: "questionmark",
                foreground: .white,
                background: Color.pointaGreen,
                iconBackground: Color.white.opacity(0.15)
            )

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
                navigate(.help)
            } label: {
                Label("指点一下怎么用的", systemImage: "book.closed")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.pointaInk)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 40)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Text("不录像 · 不控制手机")
                .font(.system(size: 11))
                .foregroundStyle(Color.pointaMuted)
                .padding(.top, 8)

            Text(version)
                .font(.system(size: 11))
                .foregroundStyle(Color.pointaMuted)
                .padding(.top, 4)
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
        .onAppear {
            model.startReplayKitReceiver()
            learnerNavigationScheduled = false
        }
        .onChange(of: model.isScreenSharing) { _, sharing in
            guard sharing, !learnerNavigationScheduled else {
                return
            }
            learnerNavigationScheduled = true
            model.mode = .learner
            Task {
                try? await Task.sleep(for: .milliseconds(220))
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
            roleCardContent(
                title: title,
                subtitle: subtitle,
                symbol: symbol,
                foreground: foreground,
                background: background,
                iconBackground: iconBackground
            )
        }
        .buttonStyle(RoleCardButtonStyle())
        .accessibilityLabel("\(title)，\(subtitle)")
    }

    private func learnerRoleCard(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        background: Color,
        iconBackground: Color
    ) -> some View {
        roleCardContent(
            title: title,
            subtitle: subtitle,
            symbol: symbol,
            foreground: foreground,
            background: background,
            iconBackground: iconBackground
        )
        .overlay {
            if model.needsServerURL {
                Button {
                    choose(.learner)
                } label: {
                    Color.clear
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("我不会，设置服务器")
            } else {
                BroadcastPickerTriggerView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .opacity(model.isScreenSharing ? 0 : 1)
                    .allowsHitTesting(!model.isScreenSharing)
                    .accessibilityHidden(model.isScreenSharing)
                    .accessibilityLabel("我不会，开始共享屏幕")
            }
        }
    }

    private func roleCardContent(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        background: Color,
        iconBackground: Color
    ) -> some View {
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

    private func choose(_ mode: HomeViewModel.Mode) {
        if model.needsServerURL {
            pendingMode = mode
            showServerSettings = true
        } else {
            proceed(to: mode)
        }
    }

    private func proceed(to mode: HomeViewModel.Mode) {
        model.prepareForRole(mode)
        switch mode {
        case .learner:
            navigate(.learner)
        case .teacher:
            navigate(.teacher)
        }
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
