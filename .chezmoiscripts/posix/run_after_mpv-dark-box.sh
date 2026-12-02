#!/bin/sh

set -eu

echo "[chezmoi] running posix/mpv-dark-box"

SOURCE_FILE="$HOME/Code/mpv-dark-box/dark-box.lua"
DEST_FILE="$HOME/.config/mpv/scripts/dark-box.lua"

if [ -L "$DEST_FILE" ] && [ "$(readlink "$DEST_FILE")" = "$SOURCE_FILE" ]; then
  [ -e "$SOURCE_FILE" ] || rm "$DEST_FILE"
  exit 0
fi
[ -f "$SOURCE_FILE" ] || exit 0
if [ -e "$DEST_FILE" ] || [ -L "$DEST_FILE" ]; then
  printf 'Cannot install dark-box: %s already exists.\n' "$DEST_FILE" >&2
  exit 1
fi
mkdir -p "$(dirname "$DEST_FILE")"
ln -s "$SOURCE_FILE" "$DEST_FILE"
