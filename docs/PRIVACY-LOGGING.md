# 隐私口径对齐：官方信令 / TURN 日志（2026-12-23）

## 1. 发现（main=dev 178db1a）

- 已上线隐私政策（`website/privacy.html` L43–44/L48–50；`website/privacy-en.html` L42–43/L47–49）写：
  「官方信令与 TURN 中继服务不留存访问日志；房间配对与连接状态仅在内存中保存，会话结束或超时即删除」。
- 代码事实：
  - `server/src/server.js` L222/L279：`log(\`[signal] connect ${ip} (clients=…)\`)`、`disconnect ${ip}` → 默认 `console.log` 到 stdout（Docker/Dokploy 通常会留存 stdout）。
  - `server/src/server.js` L106/L171/L177：`paired/expired/registered ${id}`（6 位房号）也写 stdout；无时间戳，由宿主日志追加。
  - `infra/coturn.conf.example` L19–20、`infra/dokploy/coturn-compose.yml` L22–23、`infra/docker-compose.public.yml` L60–62：`log-file=stdout`/`--simple-log`（public 还带 `--verbose`）→ TURN 也向 stdout 输出含客户端/relay 信息的日志。
  - `infra/Caddyfile` 无 `log` 指令（默认不写访问日志）——未改。
  - `docs/DEPLOY.md`、`docs/SERVER.md` 原先让运维通过 coturn 日志确认 relay 生效，会与「不留存 TURN 访问日志」口径冲突。
- 本改动只做**代码/配置模板/文档**，**不改已发布隐私政策原文、不部署、不重启生产**；已上线服务仍是旧代码/旧配置，直到 owner 批准部署。

## 2. 最小修复（本 PR）

### A) 信令（`server/src/server.js`）
- `connect` / `disconnect` 日志**去掉客户端 IP**，只保留在线连接数：`[signal] connect (clients=N)` / `[signal] disconnect (clients=N)`。
- 保留：`registered/paired/id expired ${id}`（6 位临时房号 + waiting 计数）、`socket error ${err.message}`、`cwd 启动/关闭`日志；不改配对/信令/房间状态逻辑。
- `join()` 的每 IP 限流仍使用 `req.socket.remoteAddress` 的**内存** `joinAttempts`（60s 窗口 / 10 次；不落盘、不写日志）；`/health`、`/ice` 不含 IP。

### B) TURN（三个配置入口统一）
- `infra/coturn.conf.example`、`infra/dokploy/coturn-compose.yml`、`infra/docker-compose.public.yml` 改为：
  `--log-file=/dev/null --simple-log --no-stdout-log`（public 同时去掉 `--verbose`；示例配置为 `log-file=/dev/null`、`simple-log`、`no-stdout-log`）。
- 依据 coturn 手册（man turnserver）：默认日志同时写 stdout 与日志文件；`--no-stdout-log` 停止 stdout；`--simple-log` 使文件名原样使用，`/dev/null` 丢弃文件日志。部分 coturn 版本对配置文件内 logging 选项不生效，**真正以 compose 命令行参数为准**（官方 Dokploy 使用 `infra/dokploy/coturn-compose.yml`）。
- 文档同步：`docs/DEPLOY.md`、`docs/SERVER.md` 不再要求看 coturn relay/allocation 日志；改为跨网实测（两台手机 4G/WiFi 走通画面/声音/圈画）+ `/health`、`/ice` 验证；若排障确需 TURN 日志，须经运营负责人授权、临时改回 stdout、限定目的/时长，排障后立即恢复。

### C) 测试
- `server/test/pairing.test.js` 新增 2 项：① 连接/断开日志只含计数、**不含 IPv4/IPv6/IPv4-mapped IPv6 地址**，同时 `registered/paired` 房号日志仍在；② 每 IP 10 次 join 限流仍生效（第 11 次 `rate_limited`）。原有 3 项测试保留。
- 本地结果：`npm test` **5 tests / 5 pass / 0 fail**；`node --check server/src/server.js` 通过。

## 3. 改动前后实际日志样例（本地 `127.0.0.1` loopback，非生产）

