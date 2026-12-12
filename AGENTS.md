# AGENTS.md

pointa（指点一下）的编码代理常驻规范。Cursor、Codex、DeepSeek Harness 直接读本文件；Claude Code 经根目录 `CLAUDE.md` 的 `@AGENTS.md` 导入。改规范只改本文件。

`.agents/` 只放 Cursor / Codex 的共享 skills，不放本规范。Claude Code 不读 `.agents/` 下的任何文件。DeepSeek Harness 与 Codex 只沿项目根到当前目录查找 `AGENTS.md`（DSH 同时接受 `CLAUDE.md`），不会把 `.agents/` 当作指令目录。

## 产品边界

pointa 只指点，不控制手机，不录像，不要求账号。

- 不要加无障碍服务点击、输入注入、后台隐蔽录屏、账号体系、联系人/设备列表、云端历史。
- 信令只配对并转发 SDP/ICE，不承载屏幕或音频内容。
- 批注坐标归一化到 `[0,1]`，标记约 3 秒后消失。
- 官方信令地址只在发布构建里由 CI 注入并混淆。不要把 `wss://` 地址、TURN 凭证、签名材料写进源码、日志或提交。
- iOS 仍是调研。不要把未实现的能力写成已完成。

人类贡献流程见 [CONTRIBUTING.md](CONTRIBUTING.md)。发布见 [docs/RELEASE.md](docs/RELEASE.md)。协议见 [docs/PROTOCOL.md](docs/PROTOCOL.md)。

## 编码

沿用所在目录已经在用的写法。一次改动只解决一件事。行为变了就补或改对应测试，并更新会因此失真的文档。

- **Android**（`android/`）：Kotlin，XML + 平台 View。`minSdk 26`，`compileSdk` / `targetSdk 35`，JDK 17。不要引入账号、推送、统计或重型 UI 框架。WebRTC 用 `io.getstream:stream-webrtc-android`，信令 WebSocket 用 OkHttp。
- **信令**（`server/`）：Node.js ESM，`node >= 20`，依赖保持在 `ws`。测试用 `node --test`，放在 `server/test/`。
- **网站与原型**（`website/`、`prototype/`）：静态 HTML / CSS / JS，不引入构建框架。英文品牌小写 `pointa`，中文品牌「指点一下」。
- **部署**（`infra/`）：不要提交 `.env`、keystore、口令。示例只改 `*.example`。
- **文档**：仓库说明中英双语时，两边一起改。`CHANGELOG.md` 只在准备发布时按版本追加。

不要提交 `.env`、`android/release.keystore`、`android/keystore.properties`、`local.properties`、APK/AAB、`dist/`。

## 分支与构建

长期分支是 `dev` 和 `main`。日常开发从最新的 `dev` 建短分支，功能变更通过 PR 合回 `dev`。`dev` 必须能通过 CI。`main` 只接收已经验证过的 `dev` 变更，或发布相关的合并。不要把功能分支直接合进 `main`。不设长期 `release/*`。发布是打在 `main` 上的附注标签 `vX.Y.Z`，不是一条分支。标签必须等于 `android/app/build.gradle` 的 `versionName`，每次上架 APK 都要提高 `versionCode`。

开始改代码前，从最新的 `dev` 建短分支：

```text
<type>/<kebab-topic>
```

`type` 与下面的 commit type 相同，例如 `fix/learner-mic`、`feat/call-controls`。一个分支一件事。合回 `dev` 用 PR。代理不要 push、不要开 PR、不要 force-push，除非用户在当次对话里明确要求。

CI（`.github/workflows/ci.yml`）在推送到 `main`、`dev` 和所有 PR 上跑三项。改了哪一块，就在本地跑对应命令，再声称完成：

| 范围 | 命令 |
|---|---|
| `server/` | `cd server && npm ci && npm test` |
| `android/` | `cd android && ./gradlew test assembleDebug` |
| `website/` | `docker build -t pointa-website website` |
| 网站文案或布局 | 本地静态服务打开页面，把改过的交互点一遍 |

`release.yml` 只在 `v*` 标签上构建正式 APK。不要在功能分支上打发布标签。

## Commit

匹配现有历史：Conventional Commits，英文祈使句，主语小写，行尾不加句号。

```text
<type>(<scope>): <summary>
```

`scope` 可省略。常用 type：`feat`、`fix`、`docs`、`ci`、`build`、`chore`。常用 scope：`android`、`site`、`server`、`infra`。

```text
fix(android): allow learner microphone during screen share
feat(site): add real screenshot carousel and pointa domain
docs: add bilingual brand header to READMEs
```

正文写为什么，不要罗列文件名。一次提交一件事。版本发布提交用 `release: vX.Y.Z`。

用户没有明确要求提交时，不要 `git commit`，不要 `git push`。不要改 git config，不要 `--no-verify`，不要 force-push `dev` 或 `main`。提交说明用 HEREDOC 传入。

## 代理协作

- 跟用户用中文说明做了什么、怎么验证的。
- 提交信息、代码标识符、以及本就用英文写的技术文档保持英文。
- 改 UI、布局、路由或页面数据后，在浏览器里把受影响的流程走通，不要只看截图。
- 子目录以后可以加自己的 `AGENTS.md`，只写该目录特有的规则。仓库级规则仍以本文件为准。
