#!/usr/bin/env bash
# shellcheck shell=bash

ensure_oh_my_zsh_git_plugin() {
  local zshrc_path="$1"

  if ! grep -Fq "oh-my-zsh.sh" "${zshrc_path}" 2>/dev/null; then
    echo "Skipping Oh My Zsh plugin config; oh-my-zsh.sh is not referenced in ${zshrc_path}"
    return
  fi

  local plugins_line=""
  plugins_line="$(grep -E '^[[:space:]]*plugins=\(' "${zshrc_path}" || true)"

  if [[ -n "${plugins_line}" ]]; then
    local plugin_contents="${plugins_line#*\(}"
    plugin_contents="${plugin_contents%\)*}"

    if [[ " ${plugin_contents} " == *" git "* ]]; then
      echo "Skipping Oh My Zsh plugin config; git is already enabled"
      return
    fi

    local plugins_tmp_file
    plugins_tmp_file="$(mktemp)"

    if awk '
      BEGIN {
        updated = 0
      }
      /^[[:space:]]*plugins=\(/ && updated == 0 {
        if (sub(/\)[[:space:]]*$/, " git)")) {
          updated = 1
        }
      }
      {
        print
      }
      END {
        if (updated == 0) {
          exit 1
        }
      }
    ' "${zshrc_path}" > "${plugins_tmp_file}"; then
      mv "${plugins_tmp_file}" "${zshrc_path}"
      echo "Enabled Oh My Zsh git plugin"
    else
      rm -f "${plugins_tmp_file}"
      echo "Skipping Oh My Zsh plugin config; could not update the plugins array in ${zshrc_path} (add git to it manually)"
    fi
    return
  fi

  local source_tmp_file
  source_tmp_file="$(mktemp)"

  if awk '
    BEGIN {
      updated = 0
    }
    /source[[:space:]]+["'\'']?\$ZSH\/oh-my-zsh\.sh/ && updated == 0 {
      print "plugins=(git)"
      updated = 1
    }
    {
      print
    }
    END {
      if (updated == 0) {
        exit 1
      }
    }
  ' "${zshrc_path}" > "${source_tmp_file}"; then
    mv "${source_tmp_file}" "${zshrc_path}"
    echo "Enabled Oh My Zsh git plugin"
  else
    rm -f "${source_tmp_file}"
    echo "Skipping Oh My Zsh plugin config; could not find the oh-my-zsh.sh source line in ${zshrc_path}"
  fi
}

ensure_genesis_zshrc_block() {
  local zshrc_path="$1"
  local start_marker="# >>> genesis >>>"
  local end_marker="# <<< genesis <<<"

  echo "Updating ${zshrc_path}..."
  local tmp_file
  tmp_file="$(mktemp)"

  # Trailing blank lines are buffered and dropped at EOF so the blank line
  # printed before the start marker does not accumulate across reruns.
  awk -v start="${start_marker}" -v end="${end_marker}" '
    BEGIN {
      in_block = 0
      pending = 0
    }
    index($0, start) == 1 {
      in_block = 1
      next
    }
    index($0, end) == 1 {
      in_block = 0
      next
    }
    in_block == 0 {
      if ($0 ~ /^[[:space:]]*$/) {
        blanks[++pending] = $0
        next
      }
      for (i = 1; i <= pending; i++) {
        print blanks[i]
      }
      pending = 0
      print
    }
  ' "${zshrc_path}" > "${tmp_file}"

  cat <<EOF >> "${tmp_file}"

${start_marker}
# Quiet, NPM
export DISABLE_OPENCOLLECTIVE=1
export ADBLOCK=1

# Claude Code and other user-local binaries
export PATH="\$HOME/.local/bin:\$PATH"

# NVM
export NVM_DIR="\$HOME/.nvm"
[[ -s "\$NVM_DIR/nvm.sh" ]] && \. "\$NVM_DIR/nvm.sh"
[[ -s "\$NVM_DIR/bash_completion" ]] && \. "\$NVM_DIR/bash_completion"

# Faster directory navigation
setopt autocd
alias ...='../..'
alias ....='../../..'
alias .....='../../../..'
alias ......='../../../../..'

# Other alias'
alias lfg="claude --dangerously-skip-permissions"
alias code="/opt/homebrew/bin/code"
alias update="brew update && brew upgrade"
${end_marker}
EOF

  mv "${tmp_file}" "${zshrc_path}"
}

configure_zshrc() {
  local zshrc_path="${HOME}/.zshrc"

  touch "${zshrc_path}"
  ensure_oh_my_zsh_git_plugin "${zshrc_path}"
  ensure_genesis_zshrc_block "${zshrc_path}"
}
