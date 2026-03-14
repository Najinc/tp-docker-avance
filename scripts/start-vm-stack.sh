#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <vm-app|vm-logging|vm-monitoring>"
  exit 1
fi

TARGET="$1"

create_network() {
  if ! docker network inspect traefik_default >/dev/null 2>&1; then
    docker network create traefik_default
  fi
}

case "$TARGET" in
  vm-app)
    create_network
    docker compose --env-file vm-app/.env -f vm-app/traefik/docker-compose.yml up -d
    docker compose --env-file vm-app/.env -f vm-app/wordpress/docker-compose.yml up -d
    docker compose --env-file vm-app/.env -f vm-app/keycloak/docker-compose.yml up -d
    docker compose --env-file vm-app/.env -f vm-app/filebeat/docker-compose.yml up -d
    ;;
  vm-logging)
    create_network
    docker compose --env-file vm-logging/.env -f vm-logging/traefik/docker-compose.yml up -d
    docker compose --env-file vm-logging/.env -f vm-logging/elk/docker-compose.yml up -d
    ;;
  vm-monitoring)
    create_network
    docker compose --env-file vm-monitoring/.env -f vm-monitoring/traefik/docker-compose.yml up -d
    docker compose --env-file vm-monitoring/.env -f vm-monitoring/uptime-kuma/docker-compose.yml up -d
    ;;
  *)
    echo "Target invalide: $TARGET"
    exit 1
    ;;
esac

echo "[OK] Stack ${TARGET} démarrée"
