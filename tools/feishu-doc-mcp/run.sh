#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "$ROOT/lib/find-node.sh"

NODE_BIN="$(require_bin node)"
NPM_BIN="$(require_bin npm)"
export PATH="$(dirname "$NODE_BIN"):$(dirname "$NPM_BIN"):$PATH"
export NPM_CONFIG_PREFIX=""

cd "$ROOT"
if [[ ! -d node_modules/@modelcontextprotocol/sdk ]]; then
  "$NPM_BIN" install --silent --no-fund --no-audit
fi
exec "$NODE_BIN" ./src/index.js
