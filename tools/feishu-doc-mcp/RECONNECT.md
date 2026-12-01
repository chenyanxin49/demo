# 重新对接飞书 MCP

## Cursor 升级后 lark-mcp 突然不可用（最常见）

Cursor 新版本有已知问题：用 `npx` 启动 MCP 时，npm 会错误指向  
`/Applications/Cursor.app/Contents/Resources/app/resources/lib`，导致 MCP 红灯/断开。  
**lark-mcp 包本身没坏**，是 Cursor 启动 `npx` 的方式变了。

### 修复（二选一，推荐都加上）

1. 在 `~/.cursor/mcp.json` 的 `lark-mcp` 里加：

```json
"env": { "NPM_CONFIG_PREFIX": "" }
```

2. 把 `command` 从 `npx` 改成系统绝对路径（终端执行 `command -v npx` 查看）：

```json
{
  "mcpServers": {
    "lark-mcp": {
      "command": "/usr/local/bin/npx",
      "args": ["-y", "@larksuiteoapi/lark-mcp", "mcp", "-a", "cli_xxx", "-s", "xxx", "-m", "stdio"],
      "env": { "NPM_CONFIG_PREFIX": "" }
    }
  }
}
```

然后 **完全退出并重启 Cursor**（不是只关窗口）。  
可在 Output → `MCP Logs` 确认是否还有 `resources/lib` / `ENOENT`。

参考模板：`.cursor/mcp.cursor-upgrade-fix.example.json`

## 本地 Cursor（推荐）

1. 写入凭证（用你原来可用的 App ID / Secret）：

```bash
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx
```

2. 校验并对接：

```bash
bash tools/feishu-doc-mcp/reconnect.sh
# 需要读知识库时：
bash tools/feishu-doc-mcp/reconnect.sh --login
```

3. 重启 Cursor MCP（Settings → MCP → 刷新 / 开关一次）

项目已启用两个服务：

| 名称 | 作用 |
| --- | --- |
| `lark-mcp` | 官方飞书 OpenAPI MCP（与原先用法一致） |
| `feishu-doc-mcp` | 正确打开 wiki/docx（先解析 node_token） |

## Cloud Agent

1. 在 Cloud Agent / 环境 Secrets 中添加：`FEISHU_APP_ID`、`FEISHU_APP_SECRET`（可选 `FEISHU_USER_ACCESS_TOKEN`）
2. 打开 [cursor.com/agents](https://cursor.com/agents) → MCP，按 `.cursor/mcp.cloud.example.json` 添加：
   - 推荐 HTTP：`https://mcp.feishu.cn/mcp`（Header 含 `X-Lark-MCP-UAT`，Allowed-Tools 必须含 `fetch-doc`）
   - 或 stdio：`lark-mcp` / `feishu-doc-mcp`

## 应用后台检查

- 权限：`docx:document` / `wiki:wiki`（按需 readonly）
- 安全设置重定向 URL：`http://localhost:3000/callback`
- 应用已发布 / 可用范围内包含你自己
