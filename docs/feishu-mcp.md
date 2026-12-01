# 飞书 MCP（网页授权）

本仓库通过 `@larksuiteoapi/lark-mcp` 对接飞书 OpenAPI MCP，使用**用户网页授权**拿到 `user_access_token`，以当前用户身份调用文档、消息等能力。

## 前置条件

1. 安装 Node.js **≥ 20**
2. 在 [飞书开放平台](https://open.feishu.cn/app) 创建企业自建应用，记下 App ID / App Secret
3. 按业务开通权限（消息、云文档、多维表格等）；默认工具集通常需要：

   ```text
   im:chat:create, im:chat, im:message, wiki:wiki, wiki:wiki:readonly, docx:document, bitable:app, drive:drive, docs:document:import, contact:user.id:readonly
   ```

4. **安全设置 → 重定向 URL** 添加：

   ```text
   http://localhost:3000/callback
   ```

5. 若后台有「刷新 user_access_token」开关，请打开；然后发布应用版本

## 配置凭证

```bash
cp .env.example .env
# 编辑 .env，填入 FEISHU_APP_ID / FEISHU_APP_SECRET
```

`.env` 已加入 `.gitignore`，不要提交密钥。

## 网页授权（必须先做一次）

```bash
chmod +x scripts/feishu-mcp-login.sh scripts/feishu-mcp.sh
./scripts/feishu-mcp-login.sh
```

终端会打印授权 URL（或自动打开浏览器）。在 **60 秒内**完成授权；成功后显示 `success`。令牌保存在本机，供后续 MCP 进程刷新使用。

新增用户身份权限并重新发版后，需要再执行一次登录。

## Cursor 接入

项目已提供 [`.cursor/mcp.json`](../.cursor/mcp.json)，会启动：

```bash
scripts/feishu-mcp.sh
```

等价于：

```bash
npx -y @larksuiteoapi/lark-mcp mcp \
  -a <AppID> -s <AppSecret> \
  --oauth --token-mode user_access_token
```

`--oauth` 启用用户身份；`--token-mode user_access_token` 强制走用户令牌，避免模型回落到应用身份。

在 Cursor 中打开本仓库后，到 **Settings → MCP**（或 Customize）确认 `lark-mcp` 为已连接（绿点）。首次可重启 Cursor 或刷新 MCP 列表。

## 可选：Streamable + 客户端 OAuth

若希望 MCP 客户端在连接时走 HTTP OAuth（本机 streamable）：

```bash
npx -y @larksuiteoapi/lark-mcp mcp \
  -a "$FEISHU_APP_ID" -s "$FEISHU_APP_SECRET" \
  -m streamable --host localhost -p 3000 \
  --oauth --token-mode user_access_token
```

客户端 URL：`http://localhost:3000/mcp`。当前该模式仅适合 localhost。

## 验证

授权与 MCP 就绪后，可在 Agent 中试：

- 「用飞书搜索我最近的云文档」
- 「创建一个飞书文档并写入今天的会议纪要草稿」

若工具调用报权限不足，按返回链接或开放平台文档补权限并重新发布，必要时重新 `./scripts/feishu-mcp-login.sh`。

## 参考

- [本地安装并使用 OpenAPI MCP](https://open.feishu.cn/document/uAjLw4CM/ukTMukTMukTM/mcp_integration/mcp_installation)
- [高级配置（login / --oauth）](https://open.feishu.cn/document/uAjLw4CM/ukTMukTMukTM/mcp_integration/advanced-configuration)
- [larksuite/lark-openapi-mcp](https://github.com/larksuite/lark-openapi-mcp)
