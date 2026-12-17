import test from "node:test";
import assert from "node:assert/strict";
import { createSignalServer } from "../src/server.js";

/**
 * 等待某个条件成立（轮询到条件满足或超时）。
 */
async function waitFor(predicate, timeoutMs = 2000) {
  const deadline = Date.now() + timeoutMs;
  while (!predicate()) {
    if (Date.now() >= deadline) throw new Error("timeout waiting for condition");
    await new Promise(resolve => setTimeout(resolve, 10));
  }
}

/**
 * 极简 WS 客户端：按顺序读消息，带超时。
 */
function openClient(url) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url);
    const queue = [];
    const waiters = [];

    ws.addEventListener("message", ev => {
      const msg = JSON.parse(ev.data);
      if (waiters.length) waiters.shift()(msg);
      else queue.push(msg);
    });

    ws.addEventListener("error", err => reject(err));

    ws.addEventListener("open", () => {
      resolve({
        ws,
        send: msg => ws.send(JSON.stringify(msg)),
        next: (timeoutMs = 3000) => new Promise((res, rej) => {
          if (queue.length) return res(queue.shift());
          const waiter = msg => {
            clearTimeout(timer);
            res(msg);
          };
          const timer = setTimeout(() => {
            const index = waiters.indexOf(waiter);
            if (index !== -1) waiters.splice(index, 1);
            rej(new Error("timeout waiting for ws message"));
          }, timeoutMs);
          waiters.push(waiter);
        }),
        close: () => ws.close(),
      });
    });
  });
}

test("6-digit pairing, SDP relay, bye, and errors", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  const learner = await openClient(base);
  const teacher = await openClient(base);

  try {
    assert.equal((await learner.next()).type, "hello");
    assert.equal((await teacher.next()).type, "hello");

    // 她注册，拿到 6 位数字
    learner.send({ type: "register" });
    const reg = await learner.next();
    assert.equal(reg.type, "registered");
    assert.match(reg.id, /^\d{6}$/);

    // 他输入数字，两端同时 paired
    teacher.send({ type: "join", id: reg.id });
    const learnerPaired = await learner.next();
    const teacherPaired = await teacher.next();
    assert.deepEqual(learnerPaired, { type: "paired", role: "learner", id: reg.id });
    assert.deepEqual(teacherPaired, { type: "paired", role: "teacher", id: reg.id });

    // SDP/ICE 原样转发
    const offer = { kind: "offer", sdp: "v=0\r\no=- 1 2 IN IP4 127.0.0.1\r\n" };
    teacher.send({ type: "signal", data: offer });
    assert.deepEqual(await learner.next(), { type: "signal", data: offer });

    const answer = { kind: "answer", sdp: "v=0\r\n" };
    learner.send({ type: "signal", data: answer });
    assert.deepEqual(await teacher.next(), { type: "signal", data: answer });

    // 她结束
    learner.send({ type: "bye" });
    assert.deepEqual(await teacher.next(), { type: "peer-left", reason: "bye" });

    // 乱输 ID 会得到明确的错误，而不是静默失败
    const stranger = await openClient(base);
    assert.equal((await stranger.next()).type, "hello");
    stranger.send({ type: "join", id: "000000" });
    const err = await stranger.next();
    assert.deepEqual([err.type, err.code], ["error", "not_found"]);
    stranger.close();

    // 健康检查 + ICE 配置
    const health = await (await fetch(`http://127.0.0.1:${port}/health`)).json();
    assert.equal(health.ok, true);
    assert.equal(health.sessions, 0);

    const ice = await (await fetch(`http://127.0.0.1:${port}/ice`)).json();
    assert.ok(Array.isArray(ice.iceServers));
    assert.ok(ice.iceServers.length >= 1);
  } finally {
    learner.close();
    teacher.close();
    await app.close();
  }
});

test("ice advertises TURN when TURN_* env is set", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;

  const prev = {
    ICE_URLS: process.env.ICE_URLS,
    TURN_URL: process.env.TURN_URL,
    TURN_USERNAME: process.env.TURN_USERNAME,
    TURN_CREDENTIAL: process.env.TURN_CREDENTIAL,
  };
  process.env.ICE_URLS = "stun:stun.example.com:3478";
  process.env.TURN_URL = "turn:turn.example.com:3478?transport=udp,turn:turn.example.com:3478?transport=tcp";
  process.env.TURN_USERNAME = "pointat";
  process.env.TURN_CREDENTIAL = "secret-pass";

  try {
    const ice = await (await fetch(`http://127.0.0.1:${port}/ice`)).json();
    const turn = ice.iceServers.find(s => s.urls.some(u => u.startsWith("turn:")));
    assert.ok(turn, "TURN entry missing");
    assert.equal(turn.username, "pointat");
    assert.equal(turn.credential, "secret-pass");
    assert.equal(turn.urls.length, 2);
  } finally {
    for (const [key, value] of Object.entries(prev)) {
      if (value === undefined) delete process.env[key];
      else process.env[key] = value;
    }
    await app.close();
  }
});

