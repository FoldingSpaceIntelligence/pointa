/**
 * 指点一下 · 配对 / 信令服务
 *
 * 只做四件事：
 *   1. 给「我不会」的手机发一个 6 位数字（单次、10 分钟有效）
 *   2. 让「我来教」的手机用这个数字配对
 *   3. 在两端之间转发 SDP / ICE（真正的音视频走 WebRTC P2P，不经过这里）
 *   4. 提供 STUN/TURN 配置 + 心跳 + 会话清理
 *
 * 没有账号、没有数据库、不落盘、不碰屏幕内容。
 */
import http from "node:http";
import { randomInt } from "node:crypto";
import { pathToFileURL } from "node:url";
import { WebSocketServer, WebSocket } from "ws";

const DEFAULT_ID_TTL_MS = 10 * 60 * 1000;
const HEARTBEAT_MS = 20 * 1000;
const RATE_WINDOW_MS = 60 * 1000;
const RATE_MAX_JOINS = 10;

function json(res, status, body) {
  const data = JSON.stringify(body);
  res.writeHead(status, {
    "content-type": "application/json; charset=utf-8",
    "content-length": Buffer.byteLength(data),
    "access-control-allow-origin": "*",
    "cache-control": "no-store",
  });
  res.end(data);
}

function iceServers() {
  const urls = (process.env.ICE_URLS || "stun:stun.l.google.com:19302")
    .split(",")
    .map(s => s.trim())
    .filter(Boolean);

  const servers = urls.length ? [{ urls }] : [];
  if (process.env.TURN_URL) {
    servers.push({
      urls: process.env.TURN_URL.split(",").map(s => s.trim()).filter(Boolean),
      username: process.env.TURN_USERNAME || "",
      credential: process.env.TURN_CREDENTIAL || "",
    });
  }
  return servers;
}

