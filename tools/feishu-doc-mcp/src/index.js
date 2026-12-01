#!/usr/bin/env node
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { z } from 'zod';
import { FeishuClient, loadConfigFromEnv } from './feishu-api.js';

const server = new McpServer({
  name: 'feishu-doc-mcp',
  version: '1.0.0',
});

function getClient() {
  return new FeishuClient(loadConfigFromEnv());
}

server.tool(
  'open_feishu_doc',
  '打开飞书云文档或知识库(Wiki)链接并返回正文。自动把 /wiki/<node_token> 解析为底层 obj_token，再读取 docx 内容。这是修复「MCP 无法打开文档」的正确入口。',
  {
    url: z
      .string()
      .describe(
        '飞书文档链接或 token。支持 wiki/docx/doc URL，例如 https://xxx.feishu.cn/wiki/XXXX 或 https://xxx.feishu.cn/docx/XXXX'
      ),
  },
  async ({ url }) => {
    try {
      const client = getClient();
      const doc = await client.openDocument(url);
      const header = [
        doc.title ? `标题: ${doc.title}` : null,
        `类型: ${doc.objType}`,
        `obj_token: ${doc.objToken}`,
        doc.nodeToken ? `node_token: ${doc.nodeToken}` : null,
        doc.spaceId ? `space_id: ${doc.spaceId}` : null,
        `来源: ${doc.sourceKind}`,
      ]
        .filter(Boolean)
        .join('\n');
      return {
        content: [
          {
            type: 'text',
            text: `${header}\n\n----- 文档内容 -----\n\n${doc.content || '(空文档)'}`,
          },
        ],
      };
    } catch (err) {
      return {
        isError: true,
        content: [{ type: 'text', text: String(err?.message || err) }],
      };
    }
  }
);

server.tool(
  'resolve_feishu_doc',
  '只解析飞书链接（尤其是 Wiki）对应的底层对象 token/类型，不读取正文。用于排查 token 用错导致无法打开文档的问题。',
  {
    url: z.string().describe('飞书文档或知识库链接 / token'),
  },
  async ({ url }) => {
    try {
      const client = getClient();
      const resolved = await client.resolveDocument(url);
      return {
        content: [
          {
            type: 'text',
            text: JSON.stringify(resolved, null, 2),
          },
        ],
      };
    } catch (err) {
      return {
        isError: true,
        content: [{ type: 'text', text: String(err?.message || err) }],
      };
    }
  }
);

const transport = new StdioServerTransport();
await server.connect(transport);
