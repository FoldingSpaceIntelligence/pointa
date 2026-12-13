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
        picker.accessibilityLabel = "开始共享屏幕"
        picker.accessibilityHint = "打开系统广播选择器"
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
        button.accessibilityLabel = "开始共享屏幕"
        button.accessibilityHint = "打开系统广播选择器"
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
            Text("开始共享屏幕")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.pointaInk)
            BroadcastPickerView()
                .frame(width: 82, height: 82)
            Text("点击录制按钮，在系统弹窗选择“指点一下”")
                .font(.system(size: 12))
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
        .accessibilityLabel("开始共享屏幕")
        .accessibilityHint("打开系统广播选择器")
    }
}
