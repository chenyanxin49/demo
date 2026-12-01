import { parseFeishuRef, extractLikelyUrlOrToken } from './url.js';

const DEFAULT_DOMAIN = 'https://open.feishu.cn';

/**
 * @typedef {{ appId: string, appSecret: string, domain?: string, userAccessToken?: string, tokenMode?: 'auto'|'tenant_access_token'|'user_access_token' }} FeishuConfig
 */

export class FeishuClient {
  /** @param {FeishuConfig} config */
  constructor(config) {
    this.appId = config.appId;
    this.appSecret = config.appSecret;
    this.domain = (config.domain || DEFAULT_DOMAIN).replace(/\/$/, '');
    this.userAccessToken = config.userAccessToken || '';
    this.tokenMode = config.tokenMode || 'auto';
    /** @type {{ token: string, expireAt: number } | null} */
    this._tenantCache = null;
  }

  /**
   * @param {boolean} preferUser
   * @returns {Promise<string>}
   */
  async getAccessToken(preferUser = false) {
    const mode = this.tokenMode;
    const wantUser =
      mode === 'user_access_token' || (mode === 'auto' && preferUser && this.userAccessToken);

    if (wantUser) {
      if (!this.userAccessToken) {
        throw new Error(
          '需要 user_access_token，但未配置。请先执行: npx -y @larksuiteoapi/lark-mcp login -a <app_id> -s <app_secret>，或设置 FEISHU_USER_ACCESS_TOKEN'
        );
      }
      return this.userAccessToken;
    }

    return this.getTenantAccessToken();
  }

