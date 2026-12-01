# demo

## 飞书 MCP 无法打开文档 — 修复说明

常见根因：把知识库链接 `/wiki/<node_token>` 当成 `docx` 的 `document_id` 直接读取。  
正确流程：`wiki.v2.space.getNode` 取 `obj_token` → 再 `docx.raw_content`。

本仓库提供：

1. `tools/feishu-doc-mcp`：本地 MCP（`open_feishu_doc` / `resolve_feishu_doc`），自动处理 wiki→docx
2. `.cursor/mcp.json`：项目级新配置 = `feishu-doc-mcp` + 官方 `lark-mcp`（`--oauth` + `user_access_token` + 文档工具）
3. `.cursor/mcp.global.example.json`：可粘贴到本机 `~/.cursor/mcp.json` 的模板
4. `.cursor/mcp.cloud.example.json`：Cloud Agent HTTP MCP 模板

### 本地 Cursor（把旧配置迁到新方法）

旧配置通常是：

```json
{
  "mcpServers": {
    "lark-mcp": {
      "command": "npx",
      "args": ["-y", "@larksuiteoapi/lark-mcp", "mcp", "-a", "cli_xxx", "-s", "xxx"]
    }
  }
}
```

改为使用本仓库 `.cursor/mcp.json`（已按新方法写好），并导出原 App 凭证：

```bash
export FEISHU_APP_ID=cli_xxx          # 用你旧 mcp.json 里的 -a
export FEISHU_APP_SECRET=xxx          # 用你旧 mcp.json 里的 -s
npx -y @larksuiteoapi/lark-mcp login -a "$FEISHU_APP_ID" -s "$FEISHU_APP_SECRET"
```

应用需开通（用户身份优先）：`docx:document` / `docx:document:readonly`、`wiki:wiki` / `wiki:wiki:readonly`。  
重定向 URL 增加：`http://localhost:3000/callback`。

打开知识库文档时优先用工具：`open_feishu_doc`。

### Cloud Agent

Hosted Cloud Agent **不会**读取本机 `~/.cursor/mcp.json`。请在 [cursor.com/agents](https://cursor.com/agents) 或团队 Dashboard → Plugins & MCPs 添加 HTTP MCP，参考 `.cursor/mcp.cloud.example.json`，并确保 `X-Lark-MCP-Allowed-Tools` 包含 `fetch-doc`。
