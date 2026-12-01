/**
 * Parse Feishu / Lark document URLs and tokens.
 *
 * Wiki URLs contain a *node* token, not a docx document_id.
 * Opening a wiki link with docx APIs directly is the most common
 * reason MCP "cannot open document".
 */

const FEISHU_HOST_RE = /(?:feishu\.cn|larksuite\.com|larkoffice\.com)/i;

/**
 * @typedef {'wiki'|'docx'|'doc'|'sheet'|'bitable'|'slides'|'file'|'mindnote'|'unknown'} FeishuDocKind
 * @typedef {{ kind: FeishuDocKind, token: string, url?: string }} ParsedFeishuRef
 */

/**
 * @param {string} input
 * @returns {ParsedFeishuRef}
 */
export function parseFeishuRef(input) {
  const raw = String(input || '').trim();
  if (!raw) {
    throw new Error('文档链接或 token 不能为空');
  }

  // Full URL
  if (/^https?:\/\//i.test(raw) || FEISHU_HOST_RE.test(raw)) {
    let href = raw;
    if (!/^https?:\/\//i.test(href)) {
      href = `https://${href.replace(/^\/+/, '')}`;
    }
    const url = new URL(href);
    const parts = url.pathname.split('/').filter(Boolean);
    // /wiki/<token>, /docx/<token>, /docs/<token>, /sheets/<token>, ...
    const typeIdx = parts.findIndex((p) =>
      ['wiki', 'docx', 'doc', 'docs', 'sheet', 'sheets', 'base', 'bitable', 'slides', 'file', 'mindnote'].includes(p)
    );
    if (typeIdx >= 0 && parts[typeIdx + 1]) {
      const type = parts[typeIdx];
      const token = parts[typeIdx + 1].split('?')[0];
      return { kind: normalizeKind(type), token, url: href };
    }
    throw new Error(`无法从 URL 解析文档 token: ${raw}`);
  }

  // Bare token heuristics
  if (/^(wikcn|wiki)/i.test(raw) || /^[A-Za-z0-9]{15,}$/.test(raw) && !/^(doxcn|doccn|shtcn|bascn)/i.test(raw)) {
    // Modern wiki tokens often have no prefix; callers that only have a
    // bare token from a /wiki/ URL should pass kind=wiki explicitly via URL.
    return { kind: 'unknown', token: raw };
  }
  if (/^(doxcn|docx)/i.test(raw)) return { kind: 'docx', token: raw };
  if (/^doccn/i.test(raw)) return { kind: 'doc', token: raw };
  if (/^(shtcn|sheet)/i.test(raw)) return { kind: 'sheet', token: raw };
  if (/^(bascn|bitable|base)/i.test(raw)) return { kind: 'bitable', token: raw };

  return { kind: 'unknown', token: raw };
}

/**
 * @param {string} type
 * @returns {FeishuDocKind}
 */
function normalizeKind(type) {
  switch (type) {
    case 'wiki':
      return 'wiki';
    case 'docx':
      return 'docx';
    case 'doc':
    case 'docs':
      return 'doc';
    case 'sheet':
    case 'sheets':
      return 'sheet';
    case 'base':
    case 'bitable':
      return 'bitable';
    case 'slides':
      return 'slides';
    case 'file':
      return 'file';
    case 'mindnote':
      return 'mindnote';
    default:
      return 'unknown';
  }
}

/**
 * Extract a likely token from mixed agent input (URL, markdown link, plain token).
 * @param {string} input
 * @returns {string}
 */
export function extractLikelyUrlOrToken(input) {
  const text = String(input || '').trim();
  const md = text.match(/\((https?:\/\/[^)\s]+)\)/);
  if (md) return md[1];
  const url = text.match(/https?:\/\/[^\s)]+/);
  if (url) return url[0].replace(/[.,;]+$/, '');
  return text;
}
