#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
if [[ ! -d node_modules/@modelcontextprotocol/sdk ]]; then
  npm install --silent --no-fund --no-audit
fi
exec node ./src/index.js
