# 协议

两层：**WebSocket 信令**（配对 + SDP/ICE）与 **WebRTC P2P**（屏幕、语音、批注）。

服务端不解析 SDP/ICE，只原样转发；不接触屏幕内容。

## 1. WebSocket 信令

- 地址：`ws://<host>:8080`（生产用 `wss://`，前面套 Caddy/Nginx TLS）
- 编码：UTF-8 JSON，一帧一条消息
- 连接后服务端先发 `hello`

### 1.1 消息总览

| type | 方向 | 说明 |
|---|---|---|
| `hello` | S→C | 连接建立 |
| `register` | C→S | 她开始等待，申请 6 位数字 |
| `registered` | S→C | 返回 6 位数字 + 过期时间 |
| `join` | C→S | 他输入数字 |
| `paired` | S→C | 配对成功，带角色 |
| `signal` | C↔S | SDP / ICE，原样转发 |
| `bye` | C→S | 主动结束 |
| `peer-left` | S→C | 对端离开 |
| `expired` | S→C | 6 位数字过期 |
| `error` | S→C | 明确错误 |
| `ping` / `pong` | C↔S | 应用层心跳（可选） |

### 1.2 连接

```json
{ "type": "hello", "service": "point-at-signal", "protocol": 1 }
```

### 1.3 她：申请数字

客户端：

```json
{ "type": "register" }
```

短暂断线后可以用同一个数字恢复：

```json
{ "type": "register", "id": "482913" }
```

服务端：

```json
{ "type": "registered", "id": "482913", "expiresIn": 600000, "protocol": 1 }
```

- `id`：6 位数字，单次有效，10 分钟过期。
- 同一连接重新 `register` 会替换旧数字。
- 带 `id` 的 `register` 只恢复尚未过期、尚未配对的等待房间；数字不变。
- 学习端暂时断线时，教师可以提交该数字并等待学习端恢复；恢复后双方正常配对。

### 1.4 他：输入数字

客户端：

```json
{ "type": "join", "id": "482913" }
```

成功时两端各收到：

```json
{ "type": "paired", "role": "learner", "id": "482913" }
{ "type": "paired", "role": "teacher", "id": "482913" }
```

失败：

```json
{ "type": "error", "code": "not_found" }
```

错误码：

| code | 含义 |
|---|---|
| `bad_json` | 不是合法 JSON |
| `bad_message` | 没有 `type` |
| `bad_id` | 不是 6 位数字 |
| `not_found` | 数字不存在 / 已过期 / 已被使用 |
| `already_paired` | 当前连接已在会话中 |
| `rate_limited` | 尝试太频繁（每 IP 每分钟 10 次） |
| `not_in_session` | 未配对就发 signal |
| `bad_signal` | signal 缺 `data` |
| `unknown_type` | 未知消息类型 |

### 1.5 SDP / ICE

```json
{ "type": "signal", "data": { "kind": "offer", "sdp": "v=0..." } }
{ "type": "signal", "data": { "kind": "answer", "sdp": "v=0..." } }
{ "type": "signal", "data": { "kind": "candidate", "candidate": { "...": "..." } } }
```

服务端把 `data` 原样转发给对端。双方约定：

- **她（learner）是 offerer**：屏幕视频 + 她的麦克风，创建 DataChannel `annotations`。
- **他（teacher）是 answerer**：加入自己的麦克风，接收视频，监听 DataChannel。
- 音频是双向的；视频只传她的屏幕。
- DataChannel：ordered + reliable，名 `annotations`。

### 1.6 结束 / 异常

```json
{ "type": "bye" }
{ "type": "peer-left", "reason": "bye" }
{ "type": "peer-left", "reason": "disconnected" }
{ "type": "expired", "id": "482913" }
```

- `bye`：主动结束，服务端通知对端 `peer-left`，并解除会话。
- 已配对连接断开：服务端自动通知对端 `peer-left`。
- 等待中的学习端短暂断线：数字保留到原过期时间，可用 `register` + `id` 恢复。
- 已建立 WebRTC 媒体后断线：关闭旧 PeerConnection，重新完成配对和媒体协商。

## 2. HTTP

### `GET /health`

```json
{ "ok": true, "service": "point-at-signal", "protocol": 1, "waiting": 0, "sessions": 0, "uptime": 12 }
```

### `GET /ice`

```json
{
  "iceServers": [
    { "urls": ["stun:stun.l.google.com:19302"] },
    { "urls": ["turn:turn.example.com:3478"], "username": "u", "credential": "p" }
  ]
}
```

客户端在建连前拉一次，作为 `RTCPeerConnection` 的 ICE 配置。国内建议自建 TURN，不用 Google STUN。

## 3. 批注（DataChannel，P2P）

不走服务端，直接走 WebRTC DataChannel。坐标是**归一化屏幕坐标** `[0,1]`：
`x = 像素 x / 屏幕宽`，`y = 像素 y / 屏幕高`。

### 画一笔

```json
{
  "type": "stroke",
  "id": "s-1720000000-1",
  "points": [[0.12, 0.42], [0.13, 0.43], [0.15, 0.44]],
  "width": 7,
  "ttl": 3000
}
```

- 笔迹可增量追加：同一 `id` 后续可再发 `points` 追加。
- `ttl` 由两端本地计时；默认 3000ms；从最后一个点到达开始淡出。
- 淡出：最后 650ms 线性透明，然后移除。

### 点一下

```json
{ "type": "point", "id": "p-1720000000-1", "x": 0.51, "y": 0.32, "ttl": 3000 }
```

- 一个脉冲光圈，3 秒消失。
- 点不是远程控制：她仍自己点。

### 清空

```json
{ "type": "clear" }
```

（V1 不需要；3 秒 TTL 会自然清空。保留给调试。）

## 4. 安全边界

- 6 位数字随机、单次、10 分钟过期；同一 IP 限制尝试次数。
- 信令服务只中转 SDP/ICE，不存屏幕内容。
- 媒体是 DTLS-SRTP 加密的 WebRTC；打洞失败时 TURN 也只转发加密包。
- 服务端不落盘、不录像、不截图。
- 她端始终有系统录屏指示 + App 内「家人正在帮你 · 结束」浮层；随时可结束。
- 不申请无障碍服务，不做远程点击/输入。
