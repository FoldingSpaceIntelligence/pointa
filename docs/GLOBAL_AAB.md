# Google Play global AAB：出包、加密保管与发布方案（2026-12-23，加密版）

## 0. 硬约束（含合伙人复核补充）

- `global` flavor（`com.pointa.app.global`）是海外**付费**版；AAB 不得作为公开资产挂到 GitHub Release、不得放进 `dist/`、不得提交进仓库。
- **公开仓库的 GitHub Actions artifact 实际可被公众读者下载**；因此**只允许上传密文**：AES-256-CBC 加密后的 `.aab.enc` + `.aab.enc.sha256`，明文 AAB 不进 artifact 目录、不进 Release；缺少加密口令时 **fail-closed**（不降级明文、不上传）。
- 新 GitHub Actions secret **`GLOBAL_AAB_ENCRYPTION_PASSPHRASE`** 仅由老板设置并保管（建议 `openssl rand -base64 32` 生成后存入离线密码管理器）；只通过 env 读取，不打印、不写入文件/日志/仓库。其余签名 secrets 与 `POINTAT_SERVER_URL` 沿用现有 release secrets，不新增其它凭据。
- 不自动上传 Google Play、不自动发布、不改 tag/版本、不改现有 domestic APK/HAP 的路径与命名；本 PR 不创建 tag、不运行 release.yml。实际签名 AAB 的构建与加密仅在获授权后由 tag 流程执行。
- **老板决策 `ask-my03glda-rd46z` 仍待确认**：本 PR 按合伙人复核「默认按加密方案」实现（加密 artifact，不再明文上传）；若老板最终选「不落产物 / 私有存储 / 接受明文」再按答复调整本 PR。

## 1. 方案对比

| 方案 | 做法 | 结论 |
|---|---|---|
| **A. tag 流程 + 加密 artifact（本 PR 实现，合伙人推荐默认）** | `release.yml` 在官方 APK 后追加 `bundleGlobalRelease` → 验签/校验 → OpenSSL AES-256 加密 → `actions/upload-artifact@v4` 仅上传 `.aab.enc` + `.aab.enc.sha256`（14 天；不进 `dist/`/Release）。口令来自新 secret `GLOBAL_AAB_ENCRYPTION_PASSPHRASE`，缺失 fail-closed | **采用**：复用现有 tag→main 校验与签名 secrets；公开可下载的只是密文；无需新工作流/新凭据类型（仅新增口令 secret，由老板设置） |
| B. 不落任何产物 | workflow 只构建+验签+打印 sha256，不保留文件；需要时由持签名材料者在本地出包直传 Play | 备选：无产物可泄；但出 Play 包需本地签名环境/人工步骤；老板若选 B 再改 PR |
| C. 私有仓库 / 私有对象存储 | AAB 存到私有 repo artifact 或私有 bucket/S3/R2，需新增授权/凭据 | 备选：隔离更强但需新增权限与凭据；老板若选 C 再按入口改 PR |
| D. 明文 artifact 14 天 | 旧实现（已改掉） | **不采用**：公开仓库下等于公开付费签名包；本 PR 不再上传明文 |
| 另：B' 手动 `workflow_dispatch` | 独立手动 workflow 为已存在版本出包 | 仍可选作 1.0.4 回填路径；若老板要求不升版本立即出包，再单独实现 |

> 当前 `v1.0.4` tag 早于本 workflow；方案 A 仅对**下一个 tag**生效，不改/不重打已发布 tag。若要在保持 1.0.4 下立刻拿 Play 包，需老板/维护者另选本地/手动出包（B/C/B' 之一）；本 PR 不擅自升版本/打新 tag。

## 2. 选定方案 A（加密）的实现细节

