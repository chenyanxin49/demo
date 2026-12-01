#!/usr/bin/env bash
# 授权模式重连：和以前一样，浏览器授权一次即可。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
source "$ROOT/lib/find-node.sh"

APP_ID="${FEISHU_APP_ID:-${LARK_APP_ID:-}}"
APP_SECRET="${FEISHU_APP_SECRET:-${LARK_APP_SECRET:-}}"
DOMAIN="${FEISHU_DOMAIN:-https://open.feishu.cn}"
DOMAIN="${DOMAIN%/}"

NPX_BIN="$(require_bin npx)"
NODE_BIN="$(require_bin node)"
export PATH="$(dirname "$NODE_BIN"):$(dirname "$NPX_BIN"):$PATH"
export NPM_CONFIG_PREFIX=""

if [[ -z "$APP_ID" || -z "$APP_SECRET" ]]; then
  echo "请先准备和以前 mcp.json 里一样的 App ID / Secret："
  echo "  export FEISHU_APP_ID=cli_xxx"
  echo "  export FEISHU_APP_SECRET=xxx"
  echo "然后执行："
  echo "  bash tools/feishu-doc-mcp/reconnect.sh"
  exit 1
fi

echo "==> 1/2 校验应用凭证"
RESP="$(curl -sS -X POST "$DOMAIN/open-apis/auth/v3/tenant_access_token/internal" \
  -H 'Content-Type: application/json' \
  -d "{\"app_id\":\"$APP_ID\",\"app_secret\":\"$APP_SECRET\"}")"
CODE="$("$NODE_BIN" -e "const d=JSON.parse(process.argv[1]); process.stdout.write(String(d.code))" "$RESP")"
if [[ "$CODE" != "0" ]]; then
  echo "凭证无效：$RESP"
  exit 1
fi
echo "OK"

echo "==> 2/2 浏览器授权登录（OAuth，和以前一样）"
echo "请确认开放平台重定向 URL 含: http://localhost:3000/callback"
"$NPX_BIN" -y "@larksuiteoapi/lark-mcp@0.5.1" login -a "$APP_ID" -s "$APP_SECRET"

chmod +x "$ROOT/launch-lark-mcp.sh" "$ROOT/run.sh" "$ROOT/generate-global-mcp.sh" 2>/dev/null || true

echo
echo "授权完成。和以前一样："
echo "1) mcp 使用 --oauth --token-mode user_access_token（启动器已默认开启）"
echo "2) 完全退出并重启 Cursor，让 MCP 重新拉起"
echo "3) Settings → MCP 里 lark-mcp 变绿即可"
echo
echo "若还没生成/更新本地配置，可执行："
echo "  bash tools/feishu-doc-mcp/generate-global-mcp.sh"
