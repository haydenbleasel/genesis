#!/usr/bin/env bash
# shellcheck shell=bash

configure_dock() {
  local dock_items=(
    "/System/Applications/Calendar.app"
    "/System/Applications/Notes.app"
    "/Applications/Google Chrome.app"
    "/Applications/Warp.app"
    "/Applications/GitHub Desktop.app"
    "/Applications/Typefully.app"
    "/Applications/Spark Desktop.app"
    "/Applications/Signal.app"
    "/Applications/Discord.app"
    "/System/Applications/Messages.app"
    "/Applications/ChatGPT.app"
  )

  if ! command -v dockutil >/dev/null 2>&1; then
    echo "Skipping Dock configuration; dockutil is not available"
    return
  fi

  echo "Configuring Dock..."
  if ! dockutil --remove all --no-restart; then
    echo "Skipping Dock configuration; could not clear the existing Dock"
    return
  fi

  local app_path
  for app_path in "${dock_items[@]}"; do
    if [[ ! -d "${app_path}" ]]; then
      echo "Skipping Dock item ${app_path}; app not found"
      continue
    fi

    if ! dockutil --add "${app_path}" --no-restart; then
      echo "Failed to add ${app_path} to the Dock; continuing"
    fi
  done

  killall Dock >/dev/null 2>&1 || true
}
