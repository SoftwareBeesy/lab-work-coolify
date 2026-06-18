#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${DOMAIN:-www.beesy.ia.br}"
COOLIFY_PROXY_DIR="${COOLIFY_PROXY_DIR:-/data/coolify/proxy}"
PREVIOUS_CONTAINER="${PREVIOUS_CONTAINER:-meappmail_laravel_app}"
ROUTE_FILE="${COOLIFY_PROXY_DIR}/dynamic/beesy-coolify-admin.yml"

if [ -f "$ROUTE_FILE" ]; then
  rm -f "$ROUTE_FILE"
fi

if [ -f "${COOLIFY_PROXY_DIR}/docker-compose.yml" ]; then
  cd "$COOLIFY_PROXY_DIR"
  docker compose down
fi

if [ -n "$PREVIOUS_CONTAINER" ]; then
  docker start "$PREVIOUS_CONTAINER" || true
fi

echo "Rollback solicitado para ${DOMAIN}. Valide o serviço desejado antes de concluir."
