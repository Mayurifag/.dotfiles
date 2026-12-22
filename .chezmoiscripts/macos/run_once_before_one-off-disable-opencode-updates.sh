#!/bin/sh
set -eu

job="gui/$(id -u)/local.mise-auto-update"
if status=$(launchctl print "$job" 2>/dev/null); then
  if printf '%s\n' "$status" | grep -q 'state = running'; then
    printf '%s\n' 'OpenCode update in progress. Retry after it finishes.' >&2
    exit 1
  fi
  launchctl bootout "$job"
fi
