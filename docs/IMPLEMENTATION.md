# 指点一下 · 实现计划

> 目标：两台 Android 手机、一个 APK、两个角色；打开只有两个大按钮；能看屏、说话、画圈、点一下；3 秒消失。
> 约束：只指不控；没有账号/设置/设备列表；首版只 Android。

> 说明：下文是 Android 首发阶段的实现记录。三平台边界、iOS 双版本、
> HarmonyOS 和市场版本以 [`PLATFORMS.md`](PLATFORMS.md) 为准。

## 1. 架构

```
┌─────────────────────┐                         ┌─────────────────────┐
│  她的 Android        │                         │  你的 Android        │
│                     │                         │                     │
│  MediaProjection ───┼── H.264 硬编 ──┐        │  SurfaceView 渲染 ←──┤
│  麦克风 ─────────────┼── 音频 ───────┼── P2P ─┼── 扬声器             │
│  悬浮批注层 ←────────┼── DataChannel ┴───────┼── 画布/手势           │
│                     │                         │                     │
└─────────┬───────────┘                         └──────────┬──────────┘
          │  WebSocket（配对 + SDP/ICE）                     │
          └──────────────────────┬─────────────────────────┘
                                 ▼
                    ┌────────────────────────┐
                    │  信令服务（Node + ws）  │
                    │  6 位数字 / 转发 / 心跳  │
                    └────────────────────────┘
                                 │
                          TURN（可选，跨 NAT）
```

- **信令**：WebSocket，JSON。服务端只配对、转发 SDP/ICE，不碰媒体。
- **媒体**：WebRTC P2P（优先），失败走 TURN。
- **批注**：WebRTC DataChannel，JSON；坐标归一化 `[0,1]`；3 秒 TTL。
- **语音**：WebRTC 音频轨；她端强制外放 + AEC。
- **没有**：账号、数据库、后台管理、录像、云端存储。

## 2. 服务端（M1，已完成）

`server/src/server.js`：

| 能力 | 实现 |
|---|---|
| 6 位数字 | 随机、单次、10 分钟过期 |
| 配对 | 她的 `register` ↔ 他的 `join` |
| SDP/ICE | 原样转发给对端 |
| 心跳 | WS ping/pong 20s |
| 限流 | 每 IP 每分钟最多 10 次 join |
| STUN/TURN | `GET /ice` 返回 `ICE_URLS` + 可选 `TURN_*` |
| 健康检查 | `GET /health` |

协议细节见 [`PROTOCOL.md`](PROTOCOL.md)。测试：`cd server && npm test`。

部署：

```bash
cd infra
docker compose up -d --build
# 或者只跑 server：cd server && npm start
```

跨 NAT 需要 TURN。最小做法：一台有公网 IP 的香港/海外轻量服务器，跑 `server` + `coturn`；把 `TURN_URL/TURN_USERNAME/TURN_CREDENTIAL` 配进环境变量。国内不要依赖 `stun.l.google.com`（可能不可达），用自有 TURN 更稳。

## 3. Android 客户端（M2 起）

### 3.1 工程

- Kotlin，`minSdk 26`（`TYPE_APPLICATION_OVERLAY` 从 26 开始），`compileSdk 36`，`targetSdk 36`（已处理 edge-to-edge insets）。
- 实际构建：Gradle 9.3.1 + AGP 8.13.1 + Kotlin 2.1.20，XML + 平台 View。
- 单 `app` 模块；两个 Activity / 一个 Activity 多状态都可以，但页面只允许两个。
- 不引入账号 SDK、推送、统计。
- 依赖（M4 已引入）：
  - WebRTC：`io.getstream:stream-webrtc-android:1.3.10`。
  - WebSocket：`com.squareup.okhttp3:okhttp:4.12.0`。
  - UI：优先用系统 View / 自定义 View；不引入重型 UI 框架。原型里的视觉用 drawable + 字体 + 颜色还原。

### 3.2 包结构

```
app/src/main/java/.../
  ui/
    HomeActivity.kt          # 两个大按钮
    LearnerIdActivity.kt     # 6 位数字 + 复制 + 等待
    KeypadActivity.kt        # 输入数字 + 自动连接
    CallActivity.kt          # 看屏 + 画布 + 语音/挂断
  signal/
    SignalClient.kt          # OkHttp WebSocket + 协议
  rtc/
    RtcClient.kt             # PeerConnection、音视频轨、DataChannel
    ScreenCapturer.kt        # MediaProjection → WebRTC
  overlay/
    AnnotationOverlay.kt     # TYPE_APPLICATION_OVERLAY + Canvas
    OverlayService.kt        # 悬浮胶囊 + 批注层
  call/
    CallService.kt           # 前台服务：采集 + RTC + 音频
  model/
    Stroke.kt / Point.kt     # 归一化坐标 + TTL
```

### 3.3 她的流程

