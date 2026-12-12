import SwiftUI

struct ServerSettingsView: View {
    let currentValue: String
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @State private var value: String
    @State private var error: String?

    init(
        currentValue: String,
        onSave: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.currentValue = currentValue
        self.onSave = onSave
        self.onCancel = onCancel
        _value = State(initialValue: currentValue)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("连接自建服务器")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.pointaInk)
            Text("开源版不内置服务器。两台手机需要填写同一个信令地址。")
                .font(.system(size: 14))
                .foregroundStyle(Color.pointaMuted)
                .lineSpacing(4)

            VStack(alignment: .leading, spacing: 8) {
                Text("服务器地址")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.pointaMuted)
                TextField("wss://signal.example.com", text: $value)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 12)
                    .frame(height: 46)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(error == nil ? Color.pointaLine : Color.pointaCoral, lineWidth: 1)
                    }
                    .accessibilityLabel("服务器地址")
                if let error {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.pointaCoral)
                }
            }

            Button {
                save()
            } label: {
                Text("保存并继续")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.white)
            .background(Color.pointaGreen)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Button("取消", action: onCancel)
                .font(.system(size: 14))
                .foregroundStyle(Color.pointaMuted)
                .frame(maxWidth: .infinity, minHeight: 44)
                .buttonStyle(.plain)

            Spacer(minLength: 0)
        }
        .padding(24)
        .background(Color.pointaCanvas)
    }

    private func save() {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.hasPrefix("ws://") || normalized.hasPrefix("wss://") else {
            error = "地址需要以 ws:// 或 wss:// 开头"
            return
        }
        error = nil
        onSave(normalized)
    }
}
