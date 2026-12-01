#!/usr/bin/env bash
# Cursor-safe launcher for official @larksuiteoapi/lark-mcp (OAuth / 授权模式).
# Same usage as before: --oauth + user_access_token.
# Only extra: avoid Cursor upgrade bug where bare npx hits Cursor.app/.../resources/lib.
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
  echo "缺少 FEISHU_APP_ID / FEISHU_APP_SECRET（mcp.json 里的 -a/-s，和以前一样）" >&2
  exit 1
fi

# 默认走以前的授权模式；若只要应用身份：FEISHU_LARK_MCP_OAUTH=0
OAUTH_MODE="${FEISHU_LARK_MCP_OAUTH:-1}"

ARGS=(
  -y
  "@larksuiteoapi/lark-mcp@0.5.1"
  mcp
  -a "$APP_ID"
  -s "$APP_SECRET"
  -m stdio
)

if [[ "$OAUTH_MODE" != "0" ]]; then
  ARGS+=(--oauth --token-mode user_access_token)
fi

if [[ -n "${FEISHU_LARK_MCP_EXTRA_ARGS:-}" ]]; then
  # shellcheck disable=SC2206
  EXTRA=( ${FEISHU_LARK_MCP_EXTRA_ARGS} )
  ARGS+=("${EXTRA[@]}")
fi

exec "$NPX_BIN" "${ARGS[@]}"
