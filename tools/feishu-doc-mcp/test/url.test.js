import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseFeishuRef, extractLikelyUrlOrToken } from '../src/url.js';

test('parses wiki URL token', () => {
  const r = parseFeishuRef(
    'https://fafjp90jop7.feishu.cn/wiki/VIlJwyEdlinAHfkTWlucmEiTn3c?fromScene=spaceOverview'
  );
  assert.equal(r.kind, 'wiki');
  assert.equal(r.token, 'VIlJwyEdlinAHfkTWlucmEiTn3c');
});

test('parses docx URL token', () => {
  const r = parseFeishuRef('https://xxx.feishu.cn/docx/doxcnABCDEFG1234567890');
  assert.equal(r.kind, 'docx');
  assert.equal(r.token, 'doxcnABCDEFG1234567890');
});

test('extracts URL from markdown-ish text', () => {
  const u = extractLikelyUrlOrToken(
    '请阅读 [开发文档](https://fafjp90jop7.feishu.cn/wiki/VIlJwyEdlinAHfkTWlucmEiTn3c) 并修复'
  );
  assert.equal(u, 'https://fafjp90jop7.feishu.cn/wiki/VIlJwyEdlinAHfkTWlucmEiTn3c');
});