`.github/workflows/release.yml`（仅 `push` tag `v*`）：
1. **Prepare release signing**：现有 secrets 列表追加 `GLOBAL_AAB_ENCRYPTION_PASSPHRASE` 并校验非空（缺失则 job 早失败，fail-closed；不会生成明文回退）。
2. **Build signed global AAB (Google Play)**：`working-directory: android`，`POINTAT_SERVER_URL` 取自 secrets，`./gradlew --no-daemon bundleGlobalRelease`；`keystore.properties` 已由前面步骤生成，`release` buildType 对 `global` flavor 生效 → 产出已签名 AAB。
3. **Install bundletool**：固定 `bundletool-all-1.18.1.jar`（Google GitHub releases）+ SHA-256 `675786493983787ffa11550bdb7c0715679a44e1643f3ff980a529e9c822595c`。
4. **Verify signed global AAB**（`id: global_aab_verify`）：`scripts/verify-global-aab.sh`：
   - `META-INF/*.(RSA|DSA|EC)` 存在 + `jarsigner -verify` 输出 `jar verified`（未签名/验签失败拒绝）；
   - bundletool 从 **AAB 产物** dump manifest，校验 `package="com.pointa.app.global"`、`android:versionName="<tag 版本>"`、`android:versionCode="<build.gradle 值>"`；
   - 若提供 `POINTAT_SERVER_URL`：校验 global `BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED` 非空、明文不在 BuildConfig、不在 `base/dex/classes*.dex`（不输出 secret）；
   - 输出明文 AAB 的 sha256/字节数到 outputs（供解密后校验），**不复制明文进 artifact 目录**。
5. **Encrypt signed global AAB (AES-256)**（`id: global_aab`）：
   - 缺失/空口令 → 立即 exit 1（不创建 artifact 目录、不降级明文）；
   - `openssl enc -aes-256-cbc -salt -pbkdf2 -iter 600000 -md sha256 -pass env:GLOBAL_AAB_ENCRYPTION_PASSPHRASE -in <plaintext aab> -out $RUNNER_TEMP/global-aab/pointa-global-v<version>-vc<code>.aab.enc`（口令只以 env 名传入，不出现在命令行值/输出；每次随机 salt）；
   - **round-trip 校验**：用同一 secret 解密到 `mktemp` 私有临时文件 → `sha256sum -c` 对明文 AAB 哈希校验 → 删除临时明文；生成密文 `.sha256`；确认 artifact 目录只含 `*.aab.enc` 与 `*.aab.enc.sha256` 两个文件，否则 fail；
   - 把 artifact 名/密文 sha256/明文 sha256（解密后校验用）/大小/版本/加密参数写入 outputs 与 job summary。
6. **Upload encrypted global AAB as workflow artifact**：`actions/upload-artifact@v4`，name = **`pointa-global-aab-v<versionName>-vc<versionCode>-encrypted`**，path = `$RUNNER_TEMP/global-aab/`（只含 `.aab.enc` 与 `.aab.enc.sha256`），`retention-days: 14`，`if-no-files-found: error`。
   - 明文 AAB 只存在于 runner 的 Gradle build 目录/校验临时文件（作业结束随 runner 销毁）；**不进入 `dist/`，不进入 Release，不进入 artifact**。
   - 现有 `Package release assets`（只复制 domestic APK/HAP 到 `dist/`）与 `gh release upload dist/*` 未动 → 公开 GitHub Release 仍只有 domestic APK + HarmonyOS HAP；`ci.yml` 未改，PR CI 不受影响。

## 3. 老板/维护者操作（secret 设置、下载解密、上传 Play）

1. **老板设置 secret（一次性）**：GitHub 仓库 → Settings → Secrets and variables → Actions → New repository secret；Name = **`GLOBAL_AAB_ENCRYPTION_PASSPHRASE`**；Value 建议本机 `openssl rand -base64 32` 生成（至少 32 字符随机串），存离线密码管理器。不要把口令发到聊天/台账/仓库。设置后下一个 tag（或按 release 流程触发的重跑）即可加密出包；**未设置时 release job 会 fail-closed（含 domestic 发布也会被拦下）**。
2. **下载校验（授权维护者）**：
   ```bash
   gh run download <run-id> -n pointa-global-aab-v<versionName>-vc<versionCode>-encrypted
   sha256sum -c pointa-global-v<versionName>-vc<versionCode>.aab.enc.sha256
   ```
   密文 artifact 对公开仓库读者可下载，但只有持有 secret 口令者可解密；`retention-days: 14` 到期自动删除（需要时由授权者在确认后重跑 tag workflow 或按 release 流程重建）。
