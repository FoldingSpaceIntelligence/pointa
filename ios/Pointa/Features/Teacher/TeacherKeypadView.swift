import SwiftUI

struct TeacherKeypadView: View {
    @ObservedObject var model: HomeViewModel
    let navigate: (AppRoute) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var digits = ""

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 10),
        count: 3
    )

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: PointaSymbol.back)
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(Color.pointaInk)
                            .frame(width: PointaTouch.minTarget, height: PointaTouch.minTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n("action_back"))

                    Text(L10n("keypad_title"))
                        .font(PointaFont.scaled(22, weight: .bold, relativeTo: .title2))
                        .foregroundStyle(Color.pointaInk)
                    Spacer()
                }

                Text(L10n("keypad_sub"))
                    .font(PointaFont.scaled(14, relativeTo: .body))
                    .foregroundStyle(Color.pointaMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 14)

                slotRow
                    .padding(.top, 10)

                errorRow

                Spacer(minLength: 20)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(1...9, id: \.self) { number in
                        key("\(number)") {
                            append("\(number)")
                        }
                    }
                    Color.clear
                        .frame(height: PointaTouch.keypadKeyHeight)
                    key("0") {
                        append("0")
                    }
                    backspaceKey
                }
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.pointaCanvas.ignoresSafeArea())
            .navigationBarBackButtonHidden(true)
        }
        .onAppear {
            model.mode = .teacher
        }
    }

    private var slotRow: some View {
        HStack(spacing: 6) {
            ForEach(0..<6, id: \.self) { index in
                let focused = index == digits.count && digits.count < 6
                Text(character(at: index))
                    .font(PointaFont.scaled(28, weight: .semibold, relativeTo: .title2))
                    .monospacedDigit()
                    .foregroundStyle(Color.pointaInk)
                    .frame(maxWidth: .infinity, minHeight: PointaTouch.slotHeight)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: PointaRadius.input, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: PointaRadius.input, style: .continuous)
                            .stroke(
                                focused ? Color.pointaGreen : Color.pointaLine,
                                lineWidth: focused ? 2 : 1
                            )
                    }
                    .shadow(
                        color: focused ? Color.pointaGreen.opacity(0.12) : .clear,
                        radius: 4
                    )
            }
        }
    }

    @ViewBuilder
    private var errorRow: some View {
        if !errorText.isEmpty {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: PointaSymbol.alert)
                    .font(.system(size: 14, weight: .semibold))
                Text(errorText)
                    .font(PointaFont.scaled(14, weight: .semibold, relativeTo: .footnote))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.pointaError)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color.pointaErrorSoft)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.pointaError.opacity(0.35), lineWidth: 1)
            }
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
        } else {
            Color.clear
                .frame(height: 24)
                .padding(.top, 10)
        }
    }

    private var errorText: String {
        if case .failed(let message) = model.phase {
            return message
        }
        return ""
    }

    private func key(
        _ title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(PointaFont.scaled(28, weight: .medium, relativeTo: .title2))
                .foregroundStyle(Color.pointaInk)
                .frame(maxWidth: .infinity, minHeight: PointaTouch.keypadKeyHeight)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: PointaRadius.input, style: .continuous))
        }
        .buttonStyle(KeypadButtonStyle())
        .accessibilityLabel(title)
    }

    private var backspaceKey: some View {
        Button {
            deleteLast()
        } label: {
            Image(systemName: PointaSymbol.backspace)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color.pointaInk)
                .frame(maxWidth: .infinity, minHeight: PointaTouch.keypadKeyHeight)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: PointaRadius.input, style: .continuous))
        }
        .buttonStyle(KeypadButtonStyle())
        .accessibilityLabel(L10n("keypad_delete_a11y"))
    }

    private func character(at index: Int) -> String {
        guard index < digits.count else {
            return ""
        }
        let position = digits.index(digits.startIndex, offsetBy: index)
        return String(digits[position])
    }

    private func append(_ value: String) {
        guard digits.count < 6 else {
            return
        }
        digits.append(value)
        if digits.count == 6 {
            model.updateJoinCode(digits)
            model.start()
            navigate(.call)
        }
    }

    private func deleteLast() {
        guard !digits.isEmpty else {
            return
        }
        digits.removeLast()
        model.updateJoinCode(digits)
    }
}

private struct KeypadButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
