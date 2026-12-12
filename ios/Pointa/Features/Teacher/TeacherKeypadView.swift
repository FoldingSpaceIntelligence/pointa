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
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(Color.pointaInk)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                Text("输入对方的数字")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Spacer()
            }

            Text("输满 6 位自动连接")
                .font(.system(size: 12))
                .foregroundStyle(Color.pointaMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 20)

            HStack(spacing: 6) {
                ForEach(0..<6, id: \.self) { index in
                    Text(character(at: index))
                        .font(.system(size: 27, weight: .light))
                        .foregroundStyle(Color.pointaInk)
                        .frame(maxWidth: .infinity, minHeight: 58)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.pointaLine, lineWidth: 1)
                        }
                }
            }
            .padding(.top, 10)

            Text(errorText)
                .font(.system(size: 11))
                .foregroundStyle(Color.pointaCoral)
                .frame(maxWidth: .infinity, minHeight: 18)
                .padding(.top, 8)

            Spacer(minLength: 20)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(1...9, id: \.self) { number in
                    key("\(number)") {
                        append("\(number)")
                    }
                }
                Color.clear
                    .frame(height: 62)
                key("0") {
                    append("0")
                }
                key("⌫", size: 22) {
                    deleteLast()
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.pointaCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .onAppear {
            model.mode = .teacher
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
        size: CGFloat = 26,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: size, weight: .regular))
                .foregroundStyle(Color.pointaInk)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(KeypadButtonStyle())
        .accessibilityLabel(title == "⌫" ? "删除" : title)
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
        if case .failed = model.phase {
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
