# 指一下 · pointat

一个开源的 Android「远程指点」工具。

它来自一个很具体的场景：远程教妈妈操作手机时，电话里总是说不清“点哪里”，又看不到她屏幕上的反馈，最后很容易变成双方都着急。指一下想把这件事变简单：看见她的屏幕，直接说，直接指。

两台手机装同一个 App：妈妈点「我不会」，显示 6 位数字；你点「我来教」，输入数字，就能看到她的屏幕、和她说话，并在她屏幕上画圈、点一下。**所有痕迹 3 秒消失。只指，不控制。**

> 它要解决的不是“远程操控”，而是“教长辈用手机”：位置说不清、操作没反馈、一急就乱。看见她的屏幕，直接指在那一格上，就够了。

## 当前状态

| 模块 | 状态 |
|---|---|
| 交互原型（HTML） | ✅ 可打开、可操作 |
| 配对 / 信令服务（Node） | ✅ 已实现，测试通过 |
| Android 客户端 | ✅ M2 骨架 + M3 采集/悬浮层，APK 可编译 |
| 屏幕采集 + 悬浮批注 | ✅ M3 代码完成（待真机） |
| WebRTC 屏幕/语音/批注 | 🟢 M4 单机 + 双模拟器/TURN 验证通过；真机待 |
| TURN / 公网 / Release | 🟢 TURN 中继已验证；公网一键 compose 已就绪（VPS 待部署） |

打开原型：

```bash
cd prototype
python3 -m http.server 4173
# http://127.0.0.1:4173/
```

建议先看 `/?scene=call2`（已连接到「通用」二级页面，里面预置了一个圈）。

## 它长什么样

- **首页**：两个大按钮 ——「我不会」「我来教」
- **她**：授权 → 6 位数字 → 把数字发给你 → 切回要操作的 App
- **你**：输入数字 → 自动连接 → 看屏、说话、画、点
- **她的屏幕**：手画圈 / 脉冲点 + 底部「家人正在帮你 · 结束」小胶囊

原型里的「设置」页可以点：设置 → 通用 → 字体大小 → 大。右边延迟约 260ms 同步，模拟屏幕流。

## 目录

```
pointat/
  prototype/            # 交互原型（HTML/CSS/JS + 截图）
  server/               # 6 位数字配对 + WebRTC 信令（Node，依赖 ws）
  infra/                # docker-compose（信令服务 + 可选 coturn）
  android/              # Android 客户端（M2 开始）
  docs/
    IMPLEMENTATION.md   # 实现计划、架构、里程碑、验收标准
    PROTOCOL.md         # 信令协议 + 批注数据格式
  LICENSE               # MIT
```

## 快速开始（服务端）

```bash
cd server
npm install
npm test
npm start
# http://127.0.0.1:8080/health
# http://127.0.0.1:8080/ice
```

服务端只做配对和 SDP/ICE 转发，不碰屏幕内容。真正的音视频走 WebRTC P2P；打洞失败才走 TURN。

跨 NAT 需要 TURN（自建 coturn 或云服务），见 [`docs/IMPLEMENTATION.md`](docs/IMPLEMENTATION.md)。国内建议不要依赖 Google STUN，直接自建 TURN。

### Android 构建

```bash
cd android
./gradlew assembleDebug
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

> 本机需 JDK 17 + Android SDK；`android/local.properties` 里写 `sdk.dir=...`（已被 gitignore）。
> APK 在 `android/app/build/outputs/apk/debug/app-debug.apk`。

### M4 双机联调（局域网 WebRTC）

前置：

- Mac 跑信令：`cd server && npm start`（监听 `0.0.0.0:8080`，保持运行）
- 两台安卓手机与 Mac 同一 WiFi；macOS 防火墙允许 node 的 8080 入站
- App 里**长按 logo** 填服务器地址（本机开发可填 `ws://<你的局域网 IP>:8080`）；或构建时注入默认地址
- 两台手机安装同一个 APK

1. **她的手机**：打开 →「我不会」→ 开悬浮窗 → 允许麦克风/通知 →「生成数字」（会拉起系统整屏授权）→ 数字自动出现。
2. **你的手机**：打开 →「我来教」→ 输入数字 → 通话页。
3. 看到她的屏幕、听到她的声音；拖动/轻点，她屏幕上出现笔迹，3 秒消失；你说话她能听到。
4. 她可以切到任意 App；结束用她的胶囊或你的挂断。

> 仅局域网（无 TURN）；M5 做公网。
> 「测试批注」debug 入口仍保留，可单独验证悬浮层。

**已在模拟器上端到端跑通**（2026-12-08，Release v0.9.0，同一台模拟器先后当 learner/teacher）：

- 服务端分配 `760686` → 老师端「已连接」→ 老师画一条线 → 她的**桌面/任意 App** 上出现红线 + 胶囊「家人正在帮你 · 结束」，3 秒消失
- 系统授权页只有 **「Share entire screen」**，没有单应用选项
- 服务端日志：`registered 760686` / `paired 760686`
- 截图：[`android/screenshots/`](android/screenshots/)（重点看 `03-fullscreen-consent.png` 和 `08-overlay-over-launcher.png`）
- 模拟器上远端视频花屏、无实际声音（SurfaceView/BLAST 尺寸错配）；视频帧/解码/音频轨都在跑，真机待复验。

**双模拟器 + 本地 coturn（2026-12-08）**：

- 两台模拟器各自在 NAT 后，host candidates 不通；服务端 `/ice` 返回本机 coturn，媒体实际走 **TURN 中继**（coturn 日志有 relay usage）
- 老师在第二台看到第一台的**真实屏幕**（ID 页 `215 093`、之后的 Settings）；画线 → 第一台屏幕上出现红线 + 胶囊，3 秒消失
- 服务端日志：`registered 215093` / `paired 215093`
- 截图：[`android/screenshots/10`](android/screenshots/10-two-emulator-teacher-remote-id.png)–[`14`](android/screenshots/14-two-emulator-teacher-draw-settings.png)

