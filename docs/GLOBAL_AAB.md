# Google Play global AAB：出包、保管与发布方案（2026-12-23）

## 0. 硬约束

- `global` flavor（`com.pointa.app.global`）是海外**付费**版；**AAB 不得**作为公开资产挂到 GitHub Release、不得放进 `dist/`、不得提交进仓库。
- 签名与现有 official release 共用 GitHub Actions secrets（`ANDROID_KEYSTORE_BASE64` / `ANDROID_KEYSTORE_PASSWORD` / `ANDROID_KEY_ALIAS` / `ANDROID_KEY_PASSWORD` / `POINTAT_SERVER_URL`）；本方案**不新增任何 secret**，不打印/不落盘密码。
- 本方案只产出**可下载 artifact**；**不自动上传 Google Play**、不自动发布、不改 tag/版本、不改变现有 domestic APK/HAP 的路径与命名。
- 本 PR 不创建 tag、不运行 release.yml；实际签名 AAB 的构建只能在获授权后由 tag 流程触发。

## 1. 三个方案对比

| 方案 | 做法 | 优点 | 缺点/风险 | 结论 |
|---|---|---|---|---|
| **A. tag 流程追加（选用）** | 现有 `.github/workflows/release.yml`（仅 `push` tag `v*`）在 `Build official APK` 后追加 `./gradlew --no-daemon bundleGlobalRelease` → 校验脚本 → `actions/upload-artifact@v4`（仅 artifact，不进 `dist/`） | 复用现有 main tag 校验 + 签名 secrets + 同一个 official release 记录；无需新凭据/新工作流；PR CI（ci.yml）完全不变；最小 diff、可审计 | 只在下一个 tag 触发；若 AAB 构建/校验失败会阻断该次 tag release（fail-closed，不产生半发布）；仍需人工从 Actions 下载并上传 Play | **采用** |
| B. 独立 `workflow_dispatch` | 新增手动 workflow（或 release.yml 加 dispatch 分支）按当前 main 出 AAB | 可在不新建 tag 的情况下为**已存在的 v1.0.4**补出 AAB；不触碰 domestic release 流程 | 新 workflow 文件要先合到默认分支才能 dispatch；重复 checkout/setup-java/签名准备；手动输入版本易错；需要单独版本校验与 artifact 名称规则 | 备选（若老板要在不升版本下立刻拿到 1.0.4 AAB） |
| C. 本地出包 | 老板/授权维护者在本机用 keystore + `POINTAT_SERVER_URL` 跑 `bundleGlobalRelease` | 不依赖 Actions；可立即为 1.0.4 出包 | 涉及签名材料手工管理/传递、审计弱、易出错；密钥风险最高；现行规则下默认不选 | 不选（除非老板明确授权并按安全流程操作） |

> 当前 `v1.0.4` 的 tag 早于本 workflow 改动；**方案 A 仅对下一个 tag 生效**，不会追溯改变已发布 tag（已发布 tag 不移、不重打）。若要立刻拿到 1.0.4 的 AAB，需老板/维护者在 B 或 C 中另选其一；本 PR 不擅自升版本/打新 tag。

## 2. 选定方案 A 的具体实现

在 `.github/workflows/release.yml` 的 `release` job 内、`Build official APK` 之后、删除 Android SDK 的 `Free disk space for HarmonyOS toolchain` 之前插入：

1. **Build signed global AAB (Google Play)**：`working-directory: android`，`POINTAT_SERVER_URL` 取自 secrets，执行 `./gradlew --no-daemon bundleGlobalRelease`。
   - 前置 `Prepare release signing` 已把 `android/release.keystore` 与 `keystore.properties` 就位；`android/app/build.gradle` 的 `release` buildType 对 `global` flavor 同样生效 → 产出**已签名** `android/app/build/outputs/bundle/globalRelease/app-global-release.aab`。
   - 版本由现有 tag/versionName 校验与 `versionCode` 保证。
2. **Install bundletool for global AAB verification**：下载固定版本 `bundletool-all-1.18.1.jar`（Google GitHub releases）并做 SHA-256 校验（`675786493983787ffa11550bdb7c0715679a44e1643f3ff980a529e9c822595c`）。
3. **Verify signed global AAB**：调用 `scripts/verify-global-aab.sh <aab> <bundletool.jar> <versionName> <versionCode>`：
   - 用 `unzip` 确认存在 `META-INF/*.(RSA|DSA|EC)` 签名块，`jarsigner -verify` 输出 `jar verified`（未签名/验签失败直接 fail）；
   - 用 bundletool 从 **AAB 产物本身** dump manifest，校验 `package="com.pointa.app.global"`、`android:versionName="<tag 版本>"`、`android:versionCode="<build.gradle 值>"`；
   - 若设置 `POINTAT_SERVER_URL`：校验 global `BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED` 非空、配置不含明文、AAB 内 `base/dex/classes*.dex` 不含明文 URL（不输出 secret）；
   - 通过后把 AAB 复制到 `$RUNNER_TEMP/global-aab/pointa-global-v<versionName>-vc<versionCode>.aab`，生成同名 `.sha256`，把 sha256/字节数/版本写进 job summary 与步骤 outputs。
