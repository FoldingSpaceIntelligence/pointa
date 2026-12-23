# 公网部署 & 开源分发（M5）

目标：两台手机**不在同一个 WiFi**（家里 / 4G）也能连。正式形态需要一个公网可达的信令服务 + TURN。

## 0. 开源与官方服务

原则：**官方地址不写进源码；发布包只保存运行时解码的编码值。**

- 官方发布：GitHub Actions 从 `POINTAT_SERVER_URL` Secret 读取 `wss://` 地址，Gradle 编码为 `DEFAULT_SERVER_URL_OBFUSCATED`，客户端在运行时解码。
- 本地开发：未提供 `POINTAT_SERVER_URL` 时默认地址为空，首次启动让用户填写自己的服务器。
- **编码不是安全边界**：它能避免域名以明文直接出现，但客户端最终必须能恢复地址。
- 对外发布只保留一个 APK；自建服务器是运行时切换能力，不再单独发布自建版 APK。
- 公开仓库提供完整自托管方案，但公司生产域名、TURN 凭据、服务器账号和签名材料不进入仓库。
- 客户端规划和市场版本以 [`PLATFORMS.md`](PLATFORMS.md) 为准；本文只描述 Android 和公开自托管。

## 1. 广州 VPS 一键部署

`infra/docker-compose.public.yml` 会起三个服务：

- **signal**：6 位数字配对 + `/ice`（只暴露给 Caddy）
- **caddy**：自动 HTTPS / `wss://`，反代 WebSocket 和 `/ice`
- **coturn**：TURN，跨 NAT / 4G 兜底（host network）

### 1.1 前置

- Linux VPS（Ubuntu 22.04/24.04），装 Docker + compose 插件
- 域名 A 记录指向 VPS 公网 IP
- **国内服务器 80/443 需要 ICP 备案**；没备案就用香港/新加坡 VPS，或把 Caddy 换到非标端口（App 里 wss 端口可自定义）
- 安全组/ufw 放行：`80/tcp`、`443/tcp`、`3478/tcp+udp`、`49160-49200/udp`

### 1.2 启动

```bash
git clone <你的仓库> point-at
cd point-at/infra
cp .env.example .env
# 编辑 .env：
#   DOMAIN=signal.example.com
#   EXTERNAL_IP=<VPS 公网 IP>
#   TURN_PASSWORD=<强密码>
docker compose -f docker-compose.public.yml up -d --build
docker compose -f docker-compose.public.yml logs -f caddy
```

验证：

```bash
curl https://signal.example.com/health
curl https://signal.example.com/ice
# 应包含 stun:signal.example.com:3478 和 turn:signal.example.com:3478
```

TURN 验证（默认不留存 TURN 访问日志）：

coturn 配置为 `--log-file=/dev/null --simple-log --no-stdout-log`（不保留 TURN 访问日志），
不再通过 `docker logs` 判断是否生效。请用两台手机按 [§5 公网验证](#5-公网验证) 实际走通跨网会话；
`/ice` 返回 TURN 地址且跨网会话成功即 TURN 生效。如排障确需日志，须经运营负责人授权，
临时改回 `--log-file=stdout --simple-log` 并记录保留目的/时长，排障后立即恢复。

## 2. 打包

### 2.1 本地/自建调试版（无官方地址）

```bash
cd android
./gradlew assembleDomesticRelease
# app/build/outputs/apk/domestic/release/app-domestic-release.apk
```

首启会弹窗要求填服务器地址；不填不能进入两个主流程。

### 2.2 官方版（从 GitHub Secret 注入）

只从构建环境读取，不把地址写进源码或公开配置：

```bash
export POINTAT_SERVER_URL='wss://<你的信令域名>'
./gradlew assembleDomesticRelease
```

生成的 `BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED` 会在运行时解码为默认地址；用户仍可长按 logo 修改。`POINTAT_SERVER_URL` 未设置时得到空值，即本地自建版。
正式发布请用自己的 keystore（`android/keystore.properties` 已 gitignore）。

## 3. 免费 / 低成本信令方案（可选）

信令本身是一个常驻 WebSocket 服务，**不一定要买 VPS**，但免费方案各有坑：

| 方案 | 能否跑 WS | 限制 |
|---|---|---|
| GitHub Pages | ❌ | 纯静态 |
| GitHub Actions / Codespaces | ❌ | 不能常驻，临时/定时 |
| Cloudflare Workers + Durable Objects | ✅ | 有免费额度；需把 Node 服务改写成 Worker/DO；国内访问时好时坏；TURN 另配 |
| Deno Deploy | ✅ | 免费；有连接时长/带宽限制；国内一般 |
| Oracle Cloud Always Free (ARM VM) | ✅ | 永久免费额度，能跑 Node + coturn；申请/网络/封号风险 |
| Render / Railway / Koyeb / Fly | ⚠️ | 免费层会休眠/额度有限，长连接不适合 |
| 免费公共 TURN（Metered/Twilio/Cloudflare Calls） | — | 仅 TURN；有免费额度但长期/国内不稳定，不适合正式服务 |

结论：

- **官方服务用广州 VPS** 最稳（信令 + coturn 同机）。
- 开源自建用户可以 BYO：自己的 VPS，或上面的免费 PaaS/Free Tier。
- TURN 是真正的成本项：跨网直连失败时所有音视频都走它，免费 TURN 不适合长期。
- GitHub 只能托管代码/发 Release，不能做信令。

## 4. App 端设置

- 官方包：默认地址已注入，直接能用。
- 自建版：首次启动弹窗填地址；之后可**长按首页 logo**修改。
- 两台手机必须填同一个地址。
- 当前面向用户发布的客户端只有 Android。iOS 已有原生原型，但仍在真机验证、尚未上架；它使用独立的 ReplayKit + 指点镜交互，不能按 Android 悬浮层流程部署或宣称已支持。

## 5. 公网验证

1. 两台手机装同一个包
2. 一台切 4G，一台家里 WiFi
3. 走「我不会 / 我来教」，看屏幕/声音/画笔
4. 跨网会话两端画面/声音/圈画正常 = TURN 生效（默认不保留 coturn 访问日志；不要依赖 `docker logs`）
5. 连不上排查：
   - `/ice` 有没有 TURN
   - 安全组/ufw 是否放行 3478、49160-49200
   - `.env` 的 `DOMAIN/EXTERNAL_IP/TURN_PASSWORD` 和 coturn 参数一致
   - Caddy 证书是否签发（80/443、DNS、备案）

## 6. 注意

- coturn 用 `network_mode: host`，需要 Linux VPS；Mac Docker Desktop 不支持同一套
- TURN 中继消耗 VPS 流量；长期用建议限速/监控
- 国内不要依赖 `stun.l.google.com`；用 coturn 自己的 STUN
- 现在是固定用户名/密码；生产可换 coturn REST 临时凭据
- 真正上线前把“官方服务”和“开源自建”分开运营
