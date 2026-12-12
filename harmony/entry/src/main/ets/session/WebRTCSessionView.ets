import { webview } from '@kit.ArkWeb';

@Component
export struct WebRTCSessionView {
  @Prop serverUrl: string = '';
  private controller: webview.WebviewController = new webview.WebviewController();
  private pageReady: boolean = false;

  private configurePage(): void {
    if (!this.pageReady || this.serverUrl.length === 0) {
      return;
    }
    const config = JSON.stringify({ serverUrl: this.serverUrl });
    this.controller.runJavaScript(`window.pointaConfigure(${config});`).catch(() => {
      // The next page event will retry once the local page has finished loading.
    });
  }

  build() {
    Web({ src: $rawfile('webrtc-session.html'), controller: this.controller })
      .javaScriptAccess(true)
      .domStorageAccess(true)
      .width('100%')
      .height(720)
      .backgroundColor('#F7F3EA')
      .onPageEnd(() => {
        this.pageReady = true;
        this.configurePage();
      })
      .onPermissionRequest((event) => {
        event.request.grant(event.request.getAccessibleResource());
      })
      .onScreenCaptureRequest((event) => {
        this.getUIContext().showAlertDialog({
          title: '共享屏幕',
          message: '家人将看到共享画面，并使用指点镜圈出需要操作的位置。',
          primaryButton: {
            value: '取消',
            action: () => {
              event.handler.deny();
            }
          },
          secondaryButton: {
            value: '开始共享',
            action: () => {
              event.handler.grant({ captureMode: WebCaptureMode.HOME_SCREEN });
            }
          },
          cancel: () => {
            event.handler.deny();
          }
        });
      })
      .onConsole((event) => {
        console.info(`[pointa-web] ${event.message.getMessage()}`);
        return false;
      })
  }
}
