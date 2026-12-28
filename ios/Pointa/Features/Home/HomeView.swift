import SwiftUI

struct HomeView: View {
    @ObservedObject var model: HomeViewModel
    let navigate: (AppRoute) -> Void

    @State private var pendingMode: HomeViewModel.Mode?
    @State private var showServerSettings = false
    @State private var learnerNavigationScheduled = false
    @StateObject private var broadcastPicker =
        BroadcastPickerController(coverColor: UIColor(Color.pointaPrimary))

    var body: some View {
        // Home v2 (option A, owner decision 2026-12-27): wordmark, headline, two large role
        // buttons, one help link, one privacy line — nothing else competes with the two actions.
        VStack(spacing: 0) {
            wordmark

            Text("教爸妈用手机，\n别再喊「点上面那个」")
                .font(.system(size: 30, weight: .bold))
                .tracking(-0.5)
                .lineSpacing(3)
                .foregroundStyle(Color.pointaInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 30)

            Spacer(minLength: 24)

            learnerRoleCard()

            roleCard(
                title: "我来教",
                subtitle: "输入房间号，看见对方的屏幕"
            ) {
                choose(.teacher)
            }
            .padding(.top, 14)

            Spacer(minLength: 34)

            Button {
                navigate(.help)
            } label: {
                Text("指点一下怎么用的")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 48)
            }
            .buttonStyle(.plain)

            Text("只指不控 · 不录像")
                .font(.system(size: 13))
                .foregroundStyle(Color.pointaMuted)
                .padding(.top, 2)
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
            BrandMarkView(size: 24)
            Text("指点一下")
                .font(.system(size: 16, weight: .bold))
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
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            roleCardContent(
                title: title,
                subtitle: subtitle,
                titleColor: Color.pointaInk,
                subtitleColor: Color.pointaMuted,
                background: Color.pointaCreamDeep
            )
        }
        .buttonStyle(RoleCardButtonStyle())
        .accessibilityLabel("\(title)，\(subtitle)")
    }

    private func learnerRoleCard() -> some View {
        Button {
            if model.needsServerURL {
                choose(.learner)
            } else if !model.isScreenSharing {
                broadcastPicker.present()
            }
        } label: {
            roleCardContent(
                title: "我不会",
                subtitle: "让家人看看我的屏幕，但不能控制",
                titleColor: .white,
                subtitleColor: Color.white.opacity(0.72),
                background: Color.pointaPrimary
            )
        }
        .buttonStyle(RoleCardButtonStyle())
        .accessibilityLabel(model.needsServerURL ? "我不会，设置服务器" : "我不会，开始共享屏幕")
        .background {
            if !model.needsServerURL {
                BroadcastPickerHost(controller: broadcastPicker)
                    .frame(
                        width: BroadcastPickerHostView.pickerSize.width,
                        height: BroadcastPickerHostView.pickerSize.height
                    )
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private func roleCardContent(
        title: String,
        subtitle: String,
        titleColor: Color,
        subtitleColor: Color,
        background: Color
    ) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 27, weight: .bold))
                .foregroundStyle(titleColor)
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(subtitleColor)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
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
