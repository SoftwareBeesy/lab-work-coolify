#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${DOMAIN:-www.beesy.ia.br}"
COOLIFY_PROXY_DIR="${COOLIFY_PROXY_DIR:-/data/coolify/proxy}"
PREVIOUS_CONTAINER="${PREVIOUS_CONTAINER:-meappmail_laravel_app}"
BACKUP_ROOT="${BACKUP_ROOT:-/root/beesy_domain_coolify_backups}"
COOLIFY_INTERNAL_URL="${COOLIFY_INTERNAL_URL:-http://coolify:8080}"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP_DIR="${BACKUP_ROOT}/${TS}"
DYNAMIC_DIR="${COOLIFY_PROXY_DIR}/dynamic"
ROUTE_FILE="${DYNAMIC_DIR}/beesy-coolify-admin.yml"

require_command() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Comando obrigatório ausente: $1" >&2
    exit 1
  }
}

require_command docker
require_command ss

mkdir -p "$BACKUP_DIR" "$DYNAMIC_DIR"

echo "Backup em: $BACKUP_DIR"
docker ps --format 'table {{.Names}}	{{.Image}}	{{.Ports}}	{{.Status}}' > "${BACKUP_DIR}/docker_ps_before.txt"
ss -ltnp > "${BACKUP_DIR}/ss_before.txt" || true

if [ -f "${COOLIFY_PROXY_DIR}/docker-compose.yml" ]; then
  cp -a "${COOLIFY_PROXY_DIR}/docker-compose.yml" "${BACKUP_DIR}/docker-compose.yml.proxy.before"
else
  echo "Arquivo não encontrado: ${COOLIFY_PROXY_DIR}/docker-compose.yml" >&2
  exit 1
fi

if [ -d "$DYNAMIC_DIR" ]; then
  cp -a "$DYNAMIC_DIR" "${BACKUP_DIR}/dynamic.before"
fi

cat > "$ROUTE_FILE" <<EOF_TRAEFIK
http:
  routers:
    beesy-coolify-http:
      rule: "Host(\`${DOMAIN}\`)"
      entryPoints:
        - http
      service: beesy-coolify-service
  services:
    beesy-coolify-service:
      loadBalancer:
        servers:
          - url: "${COOLIFY_INTERNAL_URL}"
EOF_TRAEFIK

if [ -n "$PREVIOUS_CONTAINER" ] && docker ps --format '{{.Names}}' | grep -qx "$PREVIOUS_CONTAINER"; then
  docker inspect "$PREVIOUS_CONTAINER" > "${BACKUP_DIR}/${PREVIOUS_CONTAINER}.inspect.before.json" || true
  docker stop "$PREVIOUS_CONTAINER"
fi

cd "$COOLIFY_PROXY_DIR"
docker compose up -d

docker ps --format 'table {{.Names}}	{{.Image}}	{{.Ports}}	{{.Status}}' > "${BACKUP_DIR}/docker_ps_after.txt"
ss -ltnp > "${BACKUP_DIR}/ss_after.txt" || true

echo "Aplicado. Valide com: curl -sSIL http://${DOMAIN}/login"
echo "Backup: $BACKUP_DIR"
