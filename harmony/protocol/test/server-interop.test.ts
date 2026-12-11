import { expect, test } from 'bun:test';
// @ts-expect-error JavaScript server module has no bundled declaration file.
import { createSignalServer } from '../../../server/src/server.js';
import {
  createJoinMessage,
  createRegisterMessage,
  createSignalMessage,
  parseServerMessage
} from '../../entry/src/main/ets/protocol/messages';

type ParsedServerMessage = ReturnType<typeof parseServerMessage>;
type Predicate = (message: ParsedServerMessage) => boolean;

function sleep(milliseconds: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, milliseconds));
}

class TestSocket {
  private socket: WebSocket;
  private queue: ParsedServerMessage[] = [];
  private waiters: Array<{
    predicate: Predicate;
    resolve: (message: ParsedServerMessage) => void;
    reject: (error: Error) => void;
    timer: ReturnType<typeof setTimeout>;
  }> = [];

  private constructor(socket: WebSocket) {
    this.socket = socket;
    socket.addEventListener('message', (event) => {
      const message = parseServerMessage(String(event.data));
      const index = this.waiters.findIndex(waiter => waiter.predicate(message));
      if (index >= 0) {
        const waiter = this.waiters.splice(index, 1)[0];
        clearTimeout(waiter.timer);
        waiter.resolve(message);
        return;
      }
      this.queue.push(message);
    });
  }

  static async connect(url: string): Promise<TestSocket> {
    const socket = new WebSocket(url);
    const client = new TestSocket(socket);
    await new Promise<void>((resolve, reject) => {
      socket.addEventListener('open', () => resolve(), { once: true });
      socket.addEventListener('error', () => reject(new Error('socket failed to open')), {
        once: true
      });
    });
    return client;
  }

  next(predicate: Predicate = () => true): Promise<ParsedServerMessage> {
    const index = this.queue.findIndex(predicate);
    if (index >= 0) {
      return Promise.resolve(this.queue.splice(index, 1)[0]);
    }
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        const waiterIndex = this.waiters.findIndex(waiter => waiter.timer === timer);
        if (waiterIndex >= 0) {
          this.waiters.splice(waiterIndex, 1);
        }
        reject(new Error('timed out waiting for signaling message'));
      }, 2000);
      this.waiters.push({ predicate, resolve, reject, timer });
    });
  }

  send(message: object): void {
    this.socket.send(JSON.stringify(message));
  }

  async close(): Promise<void> {
    if (this.socket.readyState === WebSocket.CLOSED) {
      return;
    }
    const closed = new Promise<void>((resolve) => {
      this.socket.addEventListener('close', () => resolve(), { once: true });
      this.socket.close();
    });
    await Promise.race([closed, sleep(250)]);
  }
}

test('HarmonyOS protocol interoperates with the reference signaling server', async () => {
  const server = createSignalServer({ port: 0, host: '127.0.0.1', log: () => {} });
  await server.listen();
  const address = server.httpServer.address();
  if (address === null || typeof address === 'string') {
    throw new Error('reference server did not expose a TCP port');
  }

  const url = `ws://127.0.0.1:${address.port}`;
  const learner = await TestSocket.connect(url);
  const teacher = await TestSocket.connect(url);

  try {
    expect((await learner.next()).type).toBe('hello');
    expect((await teacher.next()).type).toBe('hello');

    learner.send(createRegisterMessage());
    const registered = await learner.next(message => message.type === 'registered');
    if (registered.type !== 'registered') {
      throw new Error('expected registered message');
    }
    expect(registered.id).toMatch(/^\d{6}$/);

    teacher.send(createJoinMessage(registered.id));
    const learnerPaired = await learner.next(message => message.type === 'paired');
    const teacherPaired = await teacher.next(message => message.type === 'paired');
    expect(learnerPaired).toMatchObject({ type: 'paired', role: 'learner', id: registered.id });
    expect(teacherPaired).toMatchObject({ type: 'paired', role: 'teacher', id: registered.id });

    const offer = { kind: 'offer', sdp: 'v=0\r\n' };
    teacher.send(createSignalMessage(offer));
    const forwarded = await learner.next(message => message.type === 'signal');
    expect(forwarded).toEqual({
      type: 'signal',
      data: offer
    });
  } finally {
    await learner.close();
    await teacher.close();
    await Promise.race([server.close(), sleep(1000)]);
  }
});
