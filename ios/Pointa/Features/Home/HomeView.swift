import SwiftUI

struct HomeView: View {
    @ObservedObject var model: HomeViewModel
    let navigate: (AppRoute) -> Void

    @State private var pendingMode: HomeViewModel.Mode?
    @State private var showServerSettings = false
    @State private var learnerNavigationScheduled = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var displayName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? L10n("home_brand")
    }

    private var version: String {
        let value = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return "\(displayName) v\(value ?? "0.1.0")"
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    wordmark
                    headline
                        .padding(.top, 18)
                    subtitle
                        .padding(.top, 10)
                    if !dynamicTypeSize.isAccessibilitySize {
                        demoStrip
                            .padding(.top, 22)
                    }

                    Spacer(minLength: 24)

                    learnerRoleCard(
                        title: L10n("role_learner_title"),
                        subtitle: L10n("role_learner_sub"),
                        symbol: PointaSymbol.learnerHand,
                        foreground: .white,
                        iconForeground: .white,
                        background: Color.pointaGreen,
                        iconBackground: Color.white.opacity(0.15)
                    )

                    roleCard(
                        title: L10n("role_teacher_title"),
                        subtitle: L10n("role_teacher_sub"),
                        symbol: PointaSymbol.teacherPen,
                        foreground: Color.pointaInk,
                        iconForeground: Color.pointaGreen,
                        background: Color.white,
                        iconBackground: Color.pointaGreenSoft
                    ) {
                        choose(.teacher)
                    }
                    .padding(.top, 14)

                    Spacer(minLength: 34)

                    helpButton
                    privacyRow
                        .padding(.top, 12)
                    Text(version)
                        .font(PointaFont.scaled(11, relativeTo: .caption2))
                        .foregroundStyle(Color.pointaMuted)
                        .padding(.top, 6)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.pointaCanvas.ignoresSafeArea())
            .navigationBarHidden(true)
        }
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
            .presentationDetents([.height(420)])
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
            BrandMarkView(size: 26)
            Text(L10n("home_brand"))
                .font(PointaFont.scaled(16, weight: .bold, relativeTo: .headline))
                .foregroundStyle(Color.pointaInk)
                .tracking(0.9)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 1.2) {
            pendingMode = nil
            showServerSettings = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n("home_brand"))
        .accessibilityHint(L10n("home_a11y_longpress"))
    }

    private var headline: some View {
        (
            Text(L10n("home_headline_line1")).foregroundColor(Color.pointaInk)
                + Text("\n")
                + Text(L10n("home_headline_line2")).foregroundColor(Color.pointaInk)
                + Text(L10n("home_headline_accent")).foregroundColor(Color.pointaGreen)
        )
        .font(PointaFont.scaled(34, weight: .bold, relativeTo: .largeTitle))
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n("home_headline_a11y"))
    }

    private var subtitle: some View {
        Text(L10n("home_sub"))
            .font(PointaFont.scaled(15.5, relativeTo: .body))
            .foregroundStyle(Color.pointaInkSoft)
            .lineSpacing(4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var demoStrip: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Capsule()
                    .fill(Color.pointaCreamDeep)
                    .frame(width: 64, height: 8)
                Capsule()
                    .fill(Color.pointaCreamDeep)
                    .frame(width: 92, height: 8)
                Capsule()
                    .fill(Color.pointaCreamDeep)
                    .frame(width: 44, height: 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ZStack {
                Circle()
                    .stroke(Color.pointaOrange, lineWidth: 2)
                    .frame(width: 40, height: 40)
                Circle()
                    .fill(Color.pointaOrange)
                    .frame(width: 8, height: 8)
            }

            Text(L10n("home_demo_text"))
                .font(PointaFont.scaled(12.5, relativeTo: .footnote))
                .foregroundStyle(Color.pointaInk)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, minHeight: 78)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.pointaLine, lineWidth: 1)
        }
        .accessibilityHidden(true)
    }

    private var helpButton: some View {
        Button {
            navigate(.help)
        } label: {
            Label(L10n("home_help"), systemImage: PointaSymbol.book)
                .font(PointaFont.scaled(14, weight: .semibold, relativeTo: .body))
                .foregroundStyle(Color.pointaInk)
                .padding(.horizontal, 18)
                .frame(minHeight: PointaTouch.minTarget)
                .background(Color.white)
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .stroke(Color.pointaLine, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    private var privacyRow: some View {
        HStack(spacing: 5) {
            Image(systemName: PointaSymbol.shield)
                .font(.system(size: 13, weight: .medium))
            Text(L10n("home_privacy"))
                .font(PointaFont.scaled(13, relativeTo: .footnote))
        }
        .foregroundStyle(Color.pointaMuted)
        .accessibilityElement(children: .combine)
    }

    private func roleCard(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        iconForeground: Color,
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
                iconForeground: iconForeground,
                background: background,
                iconBackground: iconBackground,
                titleSize: 21,
                subtitleSize: 13.5,
                subtitleColor: Color.pointaMuted,
                minHeight: 84,
                showsChevron: true
            )
        }
        .buttonStyle(RoleCardButtonStyle())
        .accessibilityLabel(L10n("home_role_a11y", title, subtitle))
    }

    private func learnerRoleCard(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        iconForeground: Color,
        background: Color,
        iconBackground: Color
    ) -> some View {
        roleCardContent(
            title: title,
            subtitle: subtitle,
            symbol: symbol,
            foreground: foreground,
            iconForeground: iconForeground,
            background: background,
            iconBackground: iconBackground,
            titleSize: 25,
            subtitleSize: 14,
            subtitleColor: Color.pointaOnGreen,
            minHeight: 108,
            showsChevron: false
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
                .accessibilityLabel(L10n("home_learner_a11y_setup"))
            } else {
                BroadcastPickerTriggerView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .opacity(model.isScreenSharing ? 0 : 1)
                    .allowsHitTesting(!model.isScreenSharing)
                    .accessibilityHidden(model.isScreenSharing)
                    .accessibilityLabel(L10n("home_learner_a11y_start"))
            }
        }
    }

    private func roleCardContent(
        title: String,
        subtitle: String,
        symbol: String,
        foreground: Color,
        iconForeground: Color,
        background: Color,
        iconBackground: Color,
        titleSize: CGFloat,
        subtitleSize: CGFloat,
        subtitleColor: Color,
        minHeight: CGFloat,
        showsChevron: Bool
    ) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(iconForeground)
                .frame(width: 46, height: 46)
                .background(iconBackground)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PointaFont.scaled(titleSize, weight: .bold, relativeTo: .title2))
                    .foregroundStyle(foreground)
                Text(subtitle)
                    .font(PointaFont.scaled(subtitleSize, relativeTo: .body))
                    .foregroundStyle(subtitleColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            if showsChevron {
                Image(systemName: PointaSymbol.chevronRight)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.pointaMuted)
                    .accessibilityHidden(true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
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
