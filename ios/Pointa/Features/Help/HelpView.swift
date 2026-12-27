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

                HStack(spacing: 10) {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(Color.pointaMuted)
                    Text("开始前：需要帮助的人先允许屏幕共享和麦克风；Android 还需要通知和悬浮窗。")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.pointaMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .background(Color.pointaCreamDeep)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                guideStep(
                    number: 1,
                    title: "点“我不会”",
                    body: "需要帮助的人点「我不会」，按提示允许共享屏幕。"
                )

                guideStep(
                    number: 2,
                    title: "把房间号发给家人",
                    body: "系统开始共享后，复制或分享这 6 位数字。页面会一直显示当前房间号。"
                )

                guideStep(
                    number: 3,
                    title: "家人输入房间号",
                    body: "家人点「我来教」，输入 6 位数字，输满后会自动连接。"
                )

                guideStep(
                    number: 4,
                    title: "看屏幕，跟着红圈操作",
                    body: "家人可以圈画或点按。红色痕迹约 3 秒后消失，只指不控。"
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

    private func guideStep(
        number: Int,
        title: String,
        body: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.pointaInk)
                .frame(width: 28, height: 28)
                .background(Color.pointaCreamDeep)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.pointaInk)
                Text(body)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.pointaMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .background(Color.white)
    }
}
