#!/usr/bin/env node
/**
 * CLI fallback when Cursor MCP is down: open a Feishu wiki/docx URL.
 * Usage:
 *   FEISHU_APP_ID=... FEISHU_APP_SECRET=... node open-doc.mjs <url>
 */
import { FeishuClient, loadConfigFromEnv } from './src/feishu-api.js';

const url = process.argv[2];
if (!url) {
  console.error('Usage: node open-doc.mjs <feishu-url>');
  process.exit(1);
}

const client = new FeishuClient(loadConfigFromEnv());
const doc = await client.openDocument(url);
console.log(
  JSON.stringify(
    {
      title: doc.title,
      objType: doc.objType,
      objToken: doc.objToken,
      nodeToken: doc.nodeToken,
      contentPreview: (doc.content || '').slice(0, 2000),
      contentLength: (doc.content || '').length,
    },
    null,
    2
  )
);