test("a waiting room survives a brief learner disconnect and resumes the same id", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  let learner = await openClient(base);
  let teacher;
  let resumedLearner;

  try {
    assert.equal((await learner.next()).type, "hello");
    learner.send({ type: "register" });
    const registered = await learner.next();
    const roomId = registered.id;
    assert.match(roomId, /^\d{6}$/);

    learner.close();
    learner = null;

    teacher = await openClient(base);
    assert.equal((await teacher.next()).type, "hello");
    teacher.send({ type: "join", id: roomId });

    resumedLearner = await openClient(base);
    assert.equal((await resumedLearner.next()).type, "hello");
    resumedLearner.send({ type: "register", id: roomId });

    assert.equal((await resumedLearner.next()).type, "registered");
    const learnerPaired = await resumedLearner.next();
    const teacherPaired = await teacher.next();

    assert.deepEqual(learnerPaired, { type: "paired", role: "learner", id: roomId });
    assert.deepEqual(teacherPaired, { type: "paired", role: "teacher", id: roomId });
  } finally {
    learner?.close();
    teacher?.close();
    resumedLearner?.close();
    await app.close();
  }
});

test("bye from a waiting learner clears the waiting room", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  const learner = await openClient(base);
  const teacher = await openClient(base);

  try {
    assert.equal((await learner.next()).type, "hello");
    assert.equal((await teacher.next()).type, "hello");

    learner.send({ type: "register" });
    const registered = await learner.next();
    assert.equal(registered.type, "registered");
    assert.match(registered.id, /^\d{6}$/);
    const roomId = registered.id;

    learner.send({ type: "bye" });
    assert.deepEqual(await learner.next(), { type: "bye" });
    assert.equal(app.learners.has(roomId), false);

    // 已取消的房间不能再被配对
    teacher.send({ type: "join", id: roomId });
    assert.deepEqual(await teacher.next(), { type: "error", code: "not_found" });

    // 已 bye 的学习者不应该再收到 paired
    await assert.rejects(learner.next(150), /timeout waiting for ws message/);
  } finally {
    learner.close();
    teacher.close();
    await app.close();
  }
});

test("bye from a waiting learner notifies a pending teacher", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  let learner = await openClient(base);
  let teacher;
  let resumedLearner;

  try {
    assert.equal((await learner.next()).type, "hello");
    learner.send({ type: "register" });
    const registered = await learner.next();
    const roomId = registered.id;

    // 学习者短暂断线，等待房间保留；此时到来的教师进入 pendingTeacher
    learner.close();
    learner = null;
    await waitFor(() => app.learners.get(roomId)?.ws === null);

    teacher = await openClient(base);
    assert.equal((await teacher.next()).type, "hello");
    teacher.send({ type: "join", id: roomId });
    await waitFor(() => Boolean(app.learners.get(roomId)?.pendingTeacher));

    // 模拟「学习者已重新连上、尚未 register 恢复」的瞬间：
    // register() 会立即 pair，所以这里直接设置 entry.ws 来走到带 pendingTeacher 的 bye 分支。
    resumedLearner = await openClient(base);
    assert.equal((await resumedLearner.next()).type, "hello");
    app.learners.get(roomId).ws = [...app.wss.clients].at(-1);

    resumedLearner.send({ type: "bye" });
    assert.deepEqual(await resumedLearner.next(), { type: "bye" });
    assert.deepEqual(await teacher.next(), { type: "error", code: "not_found" });
    assert.equal(app.learners.has(roomId), false);
  } finally {
    learner?.close();
    teacher?.close();
    resumedLearner?.close();
    await app.close();
  }
});

test("bye from a pending teacher clears the slot for the next teacher", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  let learner = await openClient(base);
  let teacher;
  let nextTeacher;
  let resumedLearner;

  try {
    assert.equal((await learner.next()).type, "hello");
    learner.send({ type: "register" });
    const registered = await learner.next();
    const roomId = registered.id;

    learner.close();
    learner = null;
    await waitFor(() => app.learners.get(roomId)?.ws === null);

    teacher = await openClient(base);
    assert.equal((await teacher.next()).type, "hello");
    teacher.send({ type: "join", id: roomId });
    await waitFor(() => Boolean(app.learners.get(roomId)?.pendingTeacher));
    const firstPending = app.learners.get(roomId).pendingTeacher;

    teacher.send({ type: "bye" });
    assert.deepEqual(await teacher.next(), { type: "bye" });
    assert.equal(app.learners.get(roomId)?.pendingTeacher, null);
    assert.ok(app.learners.has(roomId), "waiting room should remain for the learner");

    // 下一位教师应该能正常进入等待，而不是得到 not_found
    nextTeacher = await openClient(base);
    assert.equal((await nextTeacher.next()).type, "hello");
    nextTeacher.send({ type: "join", id: roomId });
    await waitFor(() => {
      const pending = app.learners.get(roomId)?.pendingTeacher;
      return Boolean(pending) && pending !== firstPending;
    });
    await assert.rejects(nextTeacher.next(150), /timeout waiting for ws message/);

    resumedLearner = await openClient(base);
    assert.equal((await resumedLearner.next()).type, "hello");
    resumedLearner.send({ type: "register", id: roomId });
    assert.equal((await resumedLearner.next()).type, "registered");

    assert.deepEqual(await resumedLearner.next(), { type: "paired", role: "learner", id: roomId });
    assert.deepEqual(await nextTeacher.next(), { type: "paired", role: "teacher", id: roomId });
  } finally {
    learner?.close();
    teacher?.close();
    nextTeacher?.close();
    resumedLearner?.close();
    await app.close();
  }
});
