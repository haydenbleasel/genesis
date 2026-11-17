#!/usr/bin/env bash
# shellcheck shell=bash

# Claude Code is installed with the native installer rather than Homebrew so it
# lands in ~/.local/bin and keeps itself up to date.
install_claude_code() {
  if command -v claude >/dev/null 2>&1 || [[ -x "${HOME}/.local/bin/claude" ]]; then
    echo "Skipping Claude Code; already installed"
    return
  fi

  echo "Installing Claude Code..."
  if ! curl -fsSL https://claude.ai/install.sh | bash; then
    echo "Claude Code install failed; rerun Genesis after resolving"
  fi
}
