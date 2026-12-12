import ReplayKit
import SwiftUI

struct BroadcastPickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let extensionIdentifier = "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(x: 0, y: 0, width: 44, height: 44)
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
        ZStack {
            HStack(spacing: 12) {
                Image(systemName: "record.circle")
                    .font(.system(size: 22, weight: .semibold))
                VStack(alignment: .leading, spacing: 3) {
                    Text("开始共享屏幕")
                        .font(.system(size: 17, weight: .bold))
                    Text("点击这里，在系统弹窗选择“指点一下”")
                        .font(.system(size: 12))
                        .opacity(0.78)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 76)
            .background(Color.pointaGreen)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            BroadcastPickerView()
                .opacity(0.02)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("开始共享屏幕")
        .accessibilityHint("打开系统广播选择器")
    }
}