  async getTenantAccessToken() {
    const now = Date.now();
    if (this._tenantCache && this._tenantCache.expireAt > now + 60_000) {
      return this._tenantCache.token;
    }
    const res = await fetch(`${this.domain}/open-apis/auth/v3/tenant_access_token/internal`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ app_id: this.appId, app_secret: this.appSecret }),
    });
    const data = await res.json();
    if (data.code !== 0) {
      throw new Error(`获取 tenant_access_token 失败: code=${data.code} msg=${data.msg}`);
    }
    this._tenantCache = {
      token: data.tenant_access_token,
      expireAt: now + (data.expire || 7200) * 1000,
    };
    return this._tenantCache.token;
  }

  /**
   * @param {string} path
   * @param {{ method?: string, query?: Record<string,string|undefined>, body?: unknown, preferUser?: boolean }} [opts]
   */
  async request(path, opts = {}) {
    const token = await this.getAccessToken(Boolean(opts.preferUser));
    const url = new URL(`${this.domain}${path}`);
    if (opts.query) {
      for (const [k, v] of Object.entries(opts.query)) {
        if (v !== undefined && v !== null && v !== '') url.searchParams.set(k, String(v));
      }
    }
    const res = await fetch(url, {
      method: opts.method || 'GET',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: opts.body ? JSON.stringify(opts.body) : undefined,
    });
    const data = await res.json();
    return data;
  }

  /**
   * Resolve any Feishu URL/token to an openable document reference.
   * @param {string} input
   */
  async resolveDocument(input) {
    const refInput = extractLikelyUrlOrToken(input);
    const parsed = parseFeishuRef(refInput);

    // Direct docx / doc links
    if (parsed.kind === 'docx' || parsed.kind === 'doc') {
      return {
        source: parsed,
        objType: parsed.kind,
        objToken: parsed.token,
        nodeToken: null,
        title: null,
        spaceId: null,
      };
    }

    // Wiki links (and bare tokens treated as wiki node when from /wiki/)
    if (parsed.kind === 'wiki' || parsed.kind === 'unknown') {
      const node = await this.getWikiNode(parsed.token, parsed.kind === 'wiki' ? 'wiki' : undefined);
      return {
        source: parsed,
        objType: node.obj_type,
        objToken: node.obj_token,
        nodeToken: node.node_token,
        title: node.title,
        spaceId: node.space_id,
      };
    }

    return {
      source: parsed,
      objType: parsed.kind,
      objToken: parsed.token,
      nodeToken: null,
      title: null,
      spaceId: null,
      unsupported: true,
    };
  }

  /**
   * @param {string} token
   * @param {string} [objType]
   */
  async getWikiNode(token, objType) {
    const attempts = [
      { preferUser: true },
      { preferUser: false },
    ];
    /** @type {any} */
    let last = null;
    for (const attempt of attempts) {
      try {
        const data = await this.request('/open-apis/wiki/v2/spaces/get_node', {
          query: { token, obj_type: objType },
          preferUser: attempt.preferUser,
        });
        last = data;
        if (data.code === 0 && data.data?.node) {
          return data.data.node;
        }
      } catch (err) {
        last = { error: String(err) };
      }
    }
    const code = last?.code;
    const msg = last?.msg || last?.error || 'unknown';
    let hint = '';
    if (code === 99991663 || /token/i.test(String(msg))) {
      hint =
        '（知识库通常需要用户身份。请配置 FEISHU_USER_ACCESS_TOKEN，或在 mcp 中启用 --oauth --token-mode user_access_token）';
    } else if (code === 131006 || code === 91403) {
      hint =
        '（无文档权限。请把应用添加为知识库成员/文档协作者，或改用有权限的用户身份 token）';
    } else if (code === 131005) {
      hint = '（token 类型不匹配：wiki URL 的 token 是节点 token，不要当作 docx document_id）';
    }
    throw new Error(`获取知识库节点失败: code=${code} msg=${msg}${hint}`);
  }

  /**
   * Open a Feishu document by URL or token and return plain text content.
   * @param {string} input
   */
  async openDocument(input) {
    const resolved = await this.resolveDocument(input);

    if (resolved.unsupported) {
      throw new Error(
        `暂不支持直接读取类型 ${resolved.objType}。请改用对应业务 API（sheet/bitable/slides 等）。已解析 token=${resolved.objToken}`
      );
    }

    if (resolved.objType !== 'docx' && resolved.objType !== 'doc') {
      throw new Error(
        `节点「${resolved.title || resolved.nodeToken || resolved.objToken}」底层类型是 ${resolved.objType}，不是可读取的云文档(docx/doc)。`
      );
    }

    const content = await this.getDocxRawContent(resolved.objToken);
    return {
      title: resolved.title,
      objType: resolved.objType,
      objToken: resolved.objToken,
      nodeToken: resolved.nodeToken,
      spaceId: resolved.spaceId,
      sourceKind: resolved.source.kind,
      content,
    };
  }

  /**
   * @param {string} documentId
   */
  async getDocxRawContent(documentId) {
    const attempts = [{ preferUser: true }, { preferUser: false }];
    /** @type {any} */
    let last = null;
    for (const attempt of attempts) {
      try {
        const data = await this.request(`/open-apis/docx/v1/documents/${documentId}/raw_content`, {
          query: { lang: '0' },
          preferUser: attempt.preferUser,
        });
        last = data;
        if (data.code === 0) {
          return data.data?.content ?? '';
        }
      } catch (err) {
        last = { error: String(err) };
      }
    }
    const code = last?.code;
    const msg = last?.msg || last?.error || 'unknown';
    let hint = '';
    if (code === 1770032 || code === 99991672) {
      hint = '（document_id 无效：若来自 wiki 链接，请先 wiki.getNode 取 obj_token）';
    } else if (code === 91403) {
      hint = '（无权限：将应用添加为文档协作者，或使用 user_access_token）';
    }
    throw new Error(`读取文档内容失败: code=${code} msg=${msg}${hint}`);
  }
}

/**
 * @returns {FeishuConfig}
 */
export function loadConfigFromEnv() {
  const appId = process.env.FEISHU_APP_ID || process.env.LARK_APP_ID || '';
  const appSecret = process.env.FEISHU_APP_SECRET || process.env.LARK_APP_SECRET || '';
  if (!appId || !appSecret) {
    throw new Error(
      '缺少 FEISHU_APP_ID / FEISHU_APP_SECRET。请在 Cursor MCP 配置的 env 中设置，或写入环境变量。'
    );
  }
  return {
    appId,
    appSecret,
    domain: process.env.FEISHU_DOMAIN || process.env.LARK_DOMAIN || DEFAULT_DOMAIN,
    userAccessToken: process.env.FEISHU_USER_ACCESS_TOKEN || process.env.LARK_USER_ACCESS_TOKEN || '',
    tokenMode: /** @type {any} */ (process.env.FEISHU_TOKEN_MODE || 'auto'),
  };
}
