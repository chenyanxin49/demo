#!/usr/bin/env bash
# 重新对接飞书 MCP：校验凭证，并可选完成用户登录
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

APP_ID="${FEISHU_APP_ID:-${LARK_APP_ID:-}}"
APP_SECRET="${FEISHU_APP_SECRET:-${LARK_APP_SECRET:-}}"
DOMAIN="${FEISHU_DOMAIN:-https://open.feishu.cn}"
DOMAIN="${DOMAIN%/}"

if [[ -z "$APP_ID" || -z "$APP_SECRET" ]]; then
  echo "缺少 FEISHU_APP_ID / FEISHU_APP_SECRET"
  echo "请先导出，例如："
  echo "  export FEISHU_APP_ID=cli_xxx"
  echo "  export FEISHU_APP_SECRET=xxx"
  exit 1
fi

echo "==> 1/3 校验 App 凭证（tenant_access_token）"
RESP="$(curl -sS -X POST "$DOMAIN/open-apis/auth/v3/tenant_access_token/internal" \
  -H 'Content-Type: application/json' \
  -d "{\"app_id\":\"$APP_ID\",\"app_secret\":\"$APP_SECRET\"}")"
CODE="$(node -e "const d=JSON.parse(process.argv[1]); process.stdout.write(String(d.code))" "$RESP")"
if [[ "$CODE" != "0" ]]; then
  echo "凭证无效：$RESP"
  exit 1
fi
echo "OK：tenant_access_token 获取成功"

echo "==> 2/3 检查项目 MCP / 启动器"
if [[ -f "$ROOT/../../.cursor/mcp.json" ]]; then
  echo "OK：找到 .cursor/mcp.json"
else
  echo "WARN：未找到 .cursor/mcp.json"
fi
if [[ -x "$ROOT/launch-lark-mcp.sh" && -x "$ROOT/run.sh" ]]; then
  echo "OK：Cursor 升级规避启动器已就绪"
else
  echo "WARN：启动器缺少可执行权限，尝试 chmod +x"
  chmod +x "$ROOT/launch-lark-mcp.sh" "$ROOT/run.sh" "$ROOT/generate-global-mcp.sh" || true
fi

DO_LOGIN="${1:-}"
if [[ "$DO_LOGIN" == "--login" ]]; then
  echo "==> 3/3 用户身份登录（知识库/个人文档建议执行）"
  echo "请确认开放平台已配置重定向 URL: http://localhost:3000/callback"
  npx -y @larksuiteoapi/lark-mcp login -a "$APP_ID" -s "$APP_SECRET"
  echo "登录完成后，如需强制用户身份，可在 lark-mcp args 中追加："
  echo "  --oauth --token-mode user_access_token"
else
  echo "==> 3/3 跳过用户登录（默认应用身份可用）"
  echo "若要读知识库，请再执行："
  echo "  bash $ROOT/reconnect.sh --login"
fi

echo
echo "对接完成。接下来："
echo "1. Cursor → Settings → MCP，确认 lark-mcp / feishu-doc-mcp 为绿色"
echo "2. 打开 wiki 文档时优先调用 open_feishu_doc"
echo "3. Cloud Agent 请到 cursor.com/agents 按 .cursor/mcp.cloud.example.json 添加 MCP"
