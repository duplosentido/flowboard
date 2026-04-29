#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# ── 1. Python venv + agent deps ──────────────────────────────────────────────
if [ ! -d agent/.venv ]; then
  echo "▸ Creating Python venv…"
  python3 -m venv agent/.venv
fi
echo "▸ Installing agent dependencies…"
agent/.venv/bin/pip install -q -e agent/

# ── 2. Frontend build ────────────────────────────────────────────────────────
if [ ! -d frontend/node_modules ]; then
  echo "▸ Installing frontend dependencies…"
  cd frontend && npm install --silent && cd ..
fi

if [ ! -d frontend/dist ] || [ frontend/src -nt frontend/dist ]; then
  echo "▸ Building frontend…"
  cd frontend && npx vite build && cd ..
fi

# ── 3. Start agent (serves API + static frontend) ────────────────────────────
echo "▸ Starting Flowboard on port ${FLOWBOARD_HTTP_PORT:-8100}…"
exec agent/.venv/bin/uvicorn flowboard.main:app \
  --host 0.0.0.0 \
  --port "${FLOWBOARD_HTTP_PORT:-8100}" \
  --timeout-graceful-shutdown 2
