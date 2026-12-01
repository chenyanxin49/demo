#!/usr/bin/env bash
# Shared helpers: find a real system Node/npx, avoid Cursor.app broken npm prefix.

export NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-}"
# Prevent npm from inheriting Cursor's internal prefix.
unset npm_config_prefix || true

find_bin() {
  local name="$1"
  local candidate

  # Prefer a login-shell PATH (GUI Cursor often has a stripped PATH).
  if candidate="$(bash -lc "command -v $name" 2>/dev/null)" && [[ -x "$candidate" ]]; then
    # Skip Cursor.app internal binaries.
    if [[ "$candidate" != *"/Cursor.app/"* && "$candidate" != *"/cursor/"* ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  fi

  if candidate="$(command -v "$name" 2>/dev/null)" && [[ -x "$candidate" ]]; then
    if [[ "$candidate" != *"/Cursor.app/"* && "$candidate" != *"/cursor/"* ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  fi

  local paths=(
    "$HOME/.nvm/versions/node"/*/bin/"$name"
    "$HOME/.fnm/node-versions"/*/installation/bin/"$name"
    "$HOME/.local/share/fnm/node-versions"/*/installation/bin/"$name"
    /opt/homebrew/bin/"$name"
    /usr/local/bin/"$name"
    /usr/bin/"$name"
  )
  local p
  for p in "${paths[@]}"; do
    # shellcheck disable=SC2086
    for candidate in $p; do
      if [[ -x "$candidate" ]]; then
        printf '%s\n' "$candidate"
        return 0
      fi
    done
  done
  return 1
}

require_bin() {
  local name="$1"
  local path
  if ! path="$(find_bin "$name")"; then
    echo "找不到可用的 $name。请先安装 Node.js >= 20，并确保终端里 \`command -v $name\` 有输出。" >&2
    exit 1
  fi
  printf '%s\n' "$path"
}
