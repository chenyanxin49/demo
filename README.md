# demo

## 飞书 MCP 重新对接

详细步骤见：`tools/feishu-doc-mcp/RECONNECT.md`

```bash
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx
bash tools/feishu-doc-mcp/reconnect.sh
# 知识库场景再执行：
bash tools/feishu-doc-mcp/reconnect.sh --login
```

项目 `.cursor/mcp.json` 同时启用：

- `lark-mcp`：官方飞书 MCP（与原先 `-a/-s` 用法一致）
- `feishu-doc-mcp`：正确打开 wiki/docx（先解析 node_token）

Cloud Agent 请按 `.cursor/mcp.cloud.example.json` 在 [cursor.com/agents](https://cursor.com/agents) 添加 MCP，并配置 Secrets。