**改前（origin/dev 178db1a，connect/disconnect 含 IP）：**
```text
[signal] connect 127.0.0.1 (clients=1)
[signal] registered 476148 (waiting=1)
[signal] connect 127.0.0.1 (clients=2)
[signal] paired 476148
[signal] disconnect 127.0.0.1 (clients=1)
[signal] disconnect 127.0.0.1 (clients=0)
```
**改后（本 PR，connect/disconnect 仅计数；房号配对/计数日志保留）：**
```text
[signal] connect (clients=1)
[signal] registered 479531 (waiting=1)
[signal] connect (clients=2)
[signal] paired 479531
[signal] disconnect (clients=1)
[signal] disconnect (clients=0)
```

## 4. 对隐私表述的影响（需 owner/合伙人知情）

1. **部署前**：生产仍运行旧镜像 + 旧 coturn 参数；旧 stdout 仍可能含 IP/TURN 日志，与已上线政策仍不一致。**必须先获批部署新 server 镜像 + 重新部署 coturn Compose**（见 §5），才让官方服务在这两点上符合政策。
2. **部署后信令 stdout**：不含客户端 IP；仍可能被宿主留存的内容 = 6 位临时房号（`registered/paired/expired`）、连接数、socket 错误文本。房号是短时配对码，不含账号/手机号/屏幕/语音/SDP；但若 Docker/Dokploy 默认保留 stdout，房号事件可能留存超过会话。严格说法：
   - 「不留存访问日志（无 IP access log）」成立；「房间配对/连接状态仅在内存」仍成立（状态不落库/文件），但**运行事件日志的宿主留存**需要确认/收紧。
   - **建议二选一（由 owner 决定，均不在本 PR）**：① 官方 signal 容器设 `logging: driver: none`（或极短轮转如 `json-file max-size=1m max-file=1`）并确认 Dokploy 实际生效；② 隐私政策微调为「官方信令/TURN 不留存 IP 访问日志；信令仅输出不含 IP 的最小运行事件（临时房号/连接数），宿主日志按短周期轮转」——改政策原文须 owner 确认与隐私复核。
   - 在 ①/② 落地前，不建议对外把现表述描述为「零日志」。
3. **TURN 关日志的代价**：失去通过 `docker logs` 看 relay/allocation 的排障手段，也失去基于日志的异常中继监控/告警；coturn 的鉴权、端口范围、长期凭据、配额等运行时功能不依赖日志，不受影响。替代：跨网功能实测 + `/health`/`/ice` + 宿主网络指标（如 VPS 流量/连接数，若已部署监控）；排障窗口临时开日志须授权 + 期限。
4. **Caddy**：`infra/Caddyfile` 无 `log` 指令，默认不写访问日志，本次未改；部署后建议复核实际加载的 Caddyfile（OPS）。
5. `joinAttempts` 内存限流仍以 IP 为键 60s，超出即淘汰；不持久化、不输出。若未来做分布式限流/风控需另评隐私影响。

## 5. 部署到官方服务需要的确认（本 PR 不做）

- owner 批准一次**生产部署窗口**：Dokploy signal 应用重建/重启（加载新镜像）+ 重新部署 `infra/dokploy/coturn-compose.yml`（新命令行参数）；期间已建立的会话会断开，需短窗口。
- 部署后验证：`curl https://<signal>/health`、`/ice`；两台真机跨网（4G/WiFi）会话画面/声音/圈画正常；`docker logs` 不再有 coturn 输出、signal 不再出现客户端 IP（可用授权方式抽样确认）。
- 确认 Dokploy/Docker 对 signal 容器的 stdout 留存策略，并按 §4 决定是否调整容器 logging 或政策措辞。
- 本 PR 边界：不推 main/dev、不改隐私政策原文、不部署/不重启生产、不发布。

## 6. 证据

- 代码/配置：`server/src/server.js`、`infra/coturn.conf.example`、`infra/dokploy/coturn-compose.yml`、`infra/docker-compose.public.yml`、`docs/DEPLOY.md`、`docs/SERVER.md`、`server/test/pairing.test.js`。
- 本地测试：`cd server && npm test` → 5 tests pass（见构建/测试日志 `work/impl/privacy-log-align-2026-12-23.log`）；改动前后日志样例见上（本地 loopback 实际输出）。
