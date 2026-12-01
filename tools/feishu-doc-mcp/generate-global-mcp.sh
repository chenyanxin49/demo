#!/usr/bin/env bash
# 生成授权模式（--oauth）的 ~/.cursor mcp 配置，并用 bash 启动器规避 Cursor 升级 bug。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/find-node.sh"

APP_ID="${FEISHU_APP_ID:-${LARK_APP_ID:-}}"
APP_SECRET="${FEISHU_APP_SECRET:-${LARK_APP_SECRET:-}}"
OUT="${1:-$HOME/.cursor/mcp.feishu.generated.json}"

if [[ -z "$APP_ID" || -z "$APP_SECRET" ]]; then
  echo "用法（App ID/Secret 填你以前 mcp.json 里的那一对）："
  echo "  export FEISHU_APP_ID=cli_xxx"
  echo "  export FEISHU_APP_SECRET=xxx"
  echo "  bash tools/feishu-doc-mcp/generate-global-mcp.sh"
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
        "FEISHU_LARK_MCP_OAUTH": "1",
        "NPM_CONFIG_PREFIX": ""
      }
    },
    "feishu-doc-mcp": {
      "command": "bash",
      "args": ["$DOC_RUNNER"],
      "env": {
        "FEISHU_APP_ID": "$APP_ID",
        "FEISHU_APP_SECRET": "$APP_SECRET",
        "FEISHU_TOKEN_MODE": "auto",
        "FEISHU_DOMAIN": "https://open.feishu.cn",
        "NPM_CONFIG_PREFIX": ""
      }
    }
  }
}
EOF

echo "已生成授权模式配置: $OUT"
echo
echo "和以前一样，还需要浏览器授权一次："
echo "  bash $ROOT/reconnect.sh"
echo
echo "然后把 $OUT 合并进 ~/.cursor/mcp.json，完全退出并重启 Cursor。"
