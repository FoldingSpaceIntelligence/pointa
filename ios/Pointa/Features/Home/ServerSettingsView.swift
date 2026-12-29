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
            Text(L10n("server_connect_title"))
                .font(PointaFont.scaled(22, weight: .bold, relativeTo: .title2))
                .foregroundStyle(Color.pointaInk)
            Text(L10n("server_body_open_source"))
                .font(PointaFont.scaled(14, relativeTo: .body))
                .foregroundStyle(Color.pointaMuted)
                .lineSpacing(4)

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n("server_address_title"))
                    .font(PointaFont.scaled(13, weight: .semibold, relativeTo: .caption1))
                    .foregroundStyle(Color.pointaMuted)
                TextField("wss://signal.example.com", text: $value)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(PointaFont.scaled(16, relativeTo: .body))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 48)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: PointaRadius.md, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: PointaRadius.md, style: .continuous)
                            .stroke(error == nil ? Color.pointaLine : Color.pointaError, lineWidth: 1)
                    }
                    .accessibilityLabel(L10n("server_address_title"))
                if let error {
                    Text(error)
                        .font(PointaFont.scaled(13.5, relativeTo: .footnote))
                        .foregroundStyle(Color.pointaError)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Button {
                save()
            } label: {
                Text(L10n("action_save_continue"))
                    .font(PointaFont.scaled(16, weight: .bold, relativeTo: .body))
                    .frame(maxWidth: .infinity, minHeight: PointaTouch.buttonHeight)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.white)
            .background(Color.pointaGreen)
            .clipShape(RoundedRectangle(cornerRadius: PointaRadius.md, style: .continuous))

            Button(L10n("action_cancel"), action: onCancel)
                .font(PointaFont.scaled(14, relativeTo: .body))
                .foregroundStyle(Color.pointaMuted)
                .frame(maxWidth: .infinity, minHeight: PointaTouch.minTarget)
                .buttonStyle(.plain)

            Spacer(minLength: 0)
        }
        .padding(24)
        .background(Color.pointaCanvas)
    }

    private func save() {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.hasPrefix("ws://") || normalized.hasPrefix("wss://") else {
            error = L10n("server_error_scheme")
            return
        }
        error = nil
        onSave(normalized)
    }
}
