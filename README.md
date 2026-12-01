# demo

## 飞书 MCP（授权模式，兼容 Cursor 升级）

和以前一样走 **OAuth 授权模式**（`--oauth` + `user_access_token`）。  
Cursor 升级后唯一额外变化：不要再让 Cursor 直接跑 `npx`，改用仓库启动器。

```bash
# App ID/Secret 填你以前 mcp.json 里的那一对
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx

# 1) 浏览器授权（和以前 login 一样）
bash tools/feishu-doc-mcp/reconnect.sh

# 2) 生成可粘贴的全局 MCP 配置（已含 --oauth）
bash tools/feishu-doc-mcp/generate-global-mcp.sh
# 合并进 ~/.cursor/mcp.json 后，完全退出并重启 Cursor
```

详细说明：`tools/feishu-doc-mcp/RECONNECT.md`
