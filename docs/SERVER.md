# 中间服务（Dokploy + Cloudflare）

这是「指点一下」唯一的后端：**6 位数字配对 + SDP/ICE 转发 + TURN 兜底**。不存屏幕内容、不存账号、没有数据库。

真实域名、服务器 IP 和 TURN 凭据属于部署环境配置，不提交到公开仓库。下文统一使用 `SIGNAL_DOMAIN` 与 `TURN_DOMAIN` 两个环境变量。

## 0. 域名 / DNS（Cloudflare）

在 Cloudflare 中建立以下记录，并将真实值保存在 Cloudflare、Dokploy 和本地未提交的 `.env` 中：

| 记录 | 指向 | 代理 |
|---|---|---|
| `SIGNAL_DOMAIN` A | 服务器公网 IP | **DNS only（灰云）** |
| `TURN_DOMAIN` A | 服务器公网 IP | **DNS only（灰云）** |

- `SIGNAL_DOMAIN` 走 Dokploy/Traefik 的 Let's Encrypt，灰云避免 HTTP-01 被 Cloudflare 代理干扰
- `TURN_DOMAIN` 必须灰云：Cloudflare 不代理 TURN 的 UDP/TCP 3478 和 relay 端口
- Cloudflare API 批量建记录（真实值从环境变量读取）：

```bash
export CF_TOKEN=...
export ZONE_ID=...
export IP=...
export SIGNAL_DOMAIN=signal.example.com
export TURN_DOMAIN=turn.example.com

for NAME in "$SIGNAL_DOMAIN" "$TURN_DOMAIN"; do
  curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
    -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
    --data "{\"type\":\"A\",\"name\":\"$NAME\",\"content\":\"$IP\",\"proxied\":false,\"ttl\":120}"
done
```

## 1. signal（Dokploy Application）

在 Dokploy 新建 **Application**：

- Source：Git 仓库
- Build Type：Dockerfile
- Build Path：`server`，Dockerfile：`server/Dockerfile`
- Container Port：`8080`
- Domains：部署环境中配置的 `SIGNAL_DOMAIN`（port 8080，HTTPS 打开；WebSocket 由 Traefik 自动支持）
- Environment：

```dotenv
PORT=8080
ICE_URLS=stun:turn.example.com:3478
TURN_URL=turn:turn.example.com:3478?transport=udp,turn:turn.example.com:3478?transport=tcp
TURN_USERNAME=pointat
TURN_CREDENTIAL=<强密码>
```

把示例中的 `turn.example.com` 换成部署环境里的 `TURN_DOMAIN`。不要把真实值写回本文件或提交到 Git。

部署后验证：

```bash
curl "https://${SIGNAL_DOMAIN}/health"
curl "https://${SIGNAL_DOMAIN}/ice"
# 应包含 stun:${TURN_DOMAIN}:3478 和 turn:...
```

## 2. coturn（Dokploy Compose）

在 Dokploy 新建 **Compose** 应用：

- Source：同一个仓库
- Compose Path：`infra/dokploy/coturn-compose.yml`
- Environment：

```dotenv
EXTERNAL_IP=<服务器公网 IP>
TURN_REALM=<TURN_DOMAIN>
TURN_PASSWORD=<和 signal 的 TURN_CREDENTIAL 一致>
```

部署后检查：

```bash
docker ps | grep coturn
```

TURN 默认不保留访问日志（`--log-file=/dev/null --simple-log --no-stdout-log`，见 `docs/PRIVACY-LOGGING.md`），
因此 `docker logs` 不会出现 relay/allocation 日志；改用下方公网实测验证。排障确需日志时须经运营负责人授权，
临时改回 stdout 并记录目的/时长，排障后立即恢复。

防火墙/安全组放行：`80/tcp`、`443/tcp`、`3478/tcp`、`3478/udp`、`49160-49200/udp`。

## 3. 公网验证

```bash
curl "https://${SIGNAL_DOMAIN}/health"
curl "https://${SIGNAL_DOMAIN}/ice"
# 两台手机：一台 4G、一台 WiFi，走 6 位数字
# 两台手机跨网会话正常（媒体/圈画） = TURN 生效；默认不留存 coturn 访问日志
```

## 4. 官方 APK

```bash
cd android
export POINTAT_SERVER_URL="wss://${SIGNAL_DOMAIN}"
./gradlew assembleDomesticRelease
# app/build/outputs/apk/domestic/release/app-domestic-release.apk
```

安装即用，无需配置服务器；首页长按 logo 仍可临时改地址。公开版仍然是默认空、首启填地址。

## 5. 运维 / 安全

- Dokploy 面板里看部署日志/重启/重新部署；Traefik 自动续证书
- 6 位数字：单次、10 分钟有效；join 限流 10 次/分钟/IP
- 无数据库、无落盘、无账号；重启只影响进行中的配对
- TURN 密码要强，`infra/dokploy/.env` 不要提交
- 公开仓库/公开 APK 不含官方域名；官方包构建时从环境变量注入
- 服务器只转发 SDP/ICE，不碰屏幕内容和音视频

## 6. 排错

| 现象 | 排查 |
|---|---|
| 拿不到 6 位数字 | 手机浏览器打开 `https://${SIGNAL_DOMAIN}/health`；查 DNS/证书/端口 |
| `/ice` 没有 TURN | coturn 环境变量、TURN_PASSWORD 是否一致 |
| 能连上没画面 | coturn 日志看 relay；放行 3478、49160-49200/udp |
| Caddy/Traefik 证书失败 | DNS 是否生效、80/443 是否放行、是否灰云 |
| 局域网能用 4G 不行 | 正常，跨网需要 TURN；确认 `/ice` 公网可达 |
