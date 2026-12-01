# demo

## 飞书 MCP 无法打开文档 — 修复说明

常见根因：把知识库链接 `/wiki/<node_token>` 当成 `docx` 的 `document_id` 直接读取。  
正确流程：`wiki.v2.space.getNode` 取 `obj_token` → 再 `docx.raw_content`。

本仓库提供：

1. `tools/feishu-doc-mcp`：本地 MCP（`open_feishu_doc` / `resolve_feishu_doc`），自动处理 wiki→docx
2. `.cursor/mcp.json`：只额外提供 `feishu-doc-mcp`（**不会覆盖**你原来可用的全局 `lark-mcp`）
3. `.cursor/mcp.lark-restored.example.json`：旧版 `lark-mcp` + 新 `feishu-doc-mcp` 并存模板
4. `.cursor/mcp.cloud.example.json`：Cloud Agent HTTP MCP 模板

### 为什么「原来可用，今天更新后用不了」

npm 包 `@larksuiteoapi/lark-mcp` 今天没有发新版（仍是 0.5.1）。  
真正的原因是：项目里一度写入了会覆盖旧配置的 `.cursor/mcp.json`，把原来写死的 `-a/-s` 改成了未设置的 `${env:FEISHU_APP_ID}`，并强制 `--oauth --token-mode user_access_token`。环境变量为空、又没重新 login 时，`lark-mcp` 就会直接起不来/鉴权失败。

当前已改回：项目 MCP **只加** `feishu-doc-mcp`，不再改写你的 `lark-mcp`。

若本机仍异常，把 `~/.cursor/mcp.json` 恢复成：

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

打开知识库文档时优先用：`open_feishu_doc`。

### Cloud Agent

Hosted Cloud Agent **不会**读取本机 `~/.cursor/mcp.json`。请在 [cursor.com/agents](https://cursor.com/agents) 或团队 Dashboard → Plugins & MCPs 添加 HTTP MCP，参考 `.cursor/mcp.cloud.example.json`，并确保 `X-Lark-MCP-Allowed-Tools` 包含 `fetch-doc`。
