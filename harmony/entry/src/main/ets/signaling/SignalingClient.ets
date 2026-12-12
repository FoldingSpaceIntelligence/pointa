import { BusinessError } from '@kit.BasicServicesKit';
import { webSocket } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  ClientMessage,
  ServerMessage,
  createByeMessage,
  createJoinMessage,
  createRegisterMessage,
  createSignalMessage,
  parseServerMessage,
  SignalData
} from '../protocol/messages';

const DOMAIN = 0x0000;
const TAG = 'PointaSignal';

export class SignalingClient {
  private socket: webSocket.WebSocket | undefined = undefined;
  private onConnected: () => void;
  private onMessage: (message: ServerMessage) => void;
  private onFailure: (message: string) => void;
  private onClosed: () => void;

  constructor(
    onConnected: () => void,
    onMessage: (message: ServerMessage) => void,
    onFailure: (message: string) => void,
    onClosed: () => void
  ) {
    this.onConnected = onConnected;
    this.onMessage = onMessage;
    this.onFailure = onFailure;
    this.onClosed = onClosed;
  }

  connect(url: string, role: 'learner' | 'teacher', roomId: string = ''): void {
    this.close();
    this.socket = webSocket.createWebSocket();
    this.socket.on('open', (error: BusinessError) => {
      if (error) {
        this.onFailure(error.message);
        return;
      }
      this.onConnected();
      if (role === 'learner') {
        this.register();
      } else {
        this.join(roomId);
      }
    });
    this.socket.on('message', (error: BusinessError, value: string | ArrayBuffer) => {
      if (error) {
        this.onFailure(error.message);
        return;
      }
      if (typeof value !== 'string') {
        this.onFailure('unexpected binary signaling message');
        return;
      }
      try {
        this.onMessage(parseServerMessage(value));
      } catch (error) {
        const message = error instanceof Error ? error.message : 'invalid server message';
        this.onFailure(message);
      }
    });
    this.socket.on('close', () => {
      this.socket = undefined;
      this.onClosed();
    });
    this.socket.on('error', (error: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'WebSocket error: %{public}s', error.message);
      this.onFailure(error.message);
    });
    this.socket.connect(url, (error: BusinessError, connected: boolean) => {
      if (error) {
        this.onFailure(error.message);
        return;
      }
      hilog.info(DOMAIN, TAG, 'connect result: %{public}s', String(connected));
    });
  }

  register(): void {
    this.send(createRegisterMessage());
  }

  join(roomId: string): void {
    this.send(createJoinMessage(roomId));
  }

  signal(data: SignalData): void {
    this.send(createSignalMessage(data));
  }

  bye(): void {
    this.send(createByeMessage());
  }

  close(): void {
    if (!this.socket) {
      return;
    }
    this.socket.close((error: BusinessError) => {
      if (error) {
        hilog.warn(DOMAIN, TAG, 'WebSocket close failed: %{public}s', error.message);
      }
    });
    this.socket = undefined;
  }

  private send(message: ClientMessage): void {
    if (!this.socket) {
      this.onFailure('signaling socket is not connected');
      return;
    }
    this.socket.send(JSON.stringify(message), (error: BusinessError) => {
      if (error) {
        this.onFailure(error.message);
      }
    });
  }
}
