#!/usr/bin/env bash
# Web OAuth login for Feishu MCP (opens / prints authorize URL, callback on :3000).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "${ROOT}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${ROOT}/.env"
  set +a
fi

if [[ -z "${FEISHU_APP_ID:-}" || -z "${FEISHU_APP_SECRET:-}" ]]; then
  echo "Missing FEISHU_APP_ID / FEISHU_APP_SECRET." >&2
  echo "Copy .env.example to .env and fill credentials first." >&2
  exit 1
fi

echo "Starting Feishu web OAuth login..."
echo "Ensure the app redirect URL includes: http://localhost:3000/callback"
echo "Open the printed authorize URL within 60 seconds and click Authorize."
echo

exec npx -y @larksuiteoapi/lark-mcp login \
  -a "${FEISHU_APP_ID}" \
  -s "${FEISHU_APP_SECRET}" \
  "$@"