export function createSignalServer({
  port = 8080,
  host = "0.0.0.0",
  log = console.log,
  idTtlMs = DEFAULT_ID_TTL_MS,
} = {}) {
  const startedAt = Date.now();

  /** @type {Map<string, {ws: WebSocket|null, pendingTeacher: WebSocket|null, createdAt: number, timer: NodeJS.Timeout}>} */
  const learners = new Map();
  /** @type {Map<WebSocket, {peer: WebSocket, id: string, role: "learner"|"teacher"}>} */
  const sessions = new Map();
  /** @type {Map<string, number[]>} */
  const joinAttempts = new Map();

  const httpServer = http.createServer((req, res) => {
    if (req.method === "GET" && req.url === "/health") {
      return json(res, 200, {
        ok: true,
        service: "point-at-signal",
        protocol: 1,
        waiting: learners.size,
        sessions: sessions.size / 2,
        uptime: Math.round((Date.now() - startedAt) / 1000),
      });
    }
    if (req.method === "GET" && req.url === "/ice") {
      return json(res, 200, { iceServers: iceServers() });
    }
    return json(res, 404, { error: "not_found" });
  });

  const wss = new WebSocketServer({ server: httpServer, maxPayload: 256 * 1024 });

  function send(ws, message) {
    if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(message));
  }

  function clearLearner(id) {
    const entry = learners.get(id);
    if (!entry) return;
    clearTimeout(entry.timer);
    learners.delete(id);
  }

  function pair(id, learnerWs, teacherWs) {
    const entry = learners.get(id);
    if (!entry) return;
    clearTimeout(entry.timer);
    learners.delete(id);

    sessions.set(learnerWs, { peer: teacherWs, id, role: "learner" });
    sessions.set(teacherWs, { peer: learnerWs, id, role: "teacher" });

    send(learnerWs, { type: "paired", role: "learner", id });
    send(teacherWs, { type: "paired", role: "teacher", id });
    log(`[signal] paired ${id}`);
  }

  function endSession(ws, reason = "bye") {
    const entry = sessions.get(ws);
    if (!entry) return;
    const peer = entry.peer;
    sessions.delete(ws);
    sessions.delete(peer);
    if (peer && peer.readyState === WebSocket.OPEN) {
      send(peer, { type: "peer-left", reason });
    }
  }

  function leaveWaiting(ws) {
    for (const [id, entry] of learners) {
      if (entry.ws === ws) {
        clearLearner(id);
        if (entry.pendingTeacher?.readyState === WebSocket.OPEN) {
          send(entry.pendingTeacher, { type: "error", code: "not_found" });
        }
      }
      if (entry.pendingTeacher === ws) {
        entry.pendingTeacher = null;
      }
    }
  }

  function createId() {
    let id;
    do {
      id = String(randomInt(100000, 1000000));
    } while (learners.has(id));
    return id;
  }

  function register(ws, msg = {}) {
    if (sessions.has(ws)) {
      send(ws, { type: "error", code: "already_paired" });
      return;
    }

    const resumeId = String(msg.id || "").trim();
    if (resumeId) {
      const entry = learners.get(resumeId);
      if (!entry) {
        send(ws, { type: "error", code: "not_found" });
        return;
      }
      if (entry.ws && entry.ws !== ws) {
        entry.ws.close(1000, "resumed");
      }
      entry.ws = ws;
      send(ws, {
        type: "registered",
        id: resumeId,
        expiresIn: Math.max(0, idTtlMs - (Date.now() - entry.createdAt)),
        protocol: 1,
      });
      if (entry.pendingTeacher?.readyState === WebSocket.OPEN) {
        pair(resumeId, ws, entry.pendingTeacher);
      }
      return;
    }

    // 一台设备同时只保留一个等待中的 ID
    for (const [id, entry] of learners) {
      if (entry.ws === ws) clearLearner(id);
    }

    const id = createId();
    const timer = setTimeout(() => {
      const entry = learners.get(id);
      if (!entry) return;
      learners.delete(id);
      send(ws, { type: "expired", id });
      if (entry.pendingTeacher?.readyState === WebSocket.OPEN) {
        send(entry.pendingTeacher, { type: "error", code: "not_found" });
      }
      log(`[signal] id expired ${id}`);
    }, idTtlMs);
    timer.unref?.();

    learners.set(id, { ws, pendingTeacher: null, createdAt: Date.now(), timer });
    send(ws, { type: "registered", id, expiresIn: idTtlMs, protocol: 1 });
    log(`[signal] registered ${id} (waiting=${learners.size})`);
  }

  function join(ws, msg, ip) {
    if (sessions.has(ws)) {
      send(ws, { type: "error", code: "already_paired" });
      return;
    }

    const now = Date.now();
    const attempts = (joinAttempts.get(ip) || []).filter(t => now - t < RATE_WINDOW_MS);
    if (attempts.length >= RATE_MAX_JOINS) {
      send(ws, { type: "error", code: "rate_limited" });
      return;
    }
    attempts.push(now);
    joinAttempts.set(ip, attempts);

    const id = String(msg.id || "").trim();
    if (!/^\d{6}$/.test(id)) {
      send(ws, { type: "error", code: "bad_id" });
      return;
    }

    const entry = learners.get(id);
    if (!entry) {
      send(ws, { type: "error", code: "not_found" });
      return;
    }

    if (!entry.ws || entry.ws.readyState !== WebSocket.OPEN) {
      if (entry.pendingTeacher && entry.pendingTeacher !== ws) {
        send(ws, { type: "error", code: "not_found" });
        return;
      }
      entry.pendingTeacher = ws;
      return;
    }

    pair(id, entry.ws, ws);
  }

  wss.on("connection", (ws, req) => {
    ws.isAlive = true;
    const ip = req.socket.remoteAddress || "unknown";
    log(`[signal] connect ${ip} (clients=${wss.clients.size})`);

    send(ws, { type: "hello", service: "point-at-signal", protocol: 1 });

    ws.on("pong", () => { ws.isAlive = true; });

    ws.on("message", data => {
      let msg;
      try {
        msg = JSON.parse(data.toString());
      } catch {
        send(ws, { type: "error", code: "bad_json" });
        return;
      }
      if (!msg || typeof msg.type !== "string") {
        send(ws, { type: "error", code: "bad_message" });
        return;
      }

      switch (msg.type) {
        case "ping":
          send(ws, { type: "pong", t: msg.t ?? null });
          break;
        case "register":
          register(ws, msg);
          break;
        case "join":
          join(ws, msg, ip);
          break;
        case "signal": {
          const entry = sessions.get(ws);
          if (!entry) {
            send(ws, { type: "error", code: "not_in_session" });
            break;
          }
          if (msg.data == null) {
            send(ws, { type: "error", code: "bad_signal" });
            break;
          }
          send(entry.peer, { type: "signal", data: msg.data });
          break;
        }
        case "bye":
          endSession(ws, "bye");
          leaveWaiting(ws);
          send(ws, { type: "bye" });
          break;
        default:
          send(ws, { type: "error", code: "unknown_type" });
      }
    });

    ws.on("close", () => {
      for (const [id, entry] of learners) {
        if (entry.ws === ws) entry.ws = null;
        if (entry.pendingTeacher === ws) entry.pendingTeacher = null;
      }
      endSession(ws, "disconnected");
      log(`[signal] disconnect ${ip} (clients=${wss.clients.size})`);
    });

    ws.on("error", err => log(`[signal] socket error ${err.message}`));
  });

  const heartbeat = setInterval(() => {
    for (const ws of wss.clients) {
      if (ws.isAlive === false) {
        ws.terminate();
        continue;
      }
      ws.isAlive = false;
      try { ws.ping(); } catch { /* ignore */ }
    }
  }, HEARTBEAT_MS);
  heartbeat.unref?.();

  function listen() {
    return new Promise((resolve, reject) => {
      const onError = err => reject(err);
      httpServer.once("error", onError);
      httpServer.listen(port, host, () => {
        httpServer.off("error", onError);
        resolve();
      });
    });
  }

  async function close() {
    clearInterval(heartbeat);
    for (const ws of wss.clients) ws.terminate();
    await new Promise(resolve => wss.close(resolve));
    await new Promise(resolve => httpServer.close(resolve));
  }

  return { httpServer, wss, learners, sessions, listen, close, iceServers };
}

const isMain = process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href;
if (isMain) {
  const port = Number(process.env.PORT || 8080);
  const server = createSignalServer({ port });
  await server.listen();
  console.log(`[signal] listening on :${port}`);
  console.log(`[signal] ice=${JSON.stringify(server.iceServers())}`);

  const shutdown = async () => {
    console.log("[signal] shutting down");
    await server.close();
    process.exit(0);
  };
  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);
}
