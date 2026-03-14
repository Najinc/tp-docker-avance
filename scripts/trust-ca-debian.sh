#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: sudo $0 <path/to/ca.crt>"
  exit 1
fi

CA_SRC="$1"
CA_DST="/usr/local/share/ca-certificates/tp-infra-local-ca.crt"

cp "$CA_SRC" "$CA_DST"
update-ca-certificates

echo "[OK] CA installée et trustée: $CA_DST"
