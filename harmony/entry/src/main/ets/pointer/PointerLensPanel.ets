import {
  NormalizedRect,
  clampLensFrame,
  focusedRegion,
  lensPoint
} from './PointerLensGeometry';

@Component
struct MockLearnerScreen {
  @Prop screenWidth: number = 360;
  @Prop screenHeight: number = 620;

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column({ space: 0 }) {
        Row() {
          Text('‹')
            .fontSize(24)
            .fontColor('#17695A')
          Blank()
          Text('照片')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
          Blank()
          Text('完成')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .padding({ left: 15, right: 15 })
            .height(32)
            .backgroundColor('#248C69')
            .borderRadius(16)
        }
        .width('100%')
        .height(this.screenHeight * 0.075)
        .padding({ left: this.screenWidth * 0.045, right: this.screenWidth * 0.045 })
        .backgroundColor(Color.White)

        Stack() {
          Column()
            .width('100%')
            .height('100%')
            .linearGradient({
              angle: 145,
              colors: [
                ['#8DB8A7', 0.0],
                ['#D2AB73', 0.42],
                ['#C56F59', 0.7],
                ['#61777B', 1.0]
              ]
            })
          Row()
            .width(this.screenWidth * 0.25)
            .height(this.screenHeight * 0.25)
            .backgroundColor('#F4E8D1')
            .borderRadius(this.screenWidth * 0.12)
            .position({ x: this.screenWidth * 0.62, y: this.screenHeight * 0.11 })
        }
        .width('100%')
        .height(this.screenHeight * 0.34)
        .margin({
          left: this.screenWidth * 0.035,
          right: this.screenWidth * 0.035,
          top: this.screenHeight * 0.018
        })

        Column({ space: 5 }) {
          Text('海边合影')
            .fontSize(this.screenWidth * 0.045)
            .fontWeight(FontWeight.Bold)
          Text('今天 09:18 · 相册')
            .fontSize(this.screenWidth * 0.029)
            .fontColor('#6D675D')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({
          left: this.screenWidth * 0.05,
          right: this.screenWidth * 0.05,
          top: this.screenHeight * 0.02,
          bottom: this.screenHeight * 0.02
        })

        ForEach(['共享', '添加到相簿', '删除照片'], (title: string) => {
          Row() {
            Text(title)
              .fontSize(this.screenWidth * 0.034)
            Blank()
            Text('›')
              .fontSize(this.screenWidth * 0.045)
              .fontColor('#9A9F9B')
          }
          .width('100%')
          .height(this.screenHeight * 0.066)
          .padding({ left: this.screenWidth * 0.05, right: this.screenWidth * 0.05 })
          .border({ width: { top: 0.5 }, color: '#E0E2DF' })
        })

        Blank()
      }
      .width(this.screenWidth)
      .height(this.screenHeight)
      .backgroundColor('#F7F8F5')

    }
    .width(this.screenWidth)
    .height(this.screenHeight)
    .clip(true)
  }
}

@Component
export struct PointerLensPanel {
  @State private lensVisible: boolean = true;
  @State private lensX: number = 0;
  @State private lensY: number = 0;
  @State private lensWidth: number = 204;
  @State private lensHeight: number = 270;
  @State private targetX: number = 0.9;
  @State private targetY: number = 0.075;
  @State private containerWidth: number = 360;
  @State private containerHeight: number = 500;
  @State private dragStartX: number = 0;
  @State private dragStartY: number = 0;
  @State private resizeStartWidth: number = 0;
  @State private resizeStartHeight: number = 0;
  private initialized: boolean = false;
  private readonly zoom: number = 2.2;

  private getFocusRegion(): NormalizedRect {
    const innerWidth = Math.max(1, this.lensWidth - 18);
    const innerHeight = Math.max(1, this.lensHeight - 74);
    return focusedRegion(
      { x: this.targetX, y: this.targetY },
      this.zoom,
      this.containerWidth / this.containerHeight,
      innerWidth / innerHeight
    );
  }

  private placeLensIfNeeded(): void {
    if (this.initialized || this.containerWidth <= 0 || this.containerHeight <= 0) {
      return;
    }
    this.lensWidth = Math.min(204, this.containerWidth - 32);
    this.lensHeight = Math.min(270, this.containerHeight - 120);
    const candidate = clampLensFrame(
      {
        x: this.containerWidth - this.lensWidth - 16,
        y: Math.min(this.containerHeight * 0.48, this.containerHeight - this.lensHeight - 18),
        width: this.lensWidth,
        height: this.lensHeight
      },
      { x: 0, y: 0, width: this.containerWidth, height: this.containerHeight }
    );
    this.lensX = candidate.x;
    this.lensY = candidate.y;
    this.initialized = true;
  }

  @Builder
  private controlBar() {
    Row({ space: 10 }) {
      Button('老师圈一下')
        .height(44)
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor('#E94F2C')
        .onClick(() => {
          this.targetX = Math.random() > 0.5 ? 0.9 : 0.18;
          this.targetY = this.targetX > 0.5 ? 0.075 : 0.68;
          this.lensVisible = true;
        })
      Button(this.lensVisible ? '隐藏指点镜' : '显示指点镜')
        .height(44)
        .fontSize(14)
        .fontColor('#211E19')
        .backgroundColor('#F1E8DA')
        .onClick(() => {
          this.lensVisible = !this.lensVisible;
        })
      Blank()
      Text('2.2×')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor('#17695A')
        .padding({ left: 10, right: 10 })
        .height(34)
        .backgroundColor('#E6F0EB')
        .borderRadius(8)
    }
    .width('100%')
  }

