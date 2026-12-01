# demo

## 飞书 MCP 无法打开文档 — 修复说明

常见根因：把知识库链接 `/wiki/<node_token>` 当成 `docx` 的 `document_id` 直接读取。  
正确流程：`wiki.v2.space.getNode` 取 `obj_token` → 再 `docx.raw_content`。

本仓库提供：

1. `tools/feishu-doc-mcp`：本地 MCP，工具名 `open_feishu_doc` / `resolve_feishu_doc`
2. `.cursor/mcp.json`：Cursor 项目 MCP 配置（用户身份 + 文档工具集）
3. `.cursor/mcp.cloud.example.json`：Cloud Agent 可用的飞书远程 HTTP MCP 示例

### 本地 Cursor

```bash
cd tools/feishu-doc-mcp && npm install
export FEISHU_APP_ID=...
export FEISHU_APP_SECRET=...
# 知识库建议再配：
export FEISHU_USER_ACCESS_TOKEN=...
# 或：
npx -y @larksuiteoapi/lark-mcp login -a "$FEISHU_APP_ID" -s "$FEISHU_APP_SECRET"
```

应用需开通（用户身份优先）：`docx:document` / `docx:document:readonly`、`wiki:wiki` / `wiki:wiki:readonly`。  
重定向 URL 增加：`http://localhost:3000/callback`。

### Cloud Agent

Hosted Cloud Agent **不会**读取本机 `~/.cursor/mcp.json`。请在 [cursor.com/agents](https://cursor.com/agents) 或团队 Dashboard → Plugins & MCPs 添加 HTTP MCP，参考 `.cursor/mcp.cloud.example.json`，并确保 `X-Lark-MCP-Allowed-Tools` 包含 `fetch-doc`。
