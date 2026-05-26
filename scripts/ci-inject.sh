#!/usr/bin/env bash
# CI helper: create src-tauri/.env from TAURI_PORTAL_KEY and optional TAURI_API_BASE
set -euo pipefail
if [ -z "${TAURI_PORTAL_KEY:-}" ]; then
  echo "ERROR: TAURI_PORTAL_KEY is not set in CI environment." >&2
  exit 1
fi
mkdir -p "$(dirname "src-tauri/.env")"
cat > src-tauri/.env <<EOF
# Injected by CI
TAURI_PORTAL_KEY=${TAURI_PORTAL_KEY}
TAURI_API_BASE=${TAURI_API_BASE:-https://inkai-api.sneppec97.workers.dev}
EOF
echo "Created src-tauri/.env (CI injection)."
