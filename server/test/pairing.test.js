import test from "node:test";
import assert from "node:assert/strict";
import { createSignalServer } from "../src/server.js";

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
          const timer = setTimeout(() => rej(new Error("timeout waiting for ws message")), timeoutMs);
          waiters.push(msg => {
            clearTimeout(timer);
            res(msg);
          });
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

test("connect/disconnect logs omit client IP while room pairing logs remain", async () => {
  const logs = [];
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: message => logs.push(String(message)) });
  await app.listen();
  const port = app.httpServer.address().port;
  const base = `ws://127.0.0.1:${port}`;

  const learner = await openClient(base);
  let teacher;
  try {
    assert.equal((await learner.next()).type, "hello");
    learner.send({ type: "register" });
    const reg = await learner.next();
    assert.match(reg.id, /^\d{6}$/);

    teacher = await openClient(base);
    assert.equal((await teacher.next()).type, "hello");
    teacher.send({ type: "join", id: reg.id });
    assert.equal((await learner.next()).type, "paired");
    assert.equal((await teacher.next()).type, "paired");

    teacher.close();
    await new Promise(resolve => setTimeout(resolve, 100));
    teacher = null;

    assert.ok(logs.some(line => /^\[signal\] connect \(clients=\d+\)$/.test(line)), "connect log with count only missing");
    assert.ok(logs.some(line => /^\[signal\] disconnect \(clients=\d+\)$/.test(line)), "disconnect log with count only missing");
    assert.ok(logs.includes(`[signal] registered ${reg.id} (waiting=1)`), "registration log missing");
    assert.ok(logs.includes(`[signal] paired ${reg.id}`), "pairing log missing");

    // No client address may reach the log sink (IPv4, IPv6 or IPv4-mapped IPv6).
    for (const line of logs) {
      assert.doesNotMatch(line, /127\.0\.0\.1|::1|::ffff:/, `client IP leaked in log: ${line}`);
    }
  } finally {
    learner.close();
    teacher?.close();
    await app.close();
  }
});

test("per-IP join rate limiting still works after removing IP from connection logs", async () => {
  const app = createSignalServer({ port: 0, host: "127.0.0.1", log: () => {} });
  await app.listen();
  const port = app.httpServer.address().port;
  const client = await openClient(`ws://127.0.0.1:${port}`);

  try {
    assert.equal((await client.next()).type, "hello");
    for (let attempt = 0; attempt < 10; attempt += 1) {
      client.send({ type: "join", id: "000000" });
      const response = await client.next();
      assert.deepEqual([response.type, response.code], ["error", "not_found"]);
    }
    client.send({ type: "join", id: "000000" });
    const limited = await client.next();
    assert.deepEqual([limited.type, limited.code], ["error", "rate_limited"]);
  } finally {
    client.close();
    await app.close();
  }
});
