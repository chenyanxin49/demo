# demo

## 飞书 MCP（Cursor 升级后修复 + 重连）

详细步骤：`tools/feishu-doc-mcp/RECONNECT.md`

### 本机能做的最快修复

```bash
export FEISHU_APP_ID=cli_xxx          # 你原来可用的 App ID
export FEISHU_APP_SECRET=xxx          # 你原来可用的 App Secret
bash tools/feishu-doc-mcp/generate-global-mcp.sh
bash tools/feishu-doc-mcp/reconnect.sh
```

然后把生成的 `~/.cursor/mcp.feishu.generated.json` 合并进 `~/.cursor/mcp.json`，**完全退出并重启 Cursor**。

项目 `.cursor/mcp.json` 已改为通过 bash 启动器运行（避开 Cursor 新版 `npx` 路径 bug）：

- `lark-mcp` → `tools/feishu-doc-mcp/launch-lark-mcp.sh`
- `feishu-doc-mcp` → `tools/feishu-doc-mcp/run.sh`（wiki 链接先解析再读）

### Cloud Agent

按 `.cursor/mcp.cloud.example.json` 在 [cursor.com/agents](https://cursor.com/agents) 添加 MCP，并配置 Secrets。
