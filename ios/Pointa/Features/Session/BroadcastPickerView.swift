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
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("开始共享屏幕")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Text("点击右侧录制按钮，再选择“指点一下”")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.pointaMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
            BroadcastPickerView()
                .frame(width: 72, height: 72)
                .background(Color.pointaCanvas)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(Color.pointaCoral, lineWidth: 3)
                }
                .shadow(color: Color.pointaCoral.opacity(0.22), radius: 10, y: 5)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.pointaCoral.opacity(0.55), lineWidth: 1.5)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("开始共享屏幕")
        .accessibilityHint("打开系统广播选择器")
    }
}
