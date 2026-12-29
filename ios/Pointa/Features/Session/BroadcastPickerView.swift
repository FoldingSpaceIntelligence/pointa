import ReplayKit
import SwiftUI

struct BroadcastPickerView: UIViewRepresentable {
    var initialSize = CGSize(width: 76, height: 76)

    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let extensionIdentifier = "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(origin: .zero, size: initialSize)
        )
        picker.preferredExtension = extensionIdentifier
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct BroadcastPickerTriggerView: UIViewRepresentable {
    func makeUIView(context: Context) -> FullSurfaceBroadcastPickerView {
        let picker = FullSurfaceBroadcastPickerView(frame: .zero)
        picker.preferredExtension =
            "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        picker.alpha = 0.02
        picker.accessibilityLabel = L10n("broadcast_a11y_start")
        picker.accessibilityHint = L10n("broadcast_a11y_hint")
        return picker
    }

    func updateUIView(_ uiView: FullSurfaceBroadcastPickerView, context: Context) {}
}

final class FullSurfaceBroadcastPickerView: RPSystemBroadcastPickerView {
    override func layoutSubviews() {
        super.layoutSubviews()
        guard let button = BroadcastPickerButtonLocator.firstButton(in: self) else {
            return
        }
        // ReplayKit exposes only its small native record control. Expanding that
        // control to the card keeps the system-owned sheet while making the whole
        // learner card tappable.
        button.frame = bounds
        button.accessibilityLabel = L10n("broadcast_a11y_start")
        button.accessibilityHint = L10n("broadcast_a11y_hint")
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard self.point(inside: point, with: event) else {
            return nil
        }
        if let button = BroadcastPickerButtonLocator.firstButton(in: self) {
            return button
        }
        return super.hitTest(point, with: event)
    }
}

enum BroadcastPickerButtonLocator {
    @discardableResult
    static func trigger(in root: UIView) -> Bool {
        // ReplayKit exposes no public "open picker" method; forward the card tap
        // to the picker's native control so the system sheet opens directly.
        guard let button = firstButton(in: root) else {
            return false
        }
        button.sendActions(for: .touchDown)
        button.sendActions(for: .touchUpInside)
        return true
    }

    static func firstButton(in root: UIView) -> UIButton? {
        if let button = root as? UIButton {
            return button
        }
        for subview in root.subviews {
            if let button = firstButton(in: subview) {
                return button
            }
        }
        return nil
    }
}

struct BroadcastStartButton: View {
    var body: some View {
        VStack(spacing: 10) {
            Text(L10n("broadcast_start_title"))
                .font(PointaFont.scaled(17, weight: .bold, relativeTo: .headline))
                .foregroundStyle(Color.pointaInk)
            BroadcastPickerView()
                .frame(width: 82, height: 82)
            Text(L10n("broadcast_start_hint"))
                .font(PointaFont.scaled(13, relativeTo: .footnote))
                .foregroundStyle(Color.pointaMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.pointaLine, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n("broadcast_a11y_start"))
        .accessibilityHint(L10n("broadcast_a11y_hint"))
    }
}
