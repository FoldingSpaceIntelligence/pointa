import ReplayKit
import SwiftUI

struct BroadcastPickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let extensionIdentifier = "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(x: 0, y: 0, width: 76, height: 76)
        )
        picker.preferredExtension = extensionIdentifier
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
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
