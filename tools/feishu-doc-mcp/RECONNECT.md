# 重新对接飞书 MCP

## Cursor 升级后 lark-mcp 突然不可用（最常见）

Cursor 新版本已知问题：直接用 `npx` 启动 MCP 时，npm 会错误指向  
`/Applications/Cursor.app/Contents/Resources/app/resources/lib`，导致 MCP 红灯/断开。  
**lark-mcp 包本身没坏**。

本仓库已用 **bash 启动器**绕过该问题：

- `launch-lark-mcp.sh`：自动找系统 Node/npx，清空 `NPM_CONFIG_PREFIX`，再启动官方 lark-mcp
- `run.sh`：同样用系统 Node 启动 `feishu-doc-mcp`

### 一键生成可粘贴的全局配置

```bash
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx
bash tools/feishu-doc-mcp/generate-global-mcp.sh
# 默认输出 ~/.cursor/mcp.feishu.generated.json
```

把生成内容合并进 `~/.cursor/mcp.json`，然后**完全退出并重启 Cursor**。  
在 Output → `MCP Logs` 确认不再出现 `resources/lib` / `ENOENT`。

## 校验凭证

```bash
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx
bash tools/feishu-doc-mcp/reconnect.sh
# 知识库/个人文档：
bash tools/feishu-doc-mcp/reconnect.sh --login
```

## MCP 挂了时的 CLI 兜底读文档

```bash
export FEISHU_APP_ID=cli_xxx
export FEISHU_APP_SECRET=xxx
node tools/feishu-doc-mcp/open-doc.mjs 'https://xxx.feishu.cn/wiki/XXXX'
```

## 服务说明

| 名称 | 作用 |
| --- | --- |
| `lark-mcp` | 官方飞书 OpenAPI MCP |
| `feishu-doc-mcp` | 正确打开 wiki/docx（先解析 node_token） |

## Cloud Agent

Hosted Cloud Agent **不读**本机 `~/.cursor/mcp.json`。请到 [cursor.com/agents](https://cursor.com/agents)：

1. 添加 Secrets：`FEISHU_APP_ID`、`FEISHU_APP_SECRET`（可选 `FEISHU_USER_ACCESS_TOKEN`）
2. 按 `.cursor/mcp.cloud.example.json` 添加 HTTP MCP：`https://mcp.feishu.cn/mcp`  
   Header 需含 `X-Lark-MCP-UAT`，Allowed-Tools 必须含 `fetch-doc`

## 应用后台检查

- 权限：`docx:document` / `wiki:wiki`（按需 readonly）
- 重定向 URL：`http://localhost:3000/callback`
- 应用已发布，可用范围包含你自己
