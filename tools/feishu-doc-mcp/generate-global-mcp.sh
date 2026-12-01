#!/usr/bin/env bash
# Generate a ready-to-paste ~/.cursor/mcp.json that survives Cursor upgrades.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$ROOT/../.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/find-node.sh"

APP_ID="${FEISHU_APP_ID:-${LARK_APP_ID:-}}"
APP_SECRET="${FEISHU_APP_SECRET:-${LARK_APP_SECRET:-}}"
OUT="${1:-$HOME/.cursor/mcp.feishu.generated.json}"

if [[ -z "$APP_ID" || -z "$APP_SECRET" ]]; then
  echo "用法："
  echo "  export FEISHU_APP_ID=cli_xxx"
  echo "  export FEISHU_APP_SECRET=xxx"
  echo "  bash tools/feishu-doc-mcp/generate-global-mcp.sh [输出路径]"
  exit 1
fi

mkdir -p "$(dirname "$OUT")"
LAUNCHER="$ROOT/launch-lark-mcp.sh"
DOC_RUNNER="$ROOT/run.sh"

cat >"$OUT" <<EOF
{
  "mcpServers": {
    "lark-mcp": {
      "command": "bash",
      "args": ["$LAUNCHER"],
      "env": {
        "FEISHU_APP_ID": "$APP_ID",
        "FEISHU_APP_SECRET": "$APP_SECRET",
        "NPM_CONFIG_PREFIX": ""
      }
    },
    "feishu-doc-mcp": {
      "command": "bash",
      "args": ["$DOC_RUNNER"],
      "env": {
        "FEISHU_APP_ID": "$APP_ID",
        "FEISHU_APP_SECRET": "$APP_SECRET",
        "FEISHU_USER_ACCESS_TOKEN": "${FEISHU_USER_ACCESS_TOKEN:-}",
        "FEISHU_TOKEN_MODE": "auto",
        "FEISHU_DOMAIN": "https://open.feishu.cn",
        "NPM_CONFIG_PREFIX": ""
      }
    }
  }
}
EOF

echo "已生成: $OUT"
echo
echo "下一步："
echo "1) 备份后合并到 ~/.cursor/mcp.json（或直接替换其中的 lark-mcp 段）"
echo "2) 完全退出并重启 Cursor"
echo "3) Settings → MCP 确认 lark-mcp / feishu-doc-mcp 变绿"
echo
echo "仓库项目配置也可直接用: $REPO_ROOT/.cursor/mcp.json"
