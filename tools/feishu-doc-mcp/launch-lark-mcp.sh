#!/usr/bin/env bash
# Cursor-safe launcher for official @larksuiteoapi/lark-mcp.
# Avoids the post-upgrade bug where Cursor's npx resolves into Cursor.app/.../resources/lib.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/find-node.sh"

NPX_BIN="$(require_bin npx)"
NODE_BIN="$(require_bin node)"
export PATH="$(dirname "$NODE_BIN"):$(dirname "$NPX_BIN"):$PATH"
export NPM_CONFIG_PREFIX=""

APP_ID="${FEISHU_APP_ID:-${LARK_APP_ID:-}}"
APP_SECRET="${FEISHU_APP_SECRET:-${LARK_APP_SECRET:-}}"

if [[ -z "$APP_ID" || -z "$APP_SECRET" ]]; then
  echo "缺少 FEISHU_APP_ID / FEISHU_APP_SECRET（或 LARK_APP_ID / LARK_APP_SECRET）" >&2
  exit 1
fi

ARGS=(
  -y
  "@larksuiteoapi/lark-mcp@0.5.1"
  mcp
  -a "$APP_ID"
  -s "$APP_SECRET"
  -m stdio
)

# Optional extras via env:
# FEISHU_LARK_MCP_EXTRA_ARGS='--oauth --token-mode user_access_token'
if [[ -n "${FEISHU_LARK_MCP_EXTRA_ARGS:-}" ]]; then
  # shellcheck disable=SC2206
  EXTRA=( ${FEISHU_LARK_MCP_EXTRA_ARGS} )
  ARGS+=("${EXTRA[@]}")
fi

exec "$NPX_BIN" "${ARGS[@]}"
