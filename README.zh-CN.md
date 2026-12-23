<p align="center">
  <a href="docs/media/pointa-zh.mp4?raw=true">
    <img src="docs/media/pointa-zh.jpg" width="100%" alt="观看 30 秒演示：圈出字体大小，两台手机同时看见标记">
  </a>
</p>

<h1 align="center">指点一下 · pointa</h1>

<p align="center"><strong>中文品牌：指点一下 · English brand: pointa</strong></p>

<p align="center">一个开源的 Android 远程指点工具：看见家人的屏幕，直接指给她看。</p>

<p align="center"><a href="docs/media/pointa-zh.mp4?raw=true"><strong>▶ 观看 30 秒演示</strong></a> · <a href="docs/media/pointa-en.mp4?raw=true">English</a></p>

<p align="center"><em>英文演示使用英文示意界面；当前 Android 应用界面为中文，iOS 仍在验证中。</em></p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="https://github.com/FoldingSpaceIntelligence/pointa/releases/tag/v1.0.3">下载 Android APK</a> ·
  <a href="https://pointa.foldingspace.tech">官网</a> ·
  <a href="https://pointa.foldingspace.tech/brand.html">品牌规范</a> ·
  <a href="docs/ROADMAP.md">路线图</a>
</p>

指点一下来自一个很具体的场景：远程教妈妈操作手机。电话里说不清“点哪里”，也看不到她屏幕上的反馈，原本很小的操作很容易变成双方都着急。指点一下把反馈补上：看见她的屏幕，直接说，直接指。

两台手机安装同一个 App：

1. 她点 **我不会**，Android 立即弹出整屏共享确认。
2. 麦克风和通知在进入房间后请求；悬浮窗是强制权限，未开启时房间会被 4 个连续画面组成的操作引导拦截。
3. 悬浮窗开启后才生成 6 位房间号。
4. 你点 **我来教**，输入房间号，看到她的屏幕并直接指点。所有痕迹 3 秒后消失。

**只指，不控制；不录像；不需要账号。**

## 当前状态

| 模块 | 状态 |
|---|---|
| Android 客户端 | v1.0.3（versionCode 24）国内版 APK；中文界面；v1.0.2 已通过真机端到端验证 |
| 6 位数字信令服务 | 已实现，测试通过 |
| 公网 WebRTC / TURN | 已验证 |
| 中文界面 | 已可用 |
| 英文界面 | 整理中；当前公开 APK 尚未包含 |
| iOS | 原生 Swift 原型，真机验证与缺陷修复中；国内免费版和海外付费版尚未上架（无 App Store 上传构建） |
| HarmonyOS | 签名身份和 DevEco 工程骨架已完成；已发布未签名开发 HAP；录屏与 WebRTC 可行性仍在推进，尚不能用于完整远程帮助 |
| 公开 Android 包 | v1.0.3 APK 已内置官方服务，也可切换自建；Google Play 海外付费版尚未进入正式发布 |

