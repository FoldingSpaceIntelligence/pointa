# Android 客户端

状态：**M2 骨架 + M3 采集/悬浮层 + M4 局域网 WebRTC + M5 TURN/一键/Release 已实现**。
M4 双机音视频与 M5 公网实测需要真实设备；本机 Agent 模拟器 adb 未授权。

## 已有

- 首页直接拉起 Android 整屏共享；进入房间后再请求麦克风和通知
- 悬浮窗是强制权限；未开启时显示 4 个连续画面组成的操作引导，开启后才启动采集
- 她的 6 位房间号（系统共享授权后由服务端分配）/ 他的 6 位数字键盘
- 她的手机：前台 `mediaProjection` 服务 + `ScreenCapturerAndroid` 整屏采集 + 跨 App 悬浮批注层 + 麦克风
- 他的手机：`SurfaceViewRenderer` 看她的屏幕 + 麦克风 + `DrawingView` 画/点 → DataChannel
- 她的悬浮层收到老师笔迹，3 秒淡出
- WebSocket 6 位数字配对（`../server`）；WebRTC P2P；`/ice` 自动拉 STUN/TURN
- 双向语音（外放 + AEC）
- 信令断开不影响媒体：已连接后 WS 断只提示「信号弱，画面继续」，视频/批注继续（`screenshots/17-*`、`18-*`：实测信令服务被杀后画面、圈都还在）
- **一键流程**：点「我不会」→ Android 整屏共享确认 → 房间页 → 麦克风/通知 → 悬浮窗引导（如需要）→ 房间号
- debug 通知「测试批注」仍可单独验证悬浮层；release 不包含

## 技术栈

- Gradle 9.3.1 / AGP 8.13.1 / Kotlin 2.1.20 / JDK 17
- `compileSdk 35`、`minSdk 26`、`targetSdk 35`（已处理 edge-to-edge insets）
- `io.getstream:stream-webrtc-android:1.3.10` + OkHttp 4.12
- XML + 平台 View；不引入 Compose
- STUN/TURN：从信令服务 `/ice` 拉取，缓存进程内

## 前置

1. Mac 跑信令：`cd ../server && npm start`（监听 `0.0.0.0:8080`，保持运行）
2. 本地构建默认空：首次启动在品牌底部面板填写服务器地址；也可长按 logo 修改。官方发布包会从 GitHub Actions Secret 解码默认 WSS 地址
   （实测填 `ws://10.0.2.2:8080` 后直接连上，见 `screenshots/19-*`、`20-*`）
3. 两台安卓手机与 Mac 同一 WiFi；macOS 防火墙允许 node 的 8080 入站
4. 同一 APK 装到两台手机

## 构建

```bash
cd android
# 新建 local.properties（已被 gitignore）
# sdk.dir=/Users/<you>/Library/Android/sdk

# 本地/自建调试版：默认服务器为空，首启让用户填
./gradlew assembleDomesticRelease

# 官方发布版：只从 CI Secret 注入默认地址，构建时编码（不写入源码）
export POINTAT_SERVER_URL='wss://<你的信令域名>'
./gradlew assembleDomesticRelease

# app/build/outputs/apk/domestic/release/app-domestic-release.apk
```

`POINTAT_SERVER_URL` 默认空，且注入值必须使用 `wss://`。不要把真实地址写入 Gradle 文件、`local.properties` 或公开 CI 配置；编码后的值仍不是安全边界。

- 本仓库自带一份 debug keystore；release keystore 只在本地生成，不提交。
- 正式发布请生成自己的 keystore（见 `docs/DEPLOY.md`）。
- **从 debug 换 release 要先卸载旧 App**（签名不同）。

## M4 双机联调（同一 WiFi）

1. **她的手机**：打开 →「我不会」→ Android 整屏确认 → 进入房间 → 允许麦克风/通知 → 如果悬浮窗未开启，按动画引导到系统设置开启 → 返回后自动生成房间号。
2. **你的手机**：打开 →「我来教」→ 输入数字 → 通话页。
3. 看到她的屏幕、听到她的声音；拖动 = 画、轻点 = 点，她屏幕上出现笔迹，3 秒消失；你说话她能听到。
4. 她可以切到任意 App；结束用她的胶囊或你的挂断。

