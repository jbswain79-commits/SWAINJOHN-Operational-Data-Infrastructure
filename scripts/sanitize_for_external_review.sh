#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
OUT_DIR="SWAINJOHN_SOP_COMP_004_20261120_REV2_SANITIZED"
ARCHIVE_NAME="${OUT_DIR}.tar.gz"

if [ ! -d "$REPO_ROOT/bridge" ]; then
  echo "[-] ERROR: Expected bridge/ directory inside '$REPO_ROOT'."
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "${OUT_DIR}/bridge/config" "${OUT_DIR}/gateway" "${OUT_DIR}/spatial_exports" "${OUT_DIR}/docker"

# Copy sanitized runtime & policy files
cp -r "${REPO_ROOT}/bridge/"* "${OUT_DIR}/bridge/" 2>/dev/null || true
cp "${REPO_ROOT}/gateway/gateway.py" "${OUT_DIR}/gateway/gateway.py" 2>/dev/null || true
cp "${REPO_ROOT}/spatial_exports/"synthetic_*.geojson "${OUT_DIR}/spatial_exports/" 2>/dev/null || true
cp "${REPO_ROOT}/docker/Dockerfile" "${OUT_DIR}/docker/Dockerfile" 2>/dev/null || true
cp "${REPO_ROOT}/docs/SOP_COMP_004_REV2.md" "${OUT_DIR}/README.md" 2>/dev/null || true

# Strip any private certificates, keys, or runtime logs if present
find "$OUT_DIR" -type f \( -name "*.crt" -o -name "*.key" -o -name "*.pem" -o -name "*.log" -o -name ".env" \) -delete

tar -czf "$ARCHIVE_NAME" "$OUT_DIR"
sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256"

echo "========================================================================"
echo "[+] Sanitized archive created: $(pwd)/${ARCHIVE_NAME}"
echo "[+] SHA-256 checksum saved:    $(cat "${ARCHIVE_NAME}.sha256")"
echo "========================================================================"
