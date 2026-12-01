# 重新对接飞书 MCP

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
