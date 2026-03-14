#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <vm-app|vm-logging|vm-monitoring>"
  exit 1
fi

TARGET="$1"
CERT_DIR="${TARGET}/certs"
CA_DIR="docs/ca"

case "$TARGET" in
  vm-app)
    CNF_FILE="${CERT_DIR}/traefik.cnf"
    ;;
  vm-logging)
    CNF_FILE="${CERT_DIR}/vm2-traefik.cnf"
    ;;
  vm-monitoring)
    CNF_FILE="${CERT_DIR}/vm3-traefik.cnf"
    ;;
  *)
    echo "Target invalide: $TARGET"
    exit 1
    ;;
esac

if [ ! -f "$CNF_FILE" ]; then
  echo "Fichier CNF introuvable: $CNF_FILE"
  exit 1
fi

mkdir -p "$CA_DIR" "$CERT_DIR"

if [ ! -f "${CA_DIR}/ca.key" ] || [ ! -f "${CA_DIR}/ca.crt" ]; then
  echo "[+] Génération de la CA locale..."
  openssl genrsa -out "${CA_DIR}/ca.key" 4096
  openssl req -x509 -new -nodes -key "${CA_DIR}/ca.key" -sha256 -days 3650 \
    -out "${CA_DIR}/ca.crt" -subj "/C=FR/O=TP-INFRA/CN=tp-infra-local-ca"
fi

echo "[+] Génération certificat pour ${TARGET}"
openssl genrsa -out "${CERT_DIR}/traefik.key" 2048
openssl req -new -key "${CERT_DIR}/traefik.key" -out "${CERT_DIR}/traefik.csr" -config "$CNF_FILE"
openssl x509 -req -in "${CERT_DIR}/traefik.csr" -CA "${CA_DIR}/ca.crt" -CAkey "${CA_DIR}/ca.key" \
  -CAcreateserial -out "${CERT_DIR}/traefik.crt" -days 825 -sha256 \
  -extensions req_ext -extfile "$CNF_FILE"

echo "[OK] Certificats générés dans ${CERT_DIR}"