> 单独验证悬浮层：她共享后下拉通知 →「测试批注」（仅 debug 包）。

## 公网（M5）

1. 按 [`docs/DEPLOY.md`](../docs/DEPLOY.md) 部署 VPS + Caddy(wss) + coturn。
2. 官方包从 `POINTAT_SERVER_URL` Secret 注入并编码 `wss://`；本地自建版首启弹窗填，或长按 logo 改。
3. `./gradlew assembleDomesticRelease`，两台手机安装同包。
4. 一台用 4G、一台家里 WiFi 验证；看 coturn 日志有 relay 分配。

### targetSdk 35 / edge-to-edge

targetSdk 已升到 35；`Ui.creamBars` 在 Android 15+ 用 insets 给内容加 padding（状态栏/导航栏不遮内容），通话页用沉浸式。双模拟器 API 36 验证：首页、她、通话页布局正常（`screenshots/22-*` ~ `25-*`）。

## 模拟器与真机端到端验证（Release v0.9.8）

2026-12-08，一台 API 36 模拟器，同一个 App 先后当 learner/teacher，跑通：

| 步骤 | 结果 |
|---|---|
| 我不会 → 系统整屏授权 → 房间权限/悬浮窗引导 | 悬浮窗开启前不生成房间号；开启后分配 `131931` |
| 我来教 → 输 760686 | 通话页「已连接」；服务端日志 `registered 760686` / `paired 760686` |
| 老师画一条线 → 按 Home | 桌面（任意 App）上出现红线 + 胶囊「家人正在帮你 · 结束」，3 秒消失 |

截图在 [`screenshots/`](screenshots/)：

- `03-fullscreen-consent.png`：只有整屏，没有「单个应用」
- 悬浮胶囊固定在状态栏下方、顶部居中，显示「共享中 · 结束」
- `08-overlay-over-launcher.png`：老师笔迹经 DataChannel 落到她**桌面**上
- `06-call-connected.png` / `07-teacher-draw.png`：老师端「已连接」和画线

### 不同宽高比的「指得准」

- 远端画面按原始比例居中、两侧/上下留黑边（不再 FILL 裁切）
- `DrawingView` 与视频内容区同尺寸，坐标按内容区归一化
- 老师 1080x1920 / 她 1080x2400 验证：老师在 ID 下方画线，她屏幕上同一条线也在 ID 下方（`screenshots/15-*`、`16-*`）

### 双模拟器 + TURN 验证

2026-12-08，两台模拟器各自在 NAT 后、host candidates 不通；服务端 `/ice` 指向本机 coturn，媒体实际走 TURN 中继（coturn 日志有 relay usage）。

- 老师在第二台看到第一台的真实屏幕（ID 页 `215 093`、Settings）
- 老师画线 → 第一台屏幕出现红线 + 胶囊，3 秒消失
- 服务端日志：`registered 215093` / `paired 215093`
- 截图：`screenshots/10-*` ~ `14-*`

> **已知限制**：Settings / 权限页等带 `HIDE_OVERLAY_WINDOWS` 的界面会隐藏悬浮窗；老师仍能看屏/说话，但圈点不显示（见 `13-*`）。微信/桌面正常。要覆盖 Settings 只能上无障碍悬浮层，与当前「不申请无障碍」冲突。

模拟器上的两个已知问题（真机为准）：

- **远端视频花屏/只显示顶部**：`SurfaceView` + BLAST 尺寸错配（`rejecting buffer: active_size=324x720 ... buffer 1080x2400`）；视频帧、解码、音频轨都在跑，真机需复验。
- **模拟器无实际声音**：两路 `AudioRecord` 已启动，双向语音需真机听。

## 已知限制

- 官方公网服务已经验证；发布 APK 使用官方默认地址，自建用户仍可在 App 内切换自己的信令服务
- 无断线重连；6 位数字单次、10 分钟过期
- 他的视频 `SCALE_ASPECT_FILL`，画面可能轻微裁切
- targetSdk 35；已处理 edge-to-edge insets
- release APK 测试签名，仅测试
- 本机模拟器运行时验证受限；真机为准