**不同宽高比的「指得准」（2026-12-08）**：

- 老师端 1080x1920、她端 1080x2400；远端画面按原比例**居中 + 两侧黑边**，`DrawingView` 只覆盖视频内容区，坐标按内容区归一化
- 老师在 ID 下方画线 → 她屏幕上同一条线也正好在 ID 下方（[`15`](android/screenshots/15-two-aspect-teacher-letterbox.png) / [`16`](android/screenshots/16-two-aspect-learner-mapped.png)）
- Release v0.9.0 已含此修复

> **已知限制**：Android 的 Settings / 权限页等带 `HIDE_OVERLAY_WINDOWS` 的界面会**主动隐藏悬浮窗**。老师仍能看到屏幕、说话，但圈/点不会显示；微信/桌面等普通 App 正常。要覆盖 Settings 只能上无障碍悬浮层（`TYPE_ACCESSIBILITY_OVERLAY`），与「不申请无障碍」原则冲突，待拍板。

### 服务器地址 / 开源版 / 官方版

**开源版不带官方服务器地址**：`DEFAULT_SERVER_URL` 默认空，首次启动弹窗要求填**自己**的服务器（`ws://` 或 `wss://`）；之后可长按 logo 修改。两台手机填同一个。

官方/私有版只在构建环境中注入默认地址，源码与文档不保存真实域名：

```bash
cd android
export POINTAT_SERVER_URL='wss://<你的信令域名>'
./gradlew assembleRelease
```

`POINTAT_SERVER_URL` 只在构建时读取。公开 GitHub Release 只发自建版；官方 APK 不公开，因为 APK 里的默认地址仍可被提取。

实测：自建版首启弹窗、填 `ws://10.0.2.2:8080` 后直接连上并拿到数字（[`19`](android/screenshots/19-server-config.png) / [`20`](android/screenshots/20-server-config-runtime-id.png)）。

部署 / 免费信令方案 / 广州 VPS 清单见 [`docs/DEPLOY.md`](docs/DEPLOY.md)。

### 官方服务

- 官方信令/TURN 的域名、TURN 凭据和构建地址只保存在私有部署环境与 CI secret 中
- 官方 APK 构建时通过 `POINTAT_SERVER_URL` 注入
- 部署手册：[`docs/SERVER.md`](docs/SERVER.md)

### M5 已就绪（公网 / 一键 / Release）

- **TURN**：App 从信令服务的 `/ice` 自动拉 STUN/TURN；服务端配 `TURN_*` 即可。部署步骤见 [`docs/DEPLOY.md`](docs/DEPLOY.md)。
- **一键**：她的「生成数字」= 检查悬浮窗 → 拉起系统整屏共享 → 授权后直接出数字；他的 6 位数字输完自动连。
- **Release**：`android/app/build/outputs/apk/release/app-release.apk`（v0.9.0，`CN=point-at`，本地测试签名）。
  **从 debug 换 release 要先卸载旧 App**（签名不同）。
- 公网实测需要 VPS + 域名 + coturn；已提供**一键 compose**（signal + Caddy wss + coturn），步骤见 [`docs/DEPLOY.md`](docs/DEPLOY.md)。
- 信令断开不会中断媒体：已拿到远端画面后 WS 断开只提示「信号弱，画面继续」，视频/批注继续走 P2P/TURN（[`17`](android/screenshots/17-signal-loss-call-continues.png) / [`18`](android/screenshots/18-signal-loss-overlay-continues.png)：实测拔掉信令服务后视频和圈都还在）。

## 路线图

| # | 里程碑 | 内容 |
|---|---|---|
| M0 | ✅ | 交互原型：两个页面、六位数字、画/点、3 秒淡出、二级页面演示 |
| M1 | ✅ | 仓库 + 配对/信令服务 + 协议 + 测试 |
| M2 | ✅ | Android 客户端骨架：首页、权限、数字、键盘、通话页本地画/点；APK 可编译 |
| M3 | ✅ | 屏幕采集 + 跨 App 悬浮批注 + 3 秒淡出（代码完成，待真机） |
| M4 | 🧪 | WebRTC 屏幕视频 + 双向语音 + 批注 DataChannel（单机 + 双模拟器/TURN 通过，真机待） |
| M5 | 🧪 | TURN/公网支持 + 一键流程 + 签名 Release（TURN 中继/Release 已验，公网 VPS 待） |
| M5 | | TURN / 公网稳定性 / 一键流程 / 可安装 APK |

## 设计原则

- **两个页面**：首页、通话。没有账号、设置、设备列表、历史、录像、远程控制。
- **手画和点是同一支笔**：拖动出笔迹，轻点出脉冲圈，不切换工具。
- **3 秒**：所有痕迹 3 秒后淡出；从画完开始计时。
- **只指，不控制**：不申请无障碍、不模拟点击；权限更轻，信任成本更低。
- **她的屏幕**：批注层不挡触摸，她可以照常点下面的按钮。

## 文档

- 交互与产品：[`prototype/DESIGN.md`](prototype/DESIGN.md)
- 实现计划：[`docs/IMPLEMENTATION.md`](docs/IMPLEMENTATION.md)
- 信令协议：[`docs/PROTOCOL.md`](docs/PROTOCOL.md)
- 公网部署：[`docs/DEPLOY.md`](docs/DEPLOY.md)
- 中间服务（广州服务器）部署手册：[`docs/SERVER.md`](docs/SERVER.md)

## License

MIT
