import { router } from '@kit.ArkUI';

@Entry
@Component
struct Help {
  @Builder
  private section(title: string, body: string) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1917')
        .width('100%')
      Text(body)
        .fontSize(14)
        .fontColor('#797162')
        .lineHeight(22)
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Scroll() {
      Column({ space: 22 }) {
        Row({ space: 8 }) {
          Button('‹')
            .fontSize(26)
            .fontColor('#1A1917')
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              router.back();
            })
          Text('指点一下怎么用的')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1917')
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        this.section(
          '先分清两个角色',
          '“我不会”是学习端，共享自己的屏幕。“我来教”是教学端，输入房间号后看屏幕并指导。'
        )
        this.section(
          '先给必要权限',
          '学习端需要系统屏幕共享授权和麦克风。权限不齐时不会生成房间号。'
        )
        this.section(
          '用房间号连接',
          '学习端生成 6 位房间号后，复制或分享给家人。教学端输入这 6 位数字，输满会自动连接。'
        )
        this.section(
          '一边说，一边指',
          '双方可以双向通话。教学端拖动画线，轻点点按；红色标记 3 秒后消失。'
        )
        this.section(
          '看指导的位置',
          'Android 直接显示在目标 App 上方。iOS 和 HarmonyOS 使用指点镜，在小窗里看当前屏幕和红色标注。'
        )

        Text('只指不控 · 不录像 · 不保存屏幕历史')
          .fontSize(12)
          .fontColor('#797162')
          .width('100%')
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding(24)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FBF9F4')
  }
}
