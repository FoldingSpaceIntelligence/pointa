import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { media } from '@kit.MediaKit';

export type CaptureStatus = (message: string) => void;

export class ScreenCaptureProbe {
  private recorder: media.AVScreenCaptureRecorder | undefined = undefined;
  private captureFile: fileIo.File | undefined = undefined;

  isActive(): boolean {
    return this.recorder !== undefined;
  }

  async start(context: common.UIAbilityContext, status: CaptureStatus): Promise<void> {
    if (this.recorder) {
      return;
    }

    const path = context.filesDir + '/pointa-screen-probe.mp4';
    this.captureFile = fileIo.openSync(
      path,
      fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC
    );
    this.recorder = await media.createAVScreenCaptureRecorder();
    this.recorder.on('stateChange', async (state: media.AVScreenCaptureStateCode) => {
      switch (state) {
        case media.AVScreenCaptureStateCode.SCREENCAPTURE_STATE_STARTED:
          status('录屏中：系统隐私指示应与录制同时出现');
          break;
        case media.AVScreenCaptureStateCode.SCREENCAPTURE_STATE_CANCELED:
          status('用户取消录屏授权');
          await this.stop();
          break;
        case media.AVScreenCaptureStateCode.SCREENCAPTURE_STATE_STOPPED_BY_USER:
          status('用户通过系统胶囊停止录屏');
          await this.stop();
          break;
        case media.AVScreenCaptureStateCode.SCREENCAPTURE_STATE_STOPPED_BY_CALL:
          status('来电导致录屏停止');
          await this.stop();
          break;
        case media.AVScreenCaptureStateCode.SCREENCAPTURE_STATE_INTERRUPTED_BY_OTHER:
          status('录屏被其他系统事件中断');
          await this.stop();
          break;
        default:
          break;
      }
    });
    this.recorder.on('error', (error) => {
      status(`录屏错误：${error.message}`);
    });
    await this.recorder.init({
      fd: this.captureFile.fd,
      frameWidth: 720,
      frameHeight: 1280,
      videoBitrate: 4000000,
      audioSampleRate: 48000,
      audioChannelCount: 1,
      audioBitrate: 96000,
      displayId: 0,
      preset: media.AVScreenCaptureRecordPreset.SCREEN_RECORD_PRESET_H264_AAC_MP4
    });
    await this.recorder.startRecording();
    status('正在请求系统录屏授权');
  }

  async stop(): Promise<void> {
    if (this.recorder) {
      try {
        await this.recorder.stopRecording();
      } catch (_) {
        // The system capsule may already have stopped the recorder.
      }
      try {
        await this.recorder.release();
      } catch (_) {
        // Release is best-effort after an interrupted capture.
      }
      this.recorder = undefined;
    }
    if (this.captureFile) {
      fileIo.closeSync(this.captureFile);
      this.captureFile = undefined;
    }
  }
}
