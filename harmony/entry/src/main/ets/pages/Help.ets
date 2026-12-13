import { router } from '@kit.ArkUI';

@Entry
@Component
struct Help {
  @Builder
  private step(number: number, title: string, body: string, asset: string) {
    Row({ space: 16 }) {
      Image($rawfile(asset))
        .width(92)
        .height(200)
        .objectFit(ImageFit.Cover)
        .borderRadius(14)
        .border({ width: 1, color: '#E6E1D6' })

      Column({ space: 7 }) {
        Text(`${number}. ${title}`)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1917')
          .width('100%')
        Text(body)
          .fontSize(13)
          .fontColor('#797162')
          .lineHeight(21)
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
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

        Text('开始前：学习端先允许屏幕共享和麦克风。权限不齐时不会生成房间号。')
          .fontSize(12)
          .fontColor('#797162')
          .lineHeight(20)
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .border({ width: 1, color: '#E6E1D6' })

        this.step(
          1,
          '点“我不会”',
          '需要帮助的人点绿色卡片，接下来会打开系统屏幕共享。',
          'help/help-home.jpg'
        )
        this.step(
          2,
          '把房间号发给家人',
          '系统开始共享后，复制或分享这 6 位数字。页面会一直显示当前房间号。',
          'help/help-room.jpg'
        )
        this.step(
          3,
          '家人输入房间号',
          '教学端点“我来教”，输入 6 位数字，输满后会自动连接。',
          'help/help-teacher.jpg'
        )
        this.step(
          4,
          '看屏幕，跟着红圈操作',
          '教学端可以圈画或点按。红色痕迹约 3 秒后消失，只指不控。',
          'help/help-pointer.jpg'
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