4. **Upload signed global AAB as workflow artifact**：`actions/upload-artifact@v4`，`name=pointa-global-aab-v<versionName>-vc<versionCode>`（例：`pointa-global-aab-v1.0.4-vc25`），内容 = AAB + `.sha256`，`retention-days: 14`，`if-no-files-found: error`。
   - AAB **只**写 `$RUNNER_TEMP/global-aab/`；现有 `Package release assets` 仍只把 domestic APK/HAP 复制到 `dist/` 并由 `gh release upload dist/*` 发布 → **AAB 永远不会进入公开 GitHub Release**。
   - 现有 domestic APK/HAP 文件路径、名称、校验步骤与 Release 说明不变；`ci.yml` 未改，PR CI 不受影响。

## 3. 保管、命名、权限与“谁点发布”

- **命名**：artifact `pointa-global-aab-v<versionName>-vc<versionCode>`；文件 `pointa-global-v<versionName>-vc<versionCode>.aab` + 同名 `.sha256`；sha256 同时写在 workflow job summary（本方案本地 1.0.4/vc25 的验证产物的 sha256 见 §5，仅供本地证据，**不是**签名 release AAB 的哈希）。
- **保留期**：`retention-days: 14`（到期后 GitHub 自动删除；如需重新获取，由授权维护者在修复/确认后重跑该 tag 的 workflow 或按 release 流程重建；不把 AAB 长期留公开位置）。
- **访问权限**：只有具备该仓库 Actions 读取权限的维护者可在 Actions run 页面下载（`gh run download <run-id> -n pointa-global-aab-v<...>-vc<...>`）。**注意仓库是公开仓库**：GitHub Actions artifact 对公开仓库的读者并非保密存储，不得把 AAB 当作秘密；14 天保留期只是缩短暴露窗口，**付费隔离的硬边界是“不挂公开 Release + 不提交仓库”**。若老板/合伙人要求更强隔离，应改用私有仓库 artifact 或私有对象存储（需新增授权/凭据，另行决策，不在本 PR 引入）。
- **谁点发布**：tag 由老板/授权维护者按现有 release 流程在 `main` 上创建并推送（触发本 job）；AAB 由具备仓库权限的维护者下载并校验 sha256 后，交给**已获授权的 Google Play Console 账号持有人**（老板或 pos-store 授权流程）上传到 Play Console（internal→production）。**workflow 不自动上传 Play、不持有 Play 凭据、不发布**。Play 上传仍需老板逐项确认（对应 30 天目标中的 Play 账号授权）。

## 4. 本地可验证部分（本次已完成）

- 在隔离 worktree `/tmp/pointa-aab-work`（基于 `origin/dev` `178db1a` 的 `chore/global-aab-artifact` 分支）：
  - `:app:bundleGlobalRelease --offline`（无 `keystore.properties` → **unsigned**；`POINTAT_SERVER_URL=wss://signal.example.invalid` 仅用于本地构建验证）**BUILD SUCCESSFUL in 14s**；产物 `app/build/outputs/bundle/globalRelease/app-global-release.aab`（21,469,620 B，sha256 `471164f0fcdb1c48f6bcc53fae9680d2c49155c523265e418eaedce1af5daa96`）。
  - bundletool `dump manifest` 读产物：`package="com.pointa.app.global"`、`android:versionCode="25"`、`android:versionName="1.0.4"`、minSdk 26 / targetSdk 36。
  - `jarsigner -verify` 对未签名产物报未签名（符合无 keystore 预期）；用本地 debug keystore 给副本签名作为**仅验证脚本用的 fixture** 后，`scripts/verify-global-aab.sh` 通过（`package="com.pointa.app.global" android:versionName="1.0.4" android:versionCode="25"; signature=jar verified`）；未签名产物被脚本拒绝（exit 1）。
  - 日志与证据：`work/impl/global-aab-bundle-2026-12-23.log`、`work/impl/global-aab-verify-2026-12-23.log`。
- 未运行 release workflow、未推 tag、未上传任何包、未创建 Release。

## 5. 限制 / 待老板或合伙人确认

- 方案 A 对**当前 v1.0.4 不追溯生效**（tag 已存在且既有 release 已发布）；下一个 tag 才会自动产出 AAB artifact。若要在保持 1.0.4 的情况下立刻给 Play 提交包，需在 B（手动 dispatch）与 C（授权本地出包）中选一，或接受“下一版本再出 AAB”。
- 真实签名 AAB 的 CI 端验证（release secrets 可用时）只能在授权 tag 触发后确认；本地只能验证 unsigned 构建与脚本正/负路径。
- Play Console 上传与生产发布仍需老板授权，不在本 PR 范围。
- **出 Play 提交包前的合入门禁**：当前 main/dev `178db1a` 的 global 界面尚未合入 #30（Android global 英文，draft/HOLD）与 #40（B5 隐私入口，draft/HOLD）；下一个用于 Play 提交的 tag 应在这些已验收合入 `main` 后再打，否则 AAB 会缺英文界面/应用内隐私入口。本 PR 不合并/不打 tag/不发布。