当前版本为 [`1.0.3`](https://github.com/FoldingSpaceIntelligence/pointa/releases/tag/v1.0.3)。国内版 APK 为 45,904,597 字节，SHA-256：`892098924d424506c2540ac79e860c5a9ad07cc99b98f42530b34658a49ac0f0`。GitHub Release 同时发布官方国内 Android APK 和未签名的 HarmonyOS 开发 HAP。APK 已内置编码后的官方信令服务，首次使用不再需要自己部署；高级用户仍然可以切换为自己的服务器。HAP 是开发产物，必须用华为证书和描述文件签名后才能安装到零售设备；HarmonyOS 客户端目前还不能用于完整远程帮助。

Android、iOS、HarmonyOS、地区版本和发布身份的统一定义见
[最新 PRD](docs/PRD.md) 和 [docs/PLATFORMS.md](docs/PLATFORMS.md)。

## 产品边界

- 没有账号、通讯录、设备列表、云端历史或录像。
- 服务端只负责 6 位数字配对和转发 SDP/ICE，不承载屏幕内容。
- 屏幕、语音和批注走 WebRTC；跨运营商网络通常需要 TURN。
- Android 每次共享都会显示系统录屏授权，她可以随时结束。
- iOS 不允许以 Android 的方式跨 App 悬浮批注，因此 iOS 用指点镜替代；目前是仍有开放缺陷的原生原型，不宣称已支持。

## 打开交互原型

```bash
cd prototype
python3 -m http.server 4173
```

访问 `http://127.0.0.1:4173/`。

## 启动信令服务

需要 Node.js 20 或更高版本。

```bash
cd server
npm install
npm test
npm start
```

健康检查：`http://127.0.0.1:8080/health`

服务端提供：

- `GET /health`
- `GET /ice`
- WebSocket 配对与 SDP/ICE 转发

详见 [服务端部署](docs/SERVER.md) 和 [协议](docs/PROTOCOL.md)。

## 构建 Android

需要 JDK 17 和 Android SDK API 36。

```bash
cd android
./gradlew assembleDebug
```

官方发布包由 GitHub Actions 从 `POINTAT_SERVER_URL` Secret 读取 WSS 地址，构建时编码为 `DEFAULT_SERVER_URL_OBFUSCATED`，客户端只在运行时解码：

```bash
cd android
POINTAT_SERVER_URL='wss://your-signal.example.com' ./gradlew assembleDomesticRelease
```

不提供 `POINTAT_SERVER_URL` 时构建本地版本，首次启动会要求填写信令地址：

```bash
./gradlew assembleDomesticRelease
```

编码只能避免域名以明文直接出现，不是安全边界；客户端最终仍然可以恢复它需要连接的地址。

## 自托管

公开部署示例包含信令服务、Caddy TLS/WebSocket 代理和 coturn。

```bash
cd infra
cp .env.example .env
# 填写 DOMAIN、EXTERNAL_IP、TURN_PASSWORD
docker compose -f docker-compose.public.yml up -d --build
```

需要放行 `80/tcp`、`443/tcp`、`3478/tcp`、`3478/udp` 和 TURN relay 端口段。详见 [部署文档](docs/DEPLOY.md)。

## 架构

```text
她的 Android                              你的 Android
MediaProjection + 麦克风                  屏幕渲染 + 麦克风
悬浮批注层              WebRTC            画笔与点击
        │                 P2P/TURN              │
        └──────── WebSocket 信令服务 ───────────┘
                       6 位数字配对
```

- Android：Kotlin、XML Layout、MediaProjection、WebRTC、WebSocket。
- 信令：Node.js + `ws`，没有数据库。
- 媒体：WebRTC；直连失败时才走 TURN。
- 批注：归一化屏幕坐标，3 秒 TTL。

## 路线图

近期重点是 iOS 真机验证与 App Store 上架准备、发布质量、App 中英双语、无障碍、连接状态提示和开源协作基础设施。

读取 [路线图](docs/ROADMAP.md) 和 [iOS 技术路线](docs/IOS.md)。

## 参与贡献

欢迎设备测试、无障碍反馈、中英文文案校对、平台兼容性报告和自托管文档改进。提交 PR 前请阅读 [CONTRIBUTING.md](CONTRIBUTING.md) 和 [协作规范](docs/COLLABORATION.md)。协作规范写明了公开代码与私有资源边界、分支与评审规则，以及外部 iOS 开发者如何在不接触生产凭据的前提下参与。安全问题请按 [SECURITY.md](SECURITY.md) 私下报告，不要先建公开 issue。

版本标签、签名 Secrets 和自动发布流程见 [docs/RELEASE.md](docs/RELEASE.md)。

国内安卓商店与 APP 备案说明见 [docs/STORE.md](docs/STORE.md)。
三端职责、产品身份和推进顺序见 [docs/PLATFORMS.md](docs/PLATFORMS.md)。

## License

MIT，详见 [LICENSE](LICENSE)。