1. 首页点「我不会」，Android 立即显示整屏共享确认。**只请求整个屏幕**：Android 14+ 用 `MediaProjectionConfig.createConfigForDefaultDisplay()`，不出现「单个应用」选项。
2. 批准后进入房间页；在房间页请求麦克风和通知。
3. 检查悬浮窗权限。未开启时显示不可跳过的底部抽屉，用 4 个连续画面说明“打开设置 → 找到指点一下 → 打开开关 → 返回继续”。
4. 悬浮窗开启前不启动屏幕采集、不生成房间号。
5. 权限齐全后启动前台服务（`foregroundServiceType="mediaProjection"`）。
6. 信令服务分配 6 位房间号；大字号显示 + 复制。
7. 她切到要操作的 App；悬浮胶囊常驻；批注层全屏、不挡触摸。
8. 收到 DataChannel 的 stroke/point，画出来，3 秒淡出。

关键点：

- `MediaProjection` 每次会话都要系统授权，不能跳过。
- 悬浮窗权限每个 ROM 路径不同，需要给小米/OPPO/vivo/荣耀做引导。
- 银行/政务 App 的 `FLAG_SECURE` 会黑屏；属于预期行为。
- 被系统判为「覆盖层」的批注层要 `FLAG_NOT_TOUCHABLE`，否则她点不动下面的按钮。
- 她屏幕上的批注可能被再次采集（回显），本机渲染在上层，基本不可见；真机验证即可。

### 3.4 他的流程

1. 首页点「我来教」。
2. 6 位数字键盘，输满自动连接。
3. 通话页：全屏 SurfaceView 渲染她的屏幕；底部只有麦克风、挂断。
4. 手势：拖动 >3px 画线；轻点出脉冲点；3 秒淡出。
5. 批注走 DataChannel；本地立即渲染，远端延迟 ≈ 网络 RTT。

关键点：

- 视频用 `SurfaceView`（不是 TextureView），减少一次合成。
- 画布与视频用同一套归一化坐标；扣掉 `object-fit: contain` 的黑边（Android 端按视频内容矩形换算）。
- 旋转时按新视频尺寸重算；笔迹 TTL 3 秒，足够容忍一次旋转。
- 保持屏幕常亮；通话期间不锁屏。

## 4. 性能目标

| 指标 | 目标 |
|---|---|
| 分辨率 / 帧率 | 长边 1920px / 24fps，保持屏幕文字可读 |
| 码率 | 最高 6 Mbps，分辨率优先，弱网降低帧率 |
| 端到端延迟 | P50 <150ms，P95 <300ms |
| 批注远端追加 | <100ms 视觉延迟 |
| 重连 | 断网恢复 <5s |
| APK | <35MB（libwebrtc 约 20MB） |

调优点：

- 硬件编解码（MediaCodec / 硬解 Surface）。
- 屏幕静止时降帧降码率（省电、降温）。
- 心跳与渲染分线程；不要在主线程做逐点 React/DOM 式重绘。
- 指针移动按帧合并（`requestAnimationFrame` 或 16ms 节流），不要每个 move 都发。
- 批注 TTL 由两端本地计时，不依赖服务器。

## 5. 验收（每个里程碑）

### M2 Android 骨架

- 一个 APK，首页两个大按钮。
- 她的分支：权限清单 + 6 位数字 + 复制。
- 他的分支：6 位数字键盘 + 输满自动连接 + 通话页占位。
- 通话页用本地假数据演示：画/点 + 3 秒淡出。
- 能编译、能安装、能打开；不要求联网。

### M3 采集 + 悬浮批注

- 共享服务启动；悬浮批注在微信/设置/桌面等任意 App 上显示；3 秒淡出。
- 批注层不挡触摸；顶部居中胶囊可随时结束。
- M4 起屏幕视频由 WebRTC `ScreenCapturerAndroid` 采集，替换 M3 的 ImageReader。

### M4 音视频 + 批注

- 局域网 P2P：屏幕 + 双向语音 + 画/点。
- 端到端延迟达到目标。
- 断线 5 秒内恢复。

### M5 公网 / 可安装

- TURN 兜底；4G 可用。
- 一键流程：打开 → 点按钮 → 允许 → 连上。
- 妈妈能独立完成「打开 → 点绿按钮 → 允许」。
- GitHub Release 发 APK + 自托管 docker-compose。

## 6. 风险清单

| 风险 | 处理 |
|---|---|
| Android 14 每次录屏授权 | 用大字引导 + MediaProjectionConfig 整屏；接受系统限制 |
| 国产 ROM 悬浮窗/后台限制 | 首次安装向导 + 品牌清单（小米/OPPO/vivo/荣耀/华为） |
| 银行 App 黑屏 | 预期行为，文档说明 |
| 跨 NAT 打洞失败 | 自建 coturn；国内不用 Google STUN |
| 低端机性能/发热 | 720p、15fps、静止降帧；硬编硬解 |
| 隐私/合规 | 不落盘、不录像、P2P 加密；明确告知；只指不控 |
| iOS | 早期首版不支持跨 App 悬浮批注；后有原生原型（见 ios/README.md），仍在真机验证、尚未上架 |

## 7. 进度与下一步