3. **解密（授权人本机，口令只从环境/密码管理器读，不落命令历史/聊天）**：
   ```bash
   export GLOBAL_AAB_ENCRYPTION_PASSPHRASE='<从密码管理器取，勿写入文件/聊天>'
   openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -md sha256 \
     -pass env:GLOBAL_AAB_ENCRYPTION_PASSPHRASE \
     -in pointa-global-v<versionName>-vc<versionCode>.aab.enc \
     -out pointa-global-v<versionName>-vc<versionCode>.aab
   # 用 job summary 中的 plaintext AAB sha256 校验：
   echo '<plaintext aab sha256>  pointa-global-v<versionName>-vc<versionCode>.aab' | sha256sum -c -
   ```
   校验通过后，由**已获授权的 Google Play Console 账号持有人**上传 Play Console（internal→production）；上传完删除本机明文 AAB。**workflow 不持有 Play 凭据、不自动上传、不发布**。

## 4. 本地验证（2026-12-23 21:19 +08 重做）

- 隔离 worktree `/tmp/pointa-aab-work`（`chore/global-aab-artifact`，基于 `origin/dev` `178db1a`）：
  - `:app:bundleGlobalRelease --offline`（无 keystore → **unsigned**；`POINTAT_SERVER_URL=wss://signal.example.invalid` 仅本地验证）**BUILD SUCCESSFUL in 14s**；AAB **21,469,620 B**，sha256 `471164f0fcdb1c48f6bcc53fae9680d2c49155c523265e418eaedce1af5daa96`；bundletool 读出 `com.pointa.app.global` / `versionCode 25` / `versionName 1.0.4`。
  - 用本地 **debug keystore 签名的 fixture（仅脚本/步骤验证，非 release 签名）** 跑加密版 workflow 步骤（从 `.github/workflows/release.yml` 提取并在本地渲染 GitHub 表达式；`RUNNER_TEMP=/tmp/pointa-aab-runnertemp`）：
    - Verify step：exit 0（package/version/jar verified）。
    - Encrypt step（本地测试口令，非真实 secret）：exit 0；artifact 目录**仅** `pointa-global-v1.0.4-vc25.aab.enc`（21,481,152 B）+ `.aab.enc.sha256`；`sha256sum -c` OK；密文 sha256 `376be895…`；明文 fixture sha256 `c221f3a4…`。
    - 右口令解密 exit 0 且 `cmp` 与明文 fixture 一致（round-trip OK）；**错口令 exit 1**；**空/缺口令 exit 1 且未创建 artifact 目录**（fail-closed）；job summary 输出密文/明文 sha256、加密参数、解密示例（含 backtick code fence）正常。
  - `scripts/verify-global-aab.sh` 负路径：未签名 AAB exit 1、wrong versionName exit 1；旧本地 unsigned AAB 哈希见 `work/impl/global-aab-bundle-2026-12-23.log`。
  - 日志：`work/impl/global-aab-bundle-2026-12-23.log`、`work/impl/global-aab-verify-2026-12-23.log`、`work/impl/global-aab-encryption-verify-2026-12-23.log`；未推 tag、未运行 release、未上传 Play、未建 Release。
- 限制：本地只能验证 unsigned 构建与 debug-signed fixture 的脚本/加密往返；真实 release secrets 下的签名 AAB 构建、`jarsigner` 对 release 证书的校验及加密成功只能在授权 tag 触发后确认。

## 5. 限制 / 待老板或合伙人确认

- **`ask-my03glda-rd46z` 待老板选择**：本 PR 默认按加密 artifact 实现；若选 B（不落产物）/ C（私有存储）/ D（明文，不推荐）/ B'（手动 dispatch 回填 1.0.4）本岗按答复调整。
- 老板需在 GitHub 仓库添加 `GLOBAL_AAB_ENCRYPTION_PASSPHRASE` secret 后，下一 tag 才能跑通加密步骤；在设置前不要打用于发布的 tag（否则 job fail-closed，domestic 也不会发布）。
- 给 Play 提交的 tag 应在 #30（Android global 英文）与 #40（B5 隐私入口）等已验收合入 `main` 后；当前 main/dev `178db1a` 尚缺 #30/#40，不能把当前 workflow 产出的包当 Play 提交成品。
- Play Console 上传与生产发布仍需老板授权，不在本 PR 范围；AAB 上传的 Play 凭据绝不进入本 workflow。
