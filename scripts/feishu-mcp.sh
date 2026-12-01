#!/usr/bin/env bash
# Start Feishu OpenAPI MCP over stdio with user OAuth (user_access_token).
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
  echo "Copy .env.example to .env and fill credentials, then run scripts/feishu-mcp-login.sh once." >&2
  exit 1
fi

exec npx -y @larksuiteoapi/lark-mcp mcp \
  -a "${FEISHU_APP_ID}" \
  -s "${FEISHU_APP_SECRET}" \
  --oauth \
  --token-mode user_access_token \
  "$@"
