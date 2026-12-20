# AGENTS.md

pointa（指点一下）的编码代理入口。Cursor、Codex、DeepSeek Harness 直接读本文件；Claude Code 经根目录 `CLAUDE.md` 的 `@AGENTS.md` 导入。

本文件只写稳定硬约束。项目策略以正式文档为准，改代理规则时同步更新对应文档，不要只改这里：

- 协作与分支：[docs/COLLABORATION.md](docs/COLLABORATION.md)
- 平台边界：[docs/PLATFORMS.md](docs/PLATFORMS.md)
- 发布：[docs/RELEASE.md](docs/RELEASE.md)
- 协议：[docs/PROTOCOL.md](docs/PROTOCOL.md)

`.agents/` 只放 Cursor / Codex 的共享 skills，不放本规范。Claude Code 不读 `.agents/` 下的任何文件。

## 产品边界

pointa 只指点，不控制手机，不录像，不要求账号。

- 不要加无障碍服务点击、输入注入、后台隐蔽录屏、账号体系、联系人/设备列表、云端历史。
- 信令只配对并转发 SDP/ICE，不承载屏幕或音频内容。
- 批注坐标归一化到 `[0,1]`，标记短时消失。
- 官方信令地址只在发布构建里由 CI 注入并混淆。不要把 `wss://` 地址、TURN 凭证、签名材料写进源码、日志或提交。
- iOS 已进入原生实现和真机验证阶段。不要宣称未验证能力已经可用；ReplayKit 与跨端真机覆盖以 `ios/README.md` 为准。

人类贡献流程见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 编码

沿用所在目录已经在用的写法。一次改动只解决一件事。行为变了就补或改对应测试，并更新会因此失真的文档。平台细节以 [docs/PLATFORMS.md](docs/PLATFORMS.md) 和各平台目录为准。

- **Android**（`android/`）：Kotlin，XML + 平台 View。`minSdk 26`，`compileSdk` / `targetSdk 36`，JDK 17。不要引入账号、推送、统计或重型 UI 框架。
- **iOS**（`ios/`）：原生 Swift + ReplayKit；国内外构建配置共用同一套源码。不要模仿 Android 跨应用悬浮层。
- **HarmonyOS**（`harmony/`）：独立原生客户端；协议测试在 `harmony/protocol/`。
- **信令**（`server/`）：Node.js ESM，`node >= 20`，依赖保持精简。测试用 `node --test`。
- **网站与原型**（`website/`、`prototype/`）：静态 HTML / CSS / JS。英文品牌小写 `pointa`，中文品牌「指点一下」。
- **部署**（`infra/`）：不要提交 `.env`、keystore、口令。示例只改 `*.example`。
- **文档**：仓库说明中英双语时，两边一起改。`CHANGELOG.md` 只在准备发布时按版本追加。

不要提交 `.env`、`android/release.keystore`、`android/keystore.properties`、`local.properties`、APK/AAB/HAP、`dist/`。

## 分支与构建

长期分支是 `dev` 和 `main`。日常开发从最新的 `dev` 建短分支，功能变更通过 PR 合回 `dev`。`main` 只接收已经验证过的 `dev` 变更，或发布相关的合并。不要把功能分支直接合进 `main`。合入前把短分支 rebase 到最新 `origin/dev`，保持线性历史；不要产生 merge commit。细则见 [docs/COLLABORATION.md](docs/COLLABORATION.md)。

短分支命名：

```text
<type>/<area>-<topic>
```

例如 `fix/android-learner-mic`、`feat/ios-pointer-lens`、`docs/agent-harness`。一个分支一件事。代理不要 push、不要开 PR、不要 force-push，除非用户在当次对话里明确要求。

CI（`.github/workflows/ci.yml`）在推送到 `main`、`dev` 和所有 PR 上跑五项。改了哪一块，就在本地跑对应命令，再声称完成：

| 范围 | 命令 |
|---|---|
| `server/` | `cd server && npm ci && npm test` |
| `android/` | `cd android && ./gradlew test assembleDebug` |
| `website/` | `docker build -t pointa-website website` |
| `harmony/protocol/` | `cd harmony/protocol && bun test` |
| `ios/` 行为 | `cd ios && xcodegen generate`；CI 动态取一个可用 iPhone 模拟器 `UDID`，跑 `xcodebuild test -project Pointa.xcodeproj -scheme PointaDomestic -destination "platform=iOS Simulator,id=$UDID" CODE_SIGNING_ALLOWED=NO`（不加 `-quiet`，CI 日志要打印测试计数）和 `xcodebuild build -project Pointa.xcodeproj -scheme PointaGlobal -destination "platform=iOS Simulator,id=$UDID" -quiet CODE_SIGNING_ALLOWED=NO`；并做真机检查 |
| 网站文案或布局 | 本地静态服务打开页面，把改过的交互点一遍 |

正式发布以 `main` 为发布源：经评审与 CI 验证的 `dev` 先合入 `main`，发布标签 `vX.Y.Z` 打在 `main` 上，由 `main` 出正式 Release；`release.yml` 会校验标签提交是否在 `main` 上。标签必须同时匹配 Android 与 HarmonyOS 的 `versionName`；每次上架都要同时提高两边的 `versionCode`。`release.yml` 发布 Android APK、HarmonyOS 未签名开发 HAP，以及两份 SHA-256。HAP 需要华为 certificate/profile 签名后才能装到零售设备。细节见 [docs/RELEASE.md](docs/RELEASE.md)。不要在功能分支或 `dev` 上打发布标签。

历史例外：`v1.0.2` 当时打在 `dev` 线上；该标签保持不动，只如实记录。更早的已发布标签同样不移动。

## Commit

匹配现有历史：Conventional Commits，英文祈使句，主语小写，行尾不加句号。

```text
<type>(<scope>): <summary>
```

`scope` 可省略。常用 type：`feat`、`fix`、`docs`、`ci`、`build`、`chore`、`spike`。常用 scope：`android`、`ios`、`harmony`、`site`、`server`、`infra`、`protocol`。

```text
fix(android): allow learner microphone during screen share
feat(ios): queue annotations until the data channel opens
docs: add bilingual brand header to READMEs
```

正文写为什么，不要罗列文件名。一次提交一件事。版本发布提交用 `release: vX.Y.Z`。

用户没有明确要求提交时，不要 `git commit`，不要 `git push`。不要改 git config，不要 `--no-verify`，不要 force-push `dev` 或 `main`。提交说明用 HEREDOC 传入。

## 代理协作

- 跟用户用中文说明做了什么、怎么验证的。
- 提交信息、代码标识符、以及本就用英文写的技术文档保持英文。
- 改 UI、布局、路由或页面数据后，在浏览器或真机上把受影响的流程走通，不要只看截图。
- 子目录以后可以加自己的 `AGENTS.md`，只写该目录特有的规则。仓库级规则仍以本文件与正式文档为准。
