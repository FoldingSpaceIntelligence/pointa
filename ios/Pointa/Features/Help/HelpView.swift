import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color.pointaInk)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)

                    Text("指点一下怎么用的")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.pointaInk)
                    Spacer()
                }

                helpSection(
                    icon: "person.2",
                    title: "先分清两个角色",
                    body: "“我不会”是学习端，共享自己的屏幕。“我来教”是教学端，输入房间号后看屏幕并指导。"
                )

                helpSection(
                    icon: "lock.shield",
                    title: "先给必要权限",
                    body: "学习端需要系统屏幕共享授权、麦克风；Android 还需要通知和悬浮窗。权限不齐时不会生成房间号。"
                )

                helpSection(
                    icon: "number",
                    title: "用房间号连接",
                    body: "学习端生成 6 位房间号后，复制或分享给家人。教学端点“我来教”，输入这 6 位数字，输满会自动连接。"
                )

                helpSection(
                    icon: "hand.tap",
                    title: "一边说，一边指",
                    body: "双方可以双向通话。教学端拖动屏幕画线，轻点点按；红色标记 3 秒后消失。"
                )

                helpSection(
                    icon: "rectangle.inset.filled",
                    title: "看指导的位置",
                    body: "Android 学习端直接显示在目标 App 上方。iOS 和 HarmonyOS 使用指点镜，在小窗里看当前屏幕和红色标注。"
                )

                Text("只指不控 · 不录像 · 不保存屏幕历史")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.pointaMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .padding(24)
        }
        .background(Color.pointaCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
    }

    private func helpSection(
        icon: String,
        title: String,
        body: String
    ) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.pointaGreen)
                .frame(width: 38, height: 38)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Text(body)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.pointaMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
