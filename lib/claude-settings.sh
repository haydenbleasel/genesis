# Claude Code user settings. Merges into ~/.claude/settings.json so hooks,
# plugins and theme set elsewhere are kept.
configure_claude_settings() {
  local settings_dir="$HOME/.claude"
  local settings_file="${settings_dir}/settings.json"
  # No auto memory, so each session starts only from what you configure.
  # Empty attribution drops the Claude co-author trailer from commits and the
  # "Generated with Claude Code" line from PR descriptions
  local overrides='{
  "autoMemoryEnabled": false,
  "includeCoAuthoredBy": false,
  "attribution": { "commit": "", "pr": "" }
}'

  mkdir -p "${settings_dir}"

  if [[ ! -s "${settings_file}" ]]; then
    printf '%s\n' "${overrides}" > "${settings_file}"
  elif ! command -v jq >/dev/null 2>&1; then
    echo "Skipping Claude Code settings; jq is not available"
    return
  else
    local merged
    if ! merged="$(jq --argjson o "${overrides}" '. + $o' "${settings_file}")"; then
      echo "Unable to read ${settings_file}; fix the JSON and rerun 'genesis configure_claude_settings'"
      return
    fi
    printf '%s\n' "${merged}" > "${settings_file}"
  fi

  echo "✓ Claude Code settings configured (no auto memory, no Claude attribution)"
}
