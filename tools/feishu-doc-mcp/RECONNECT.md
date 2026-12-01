# 飞书 MCP 授权模式重连

## 和以前有什么不同？

**业务用法没变**：还是 `--oauth` 浏览器授权。  
变的是 Cursor：新版直接 `npx` 起 MCP 会踩 `resources/lib`，所以改成 bash 启动器去调系统 npx。

以前大致是：

```json
{
  "mcpServers": {
    "lark-mcp": {
      "command": "npx",
      "args": ["-y", "@larksuiteoapi/lark-mcp", "mcp", "-a", "cli_xxx", "-s", "xxx", "--oauth"]
    }
  }
}
```

现在等价配置（启动器默认已加 `--oauth --token-mode user_access_token`）：

```json
{
  "mcpServers": {
    "lark-mcp": {
      "command": "bash",
      "args": ["/ABSOLUTE/PATH/TO/demo/tools/feishu-doc-mcp/launch-lark-mcp.sh"],
      "env": {
        "FEISHU_APP_ID": "cli_xxx",
        "FEISHU_APP_SECRET": "xxx",
        "FEISHU_LARK_MCP_OAUTH": "1",
        "NPM_CONFIG_PREFIX": ""
      }
    }
  }
}
```

## 操作（还是授权，不是手填 UAT）

```bash
export FEISHU_APP_ID=cli_xxx      # 以前 mcp.json 的 -a
export FEISHU_APP_SECRET=xxx      # 以前 mcp.json 的 -s

bash tools/feishu-doc-mcp/reconnect.sh            # 浏览器授权
bash tools/feishu-doc-mcp/generate-global-mcp.sh  # 生成配置
```

把生成的 `~/.cursor/mcp.feishu.generated.json` 合并进 `~/.cursor/mcp.json`，**完全退出重启 Cursor**。

开放平台需已配置重定向：`http://localhost:3000/callback`。

## 说明

- 不需要手填 `FEISHU_USER_ACCESS_TOKEN`；授权后由 lark-mcp 本地保存并刷新。
- 若只要应用身份：设 `FEISHU_LARK_MCP_OAUTH=0`。
- Cloud Agent 不读本机授权缓存，需另配远程 MCP / Secrets。
