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

            ScrollView {
                VStack(spacing: 0) {
                    header

                    if model.phase == .paired {
                        connectedCard
                            .padding(.top, 20)
                    } else {
                        roomCard
                            .padding(.top, 20)
                        if model.isScreenSharing {
                            progressSteps
                                .padding(.top, 16)
                        }
                    }

                    Spacer(minLength: 22)

                    statusRow

                    shareSection
                        .padding(.top, 16)

                    safetyCard
                        .padding(.top, 16)

                    controls
                        .padding(.top, 16)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)

            PointerLensPiPHost(onAttach: model.attachPointerLensSourceView)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            if showHomeHint {
                VStack {
                    Spacer()
                    Text(L10n("room_pointer_lens_started_hint"))
                        .font(PointaFont.scaled(13, weight: .semibold, relativeTo: .footnote))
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

    private var header: some View {
        VStack(spacing: 8) {
            Text(model.phase == .paired ? L10n("room_title_connected") : L10n("room_title_waiting"))
                .font(PointaFont.scaled(28, weight: .bold, relativeTo: .title1))
                .foregroundStyle(Color.pointaInk)
                .multilineTextAlignment(.center)
            Text(model.phase == .paired ? L10n("room_sub_connected") : L10n("room_sub_waiting"))
                .font(PointaFont.scaled(15, relativeTo: .body))
                .foregroundStyle(Color.pointaMuted)
                .multilineTextAlignment(.center)
        }
    }

    private var roomCard: some View {
        VStack(spacing: 14) {
            Text(L10n("room_label_micro"))
                .font(PointaFont.scaled(11, weight: .bold, relativeTo: .caption2))
                .tracking(1.6)
                .foregroundStyle(Color.pointaMuted)
                .accessibilityHidden(true)

            Text(model.roomCode?.value ?? L10n("room_code_placeholder"))
                .font(PointaFont.scaled(PointaTouch.roomCodeFontSize, weight: .semibold, relativeTo: .largeTitle))
                .monospacedDigit()
                .foregroundStyle(Color.pointaInk)
                .tracking(2.6)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
                .accessibilityLabel(
                    model.roomCode.map { L10n("room_code_a11y", $0.value) } ?? L10n("room_code_creating_a11y")
                )

            if let roomCode = model.roomCode {
                HStack(spacing: 10) {
                    ShareLink(item: RoomInvite.message(roomCode: roomCode.value)) {
                        Label(L10n("room_share"), systemImage: PointaSymbol.share)
                            .font(PointaFont.scaled(14, weight: .semibold, relativeTo: .body))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 16)
                            .frame(minHeight: PointaTouch.compactButtonHeight)
                            .background(Color.pointaGreen)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        UIPasteboard.general.string = roomCode.value
                        copied = true
                        Task {
                            try? await Task.sleep(for: .seconds(1.5))
                            copied = false
                        }
                    } label: {
                        Label(
                            copied ? L10n("room_copied") : L10n("room_copy"),
                            systemImage: copied ? PointaSymbol.check : PointaSymbol.copy
                        )
                        .font(PointaFont.scaled(14, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(copied ? Color.pointaGreen : Color.pointaInk)
                        .padding(.horizontal, 14)
                        .frame(minHeight: PointaTouch.compactButtonHeight)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .overlay {
                            Capsule()
                                .stroke(Color.pointaLine, lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: PointaRadius.xl, style: .continuous))
    }

    private var progressSteps: some View {
        HStack(spacing: 6) {
            stepItem(L10n("room_step_share"), active: true)
            Text("—")
                .font(PointaFont.scaled(11, relativeTo: .caption2))
                .foregroundStyle(Color.pointaLineStrong)
                .accessibilityHidden(true)
            stepItem(L10n("room_step_wait"), active: true)
            Text("—")
                .font(PointaFont.scaled(11, relativeTo: .caption2))
                .foregroundStyle(Color.pointaLineStrong)
                .accessibilityHidden(true)
            stepItem(L10n("room_step_point"), active: false)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .accessibilityElement(children: .combine)
    }

    private func stepItem(_ title: String, active: Bool) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(active ? Color.pointaGreen : Color.pointaLineStrong)
                .frame(width: 7, height: 7)
            Text(title)
                .font(PointaFont.scaled(12.5, weight: .semibold, relativeTo: .footnote))
                .foregroundStyle(active ? Color.pointaGreenDeep : Color.pointaMuted)
        }
    }

    private var connectedCard: some View {
        HStack(spacing: 14) {
            Image(systemName: PointaSymbol.eye)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.pointaGreen)
                .frame(width: 46, height: 46)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(model.isScreenSharing ? L10n("room_connected_sharing_title") : L10n("room_connected_waiting_title"))
                    .font(PointaFont.scaled(17, weight: .bold, relativeTo: .headline))
                    .foregroundStyle(Color.pointaInk)
                Text(
                    model.isScreenSharing
                        ? L10n("room_connected_sharing_sub")
                        : L10n("room_connected_waiting_sub")
                )
                .font(PointaFont.scaled(13.5, relativeTo: .body))
                .foregroundStyle(Color.pointaMuted)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.pointaGreenTint)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.pointaLine, lineWidth: 1)
        }
    }

    private var statusRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(waitDotColor)
                .frame(width: 8, height: 8)
            Text(waitingText)
                .font(PointaFont.scaled(15, weight: .semibold, relativeTo: .body))
                .foregroundStyle(statusTextColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var safetyCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: PointaSymbol.shield)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.pointaGreen)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n("room_safety_1"))
                    .font(PointaFont.scaled(13.5, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(Color.pointaInk)
                Text(L10n("room_safety_2"))
                    .font(PointaFont.scaled(13.5, relativeTo: .footnote))
                    .foregroundStyle(Color.pointaMuted)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.pointaGreenTint)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var shareSection: some View {
        if !model.isScreenSharing {
            BroadcastStartButton()
        } else {
            VStack(spacing: 12) {
                if model.phase == .paired {
                    if model.isPointerLensActive {
                        Text(L10n("room_pointer_lens_active"))
                            .font(PointaFont.scaled(15, weight: .bold, relativeTo: .body))
                            .foregroundStyle(Color.pointaGreen)
                        Text(L10n("room_pointer_lens_active_sub"))
                            .font(PointaFont.scaled(13, relativeTo: .footnote))
                            .foregroundStyle(Color.pointaMuted)
                            .multilineTextAlignment(.center)
                    } else {
                        lensCard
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
                                L10n("room_pointer_lens_start"),
                                systemImage: PointaSymbol.pointerLens
                            )
                            .font(PointaFont.scaled(16, weight: .bold, relativeTo: .body))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, minHeight: PointaTouch.buttonHeight)
                            .background(Color.pointaGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    Text(L10n("room_sharing_on"))
                        .font(PointaFont.scaled(15, weight: .bold, relativeTo: .body))
                        .foregroundStyle(Color.pointaGreen)
                    Text(L10n("room_wait_family_join"))
                        .font(PointaFont.scaled(13, relativeTo: .footnote))
                        .foregroundStyle(Color.pointaMuted)
                        .multilineTextAlignment(.center)
                }

                if let error = model.pointerLensError {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: PointaSymbol.alert)
                            .font(.system(size: 14, weight: .semibold))
                        Text(error)
                            .font(PointaFont.scaled(14, weight: .medium, relativeTo: .footnote))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Color.pointaError)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var lensCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(L10n("lens_card_title"), systemImage: PointaSymbol.pointerLens)
                .font(PointaFont.scaled(18, weight: .semibold, relativeTo: .headline))
                .foregroundStyle(Color.pointaInk)
                .fixedSize(horizontal: false, vertical: true)
            lensStep(number: 1, text: L10n("lens_step_1"))
            lensStep(number: 2, text: L10n("lens_step_2"))
            lensStep(number: 3, text: L10n("lens_step_3"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.pointaGreenTint)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func lensStep(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(number)")
                .font(PointaFont.scaled(12, weight: .bold, relativeTo: .caption1))
                .foregroundStyle(Color.white)
                .frame(width: 20, height: 20)
                .background(Color.pointaGreen)
                .clipShape(Circle())
            Text(text)
                .font(PointaFont.scaled(14, relativeTo: .body))
                .foregroundStyle(Color.pointaInkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var controls: some View {
        if model.phase == .paired {
            HStack(spacing: 28) {
                Button {
                    model.toggleMicrophone()
                } label: {
                    Image(systemName: model.isMicrophoneMuted ? "mic.slash.fill" : "mic.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Color.pointaInk)
                        .frame(width: 52, height: 52)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(Color.pointaLine, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    L10n(model.isMicrophoneMuted ? "room_mic_a11y_on" : "room_mic_a11y_off")
                )

                Button {
                    model.endSession()
                    dismiss()
                } label: {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .frame(width: 52, height: 52)
                        .background(Color.pointaCoral)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n("room_hangup_a11y"))
            }
        } else {
            Button {
                model.endSession()
                dismiss()
            } label: {
                Text(L10n("room_stop_sharing"))
                    .font(PointaFont.scaled(15, weight: .semibold, relativeTo: .body))
                    .foregroundStyle(Color.pointaOrangeDeep)
                    .frame(maxWidth: .infinity, minHeight: PointaTouch.minTarget)
            }
            .buttonStyle(.plain)
        }
    }

    private var waitingText: String {
        switch model.phase {
        case .failed(let message):
            return message
        case .paired:
            return model.isScreenSharing
                ? L10n("room_sharing_active")
                : L10n("room_connected_waiting_share")
        case .waiting:
            return L10n("room_waiting_code")
        default:
            return L10n("room_creating_code")
        }
    }

    private var waitDotColor: Color {
        if case .failed = model.phase {
            return Color.pointaError
        }
        if model.phase == .paired || model.isScreenSharing {
            return Color.pointaGreen
        }
        return Color.pointaMuted
    }

    private var statusTextColor: Color {
        if case .failed = model.phase {
            return Color.pointaError
        }
        return Color.pointaGreenDeep
    }
}
