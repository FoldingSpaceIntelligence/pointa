#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  echo "缺少 .env：先 cp .env.example .env 并填写 DOMAIN / EXTERNAL_IP / TURN_PASSWORD"
  exit 1
fi

DOMAIN=$(grep -E '^DOMAIN=' .env | cut -d= -f2- | tr -d '[:space:]')
EXTERNAL_IP=$(grep -E '^EXTERNAL_IP=' .env | cut -d= -f2- | tr -d '[:space:]')
TURN_PASSWORD=$(grep -E '^TURN_PASSWORD=' .env | cut -d= -f2- | tr -d '[:space:]')

if [ -z "$DOMAIN" ] || [ -z "$EXTERNAL_IP" ] || [ -z "$TURN_PASSWORD" ]; then
  echo ".env 不完整：DOMAIN / EXTERNAL_IP / TURN_PASSWORD 都要填"
  exit 1
fi

echo "==> 部署 $DOMAIN ($EXTERNAL_IP)"
docker compose -f docker-compose.public.yml up -d --build
docker compose -f docker-compose.public.yml ps

echo "==> 等待 Caddy 证书..."
for i in $(seq 1 20); do
  if curl -fsS --max-time 3 "https://${DOMAIN}/health" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

echo "==> /health"
curl -fsS "https://${DOMAIN}/health" && echo
echo "==> /ice"
curl -fsS "https://${DOMAIN}/ice" && echo
echo "==> OK：App 填 wss://${DOMAIN}（或官方包注入）"
echo "==> TURN 日志：docker compose -f docker-compose.public.yml logs -f coturn"