- **M2 已完成（可编译）**：`android/` 已出 APK，包含首页两个大按钮、她的权限清单/6 位数字、他的 6 位数字键盘、通话页 mock 设置页 + 本地画/点 + 3 秒淡出。
- 早期 Agent 环境曾受 adb 授权限制；后续已在模拟器完成完整流程截图，并由用户在真机确认可用。
- **M3 已实现（代码完成）**：前台 `mediaProjection` 服务 + 跨 App `TYPE_APPLICATION_OVERLAY` 批注层（3 秒淡出）+ 顶部居中胶囊；debug 通知 action「测试批注」用于验证悬浮层。M3 的 `ImageReader` 采集在 M4 已被 `ScreenCapturerAndroid` 替换。
- **M4 已实现（模拟器端到端验证通过，真机双机待验证）**：`SignalClient`（OkHttp WS）接 `server/`；老师端 `CallActivity` 用 `SurfaceViewRenderer` 看她的屏幕、麦克风、`DrawingView` 画/点 → DataChannel；她端 `ScreenCapturerAndroid` 整屏视频 + 麦克风 + DataChannel → `OverlayCanvasView`；双向语音（外放 + AEC）。局域网 host candidates，无 TURN。
- **M4 测试**：两台安卓手机 + Mac 上的 `server/`（长按 logo 填地址，实测 `10.0.2.2` 切换后直接连上）；详见 [`../README.md`](../README.md)。
- **M4 模拟器与真机验证（2026-12-08，Release v0.9.0-v0.9.1）**：同一台 API 36 模拟器双角色跑通，server ID `760686` → 已连接 → 老师笔迹经 DataChannel 落在桌面悬浮层、3 秒消失；截图 `android/screenshots/`。用户随后在真机完成公网使用确认。模拟器仍存在 BLAST 视频尺寸错配和无实际声音，真机不受该模拟器问题影响。
- **M4/M5 双模拟器 + TURN 验证（2026-12-08）**：两台模拟器各自在 NAT 后，host candidates 不通，媒体实际经本机 coturn 中继（coturn 日志有 relay usage）；老师看到第一台真实屏幕（ID `215 093`、Settings），画线落在第一台屏幕上；截图 `android/screenshots/10-*` ~ `14-*`。
- **已知限制**：Android Settings/权限页带 `HIDE_OVERLAY_WINDOWS`，会隐藏悬浮窗；老师仍能看屏/说话，但圈点不显示。要覆盖只能上无障碍悬浮层（`TYPE_ACCESSIBILITY_OVERLAY`），与「不申请无障碍」原则冲突，待产品决策。
- **不同宽高比映射（2026-12-08）**：远端画面按原比例居中、黑边，`DrawingView` 只覆盖内容区；老师 1080x1920 / 她 1080x2400 双模拟器验证笔迹位置一致（`android/screenshots/15-*`、`16-*`）。
- **公网测试限制**：本机环境 `openrelay.metered.ca` 被 DNS 解析到 192.0.2.1（不可达），无 VPS；公网 `wss` + 公共 TURN 需部署 VPS 后按 [`DEPLOY.md`](DEPLOY.md) 实测。
- **公网一键 compose**：`infra/docker-compose.public.yml`（signal + Caddy 自动 HTTPS/wss + coturn host network）已就绪，`docker compose config` 与 Caddyfile 校验通过；需 Linux VPS + 域名。
- **信令断线韧性（已验证）**：老师端已拿到远端画面后 WS 断开不再直接结束，提示「信号弱，画面继续」；双模拟器实测杀掉信令服务后视频/批注仍继续（`android/screenshots/17-*`、`18-*`）。
- **交互/视觉 v0.8.0**：首页 tagline；她的权限页文案/主按钮「开始共享屏幕」；降低首次使用理解成本。
- **官方服务**：广州服务器 + Dokploy（signal Application + coturn Compose）+ Cloudflare DNS；官方地址来自 GitHub Actions Secret，构建时编码后写入 APK 并在运行时解码；手册 `docs/SERVER.md`。二维码入口已按用户要求移除，回归 6 位数字。
- **M5 已部署并验证**：
  - App 从信令服务 `/ice` 拉 STUN/TURN（`IceConfig`），服务端 `TURN_*` 配置已支持并有测试；公网部署见 [`DEPLOY.md`](DEPLOY.md)。
  - 一键流程：她的「我不会」→ 首页底部权限/共享确认 → Android 整屏授权 → 房间号；他的数字输完自动连。
  - 已构建签名 Release APK（v0.6.0，本地测试 keystore；正式发布换自己的 keystore）。
  - 未提供 `POINTAT_SERVER_URL` 的本地构建默认地址为空、首启填地址；官方发布构建从 Secret 读取 WSS 地址并保存编码值，客户端运行时解码。
  - 真正跨网（4G ↔ 家里 WiFi）还需要部署 VPS + 域名 + coturn 后实测。

## 8. 开放问题

- 中文品牌为「指点一下」，英文品牌为 `pointa`；协议服务标识 `point-at-signal` 保持兼容。
- 是否接受首版在设置里放一个隐藏的「诊断日志」开关（默认关闭）。
- 语音是否要单向（只她听他）还是双向；原型按双向设计。
