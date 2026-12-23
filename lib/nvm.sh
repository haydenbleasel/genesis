#!/usr/bin/env bash
# shellcheck shell=bash

setup_nvm() {
  export NVM_DIR="${HOME}/.nvm"

  if [[ ! -s "${NVM_DIR}/nvm.sh" ]]; then
    echo "Installing nvm..."
    # PROFILE=/dev/null stops the installer editing shell profiles; lib/zshrc.sh loads nvm
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | PROFILE=/dev/null bash
  fi

  # shellcheck disable=SC1090
  source "${NVM_DIR}/nvm.sh"

  echo "Installing Node.js 24..."
  nvm install 24
  nvm use 24
  nvm alias default 24
}
