import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { ScreenCaptureProbe } from '../capture/ScreenCaptureProbe';
import { BUILTIN_SERVER_URL } from '../config/BuiltinServerUrl';
import { PointerLensPanel } from '../pointer/PointerLensPanel';
import { ServerMessage } from '../protocol/messages';
import { WebRTCSessionView } from '../session/WebRTCSessionView';
import { SignalingClient } from '../signaling/SignalingClient';

@Entry
@Component
struct Index {
  @State private serverUrl: string = BUILTIN_SERVER_URL;
  @State private serverConfigured: boolean = BUILTIN_SERVER_URL.length > 0;
  @State private roomId: string = '';
  @State private joinId: string = '';
  @State private status: string = '未连接';
  @State private role: string = 'idle';
  @State private captureStatus: string = '录屏探针未启动';
  @State private pointerLensVisible: boolean = false;
  @State private webRTCSessionVisible: boolean = false;

  private signaling: SignalingClient | undefined = undefined;
  private capture: ScreenCaptureProbe = new ScreenCaptureProbe();

  aboutToDisappear(): void {
    this.signaling?.close();
  }

  private createClient(): SignalingClient {
    return new SignalingClient(
      (): void => {
        this.status = '信令服务已连接';
      },
      (message: ServerMessage): void => {
        switch (message.type) {
          case 'registered':
            this.roomId = message.id;
            this.role = 'learner';
            this.status = '等待家人输入数字';
            break;
          case 'paired':
            this.role = message.role;
            this.roomId = message.id;
            this.status = message.role === 'learner' ? '家人已加入' : '已连接家人';
            break;
          case 'peer-left':
            this.status = `对方已离开：${message.reason}`;
            break;
          case 'expired':
            this.roomId = '';
            this.status = '数字已过期';
            break;
          case 'error':
            this.status = `信令错误：${message.code}`;
            break;
          default:
            break;
        }
      },
      (message: string): void => {
        this.status = `连接失败：${message}`;
      },
      (): void => {
        this.status = '信令连接已关闭';
      }
    );
  }

  private startLearner(): void {
    if (this.serverUrl.length === 0) {
      this.status = '请先配置信令服务';
      return;
    }
    this.roomId = '';
    this.role = 'learner';
    this.status = '正在申请房间数字';
    this.signaling?.close();
    this.signaling = this.createClient();
    this.signaling.connect(this.serverUrl, 'learner');
  }

  private startTeacher(): void {
    if (this.serverUrl.length === 0) {
      this.status = '请先配置信令服务';
      return;
    }
    if (!/^\d{6}$/.test(this.joinId.trim())) {
      this.status = '请输入 6 位数字';
      return;
    }
    this.role = 'teacher';
    this.status = '正在加入家庭房间';
    this.signaling?.close();
    this.signaling = this.createClient();
    this.signaling.connect(this.serverUrl, 'teacher', this.joinId.trim());
  }

  private endSession(): void {
    this.signaling?.bye();
    this.signaling?.close();
    this.roomId = '';
    this.role = 'idle';
    this.status = '已结束';
  }

  private async toggleCapture(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    if (this.capture.isActive()) {
      await this.capture.stop();
      this.captureStatus = '录屏探针已停止';
      return;
    }
    await this.capture.start(context, (message: string) => {
      this.captureStatus = message;
    });
  }

  build() {
    Scroll() {
      Column({ space: 18 }) {
        Text('pointa')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1917')
        Text('HarmonyOS feasibility client')
          .fontSize(15)
          .fontColor('#6B675F')
        Text(this.status)
          .fontSize(15)
          .fontColor('#0E6B58')
          .width('100%')
          .padding(14)
          .backgroundColor('#EDF7F3')
          .borderRadius(12)

        if (this.serverConfigured) {
          Text('官方连接服务已配置')
            .fontSize(14)
            .fontColor('#6B675F')
            .width('100%')
            .padding(12)
            .backgroundColor('#EFEAE2')
            .borderRadius(10)
        } else {
          TextInput({ text: this.serverUrl, placeholder: 'wss://signal.example.com' })
            .onChange((value: string) => {
              this.serverUrl = value.trim();
            })
        }

        Divider()

        Text('我不会')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
        Text('生成一个 6 位数字，等待家人加入')
          .fontSize(14)
          .fontColor('#6B675F')
        Button('生成房间数字')
          .width('100%')
          .backgroundColor('#0E6B58')
          .fontColor(Color.White)
          .onClick(() => {
            this.startLearner();
          })
        if (this.roomId.length > 0) {
          Text(this.roomId)
            .fontSize(42)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF4D2E')
            .letterSpacing(8)
        }

        Divider()

        Text('我来教')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
        TextInput({ text: this.joinId, placeholder: '输入家人的 6 位数字' })
          .type(InputType.Number)
          .maxLength(6)
          .onChange((value: string) => {
            this.joinId = value;
          })
        Button('加入房间')
          .width('100%')
          .backgroundColor('#FF4D2E')
          .fontColor(Color.White)
          .onClick(() => {
            this.startTeacher();
          })

        Divider()

        Text('录屏验证')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
        Text('仅验证系统录屏授权和设备行为，不发送屏幕内容')
          .fontSize(14)
          .fontColor('#6B675F')
        Text(this.captureStatus)
          .fontSize(14)
          .fontColor('#6B675F')
        Button(this.capture.isActive() ? '停止录屏探针' : '启动录屏探针')
          .width('100%')
          .backgroundColor('#1A1917')
          .fontColor(Color.White)
          .onClick(() => {
            this.toggleCapture();
          })

        Button('结束当前连接')
          .width('100%')
          .backgroundColor('#EFEAE2')
          .fontColor('#1A1917')
          .onClick(() => {
            this.endSession();
          })

        Text('WebRTC 媒体链路尚未接入。当前版本只验证信令、房间流程、系统录屏授权和本地录制。')
          .fontSize(13)
          .fontColor('#8A857C')
          .width('100%')

        Divider()

        Text('指点镜实验')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
        Text('在共享画面副本里圈出目标，不覆盖学习者的真实屏幕')
          .fontSize(14)
          .fontColor('#6B675F')
        Button(this.pointerLensVisible ? '收起指点镜' : '打开指点镜')
          .width('100%')
          .backgroundColor('#E94F2C')
          .fontColor(Color.White)
          .onClick(() => {
            this.pointerLensVisible = !this.pointerLensVisible;
          })
        if (this.pointerLensVisible) {
          PointerLensPanel()
        }

        Divider()

        Text('WebRTC 三端互操作')
          .fontSize(22)
          .fontWeight(FontWeight.Medium)
        Text('使用鸿蒙系统 WebRTC 引擎共享屏幕、语音和标点 DataChannel')
          .fontSize(14)
          .fontColor('#6B675F')
        Button(this.webRTCSessionVisible ? '收起 WebRTC 会话' : '打开 WebRTC 会话')
          .width('100%')
          .backgroundColor('#17695A')
          .fontColor(Color.White)
          .enabled(this.serverUrl.length > 0)
          .onClick(() => {
            this.webRTCSessionVisible = !this.webRTCSessionVisible;
          })
        if (this.webRTCSessionVisible) {
          WebRTCSessionView({ serverUrl: this.serverUrl })
        }

        Button('指点一下怎么用的')
          .width('100%')
          .backgroundColor('#FFFFFF')
          .fontColor('#1A1917')
          .border({ width: 1, color: '#E6E1D6' })
          .onClick(() => {
            router.pushUrl({ url: 'pages/Help' });
          })
      }
      .width('100%')
      .padding(24)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FBF9F4')
  }
}
