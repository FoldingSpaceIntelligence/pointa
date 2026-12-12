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
    func makeUIView(context: Context) -> BroadcastPickerTriggerControl {
        BroadcastPickerTriggerControl()
    }

    func updateUIView(_ uiView: BroadcastPickerTriggerControl, context: Context) {}
}

final class BroadcastPickerTriggerControl: UIView {
    private let picker: RPSystemBroadcastPickerView
    private let triggerButton = UIButton(type: .custom)

    override init(frame: CGRect) {
        let extensionIdentifier = "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        picker = RPSystemBroadcastPickerView(frame: .zero)
        picker.preferredExtension = extensionIdentifier
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        picker.alpha = 0.02
        picker.isUserInteractionEnabled = false
        super.init(frame: frame)

        backgroundColor = .clear
        isAccessibilityElement = false

        addSubview(picker)
        triggerButton.backgroundColor = .clear
        triggerButton.accessibilityLabel = "开始共享屏幕"
        triggerButton.accessibilityHint = "打开系统广播选择器"
        triggerButton.addTarget(self, action: #selector(openPicker), for: .touchUpInside)
        addSubview(triggerButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        picker.frame = bounds
        triggerButton.frame = bounds
    }

    @objc private func openPicker() {
        BroadcastPickerButtonLocator.trigger(in: picker)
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
        button.sendActions(for: .allTouchEvents)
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