  build() {
    Column({ space: 12 }) {
      Stack({ alignContent: Alignment.TopStart }) {
        MockLearnerScreen({
          screenWidth: this.containerWidth,
          screenHeight: this.containerHeight
        })

        if (this.lensVisible) {
          Column({ space: 6 }) {
            Row({ space: 7 }) {
              Row()
                .width(7)
                .height(7)
                .backgroundColor('#17695A')
                .borderRadius(4)
              Text('POINTA · 指点镜')
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor('#6D675D')
              Blank()
              Button('×')
                .width(44)
                .height(44)
                .fontSize(18)
                .fontColor('#6D675D')
                .backgroundColor(Color.Transparent)
                .onClick(() => {
                  this.lensVisible = false;
                })
            }
            .width('100%')
            .height(28)

            Stack({ alignContent: Alignment.TopStart }) {
              MockLearnerScreen({
                screenWidth: Math.max(1, (this.lensWidth - 18) / this.getFocusRegion().width),
                screenHeight: Math.max(1, (this.lensHeight - 74) / this.getFocusRegion().height)
              })
                .position({
                  x: -this.getFocusRegion().x *
                    ((this.lensWidth - 18) / this.getFocusRegion().width),
                  y: -this.getFocusRegion().y *
                    ((this.lensHeight - 74) / this.getFocusRegion().height)
                })

              Row()
                .width(38)
                .height(38)
                .backgroundColor(Color.Transparent)
                .border({ width: 2, color: '#E94F2C', radius: 19 })
                .position({
                  x: lensPoint(
                    { x: this.targetX, y: this.targetY },
                    this.getFocusRegion()
                  ).x * (this.lensWidth - 18) - 19,
                  y: lensPoint(
                    { x: this.targetX, y: this.targetY },
                    this.getFocusRegion()
                  ).y * (this.lensHeight - 74) - 19
                })
            }
            .width(this.lensWidth - 18)
            .height(this.lensHeight - 74)
            .backgroundColor('#F7F8F5')
            .border({ width: 0.5, color: '#CECFCB', radius: 8 })
            .clip(true)

            Row({ space: 7 }) {
              Row()
                .width(8)
                .height(8)
                .backgroundColor('#E94F2C')
                .borderRadius(4)
              Text('红圈就是老师指的位置')
                .fontSize(11)
                .fontWeight(FontWeight.Medium)
                .fontColor('#211E19')
            }
            .width('100%')

            Blank()
          }
          .width(this.lensWidth)
          .height(this.lensHeight)
          .padding(9)
          .backgroundColor('#FAF7EF')
          .borderRadius(14)
          .shadow({
            radius: 24,
            color: 'rgba(24, 21, 18, 0.24)',
            offsetX: 0,
            offsetY: 10
          })
          .position({ x: this.lensX, y: this.lensY })
          .gesture(
            PanGesture()
              .onActionStart(() => {
                this.dragStartX = this.lensX;
                this.dragStartY = this.lensY;
              })
              .onActionUpdate((event: GestureEvent) => {
                const next = clampLensFrame(
                  {
                    x: this.dragStartX + event.offsetX,
                    y: this.dragStartY + event.offsetY,
                    width: this.lensWidth,
                    height: this.lensHeight
                  },
                  { x: 0, y: 0, width: this.containerWidth, height: this.containerHeight }
                );
                this.lensX = next.x;
                this.lensY = next.y;
              })
          )

          Stack() {
            Text('↘')
              .fontSize(13)
              .fontColor('#6D675D')
          }
          .width(44)
          .height(44)
          .backgroundColor('#F4EDDF')
          .borderRadius(9)
          .position({
            x: this.lensX + this.lensWidth - 43,
            y: this.lensY + this.lensHeight - 43
          })
          .gesture(
            PanGesture()
              .onActionStart(() => {
                this.resizeStartWidth = this.lensWidth;
                this.resizeStartHeight = this.lensHeight;
              })
              .onActionUpdate((event: GestureEvent) => {
                const next = clampLensFrame(
                  {
                    x: this.lensX,
                    y: this.lensY,
                    width: this.resizeStartWidth + event.offsetX,
                    height: this.resizeStartHeight + event.offsetY
                  },
                  { x: 0, y: 0, width: this.containerWidth, height: this.containerHeight }
                );
                this.lensWidth = Math.max(172, next.width);
                this.lensHeight = Math.max(218, next.height);
              })
          )
        }
      }
      .width('100%')
      .height(500)
      .backgroundColor('#EEE7DA')
      .clip(true)
      .onAreaChange((_oldValue: Area, newValue: Area) => {
        this.containerWidth = Number(newValue.width);
        this.containerHeight = Number(newValue.height);
        this.placeLensIfNeeded();
      })

      this.controlBar()
    }
    .width('100%')
  }
}
