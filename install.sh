#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Extensions for code-server (the browser VS Code)
extensions=(
    "anthropic.claude-code"
    "openai.chatgpt"
)

CODE_SERVER="$HOME/.local/bin/code-server"
if [ -x "$CODE_SERVER" ]; then
  for ext in "${extensions[@]}"; do
    "$CODE_SERVER" --install-extension "$ext" || echo "Failed to install $ext"
  done
else
  echo "code-server not found, skipping extensions"
fi

# Install the standalone Codex CLI for SSH sessions.
export PATH="$HOME/.local/bin:$PATH"
ensure_codex() {
  if ! command -v codex >/dev/null 2>&1; then
    echo "Installing Codex CLI..."
    curl -fsSL https://chatgpt.com/codex/install.sh | sh || return 1
    hash -r
  fi
  command -v codex && codex --version
  if ! codex login status >/dev/null 2>&1; then
    codex login --device-auth
  fi
}

if ! ensure_codex; then
  echo "WARNING: Codex CLI is unavailable. Check the installer output and PATH." >&2
fi
