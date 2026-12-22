#!/bin/sh
set -eu

if [ -f "$HOME/.local/share/systemd/user/mise-auto-update.timer" ]; then
  systemctl --user disable --now mise-auto-update.timer
  state=$(systemctl --user show --property=ActiveState --value mise-auto-update.service)
  case "$state" in
  inactive | failed) ;;
  *)
    printf '%s\n' 'OpenCode update in progress. Retry after it finishes.' >&2
    exit 1
    ;;
  esac
fi
