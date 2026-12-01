# demo

Spring Boot demo project.

## 飞书 MCP（网页授权）

本仓库已接入飞书 OpenAPI MCP，使用用户网页 OAuth 授权。

1. 复制 `.env.example` 为 `.env`，填入飞书应用 App ID / App Secret  
2. 在飞书开放平台将重定向 URL 设为 `http://localhost:3000/callback`  
3. 执行 `./scripts/feishu-mcp-login.sh` 完成网页授权  
4. 用 Cursor 打开本仓库，确认 MCP 中 `lark-mcp` 已连接  

完整说明见 [docs/feishu-mcp.md](docs/feishu-mcp.md)。
