#!/bin/sh
set -eu

command -v vicinae >/dev/null 2>&1 || exit 0

echo '[chezmoi] running linux/vicinae'

systemctl --user daemon-reload
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/vicinae"
mkdir -p "$state_dir"
refresh_service() {
  service=$1
  # Preserve explicit masks while enabling fresh installs as before.
  case "$(systemctl --user is-enabled "$service" || true)" in
  masked | masked-runtime) return 0 ;;
  esac
  systemctl --user enable "$service"
  unit=$(systemctl --user cat "$service")
  checksum=$(printf '%s\n' "$unit" | sha256sum)
  stamp="$state_dir/$service.sha256"
  previous=$(cat "$stamp" 2>/dev/null || true)
  if ! systemctl --user is-active --quiet "$service"; then
    systemctl --user start "$service"
  elif test "$checksum" != "$previous"; then
    systemctl --user restart "$service"
  fi
  printf '%s\n' "$checksum" >"$stamp"
}
refresh_service vicinae.service

# Manage only launcher shortcuts; leave other KDE settings untouched.
krunner_shortcuts="$(printf 'Search\tAlt+F2')"
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch "$krunner_shortcuts"
kwriteconfig6 --file kglobalshortcutsrc --group services --group vicinae-toggle.desktop --key _launch 'Meta+Space'
# Keep the existing KDE desktop ID while changing its command to Quick AI.
kwriteconfig6 --file kglobalshortcutsrc --group services --group vicinae-ai-chat.desktop --key _launch 'Alt+Space'
kwriteconfig6 --file kglobalshortcutsrc --group services --group vicinae-helium.desktop --key _launch 'Meta+X'

global_shortcut() {
  busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel "$@"
}

register_launcher() {
  desktop=$1 title=$2 key=$3
  global_shortcut doRegister as 4 "$desktop" _launch "$title" "$title"
  global_shortcut setShortcut asaiu 4 "$desktop" _launch "$title" "$title" 1 "$key" 6
  test "$(global_shortcut action i "$key")" = "as 4 \"$desktop\" \"_launch\" \"$title\" \"$title\""
}

if busctl --user status org.kde.kglobalaccel >/dev/null 2>&1; then
  global_shortcut setForeignShortcut asai \
    4 org.kde.krunner.desktop _launch KRunner KRunner 2 150994993 16777362
  global_shortcut setForeignShortcut asai \
    4 vicinae.desktop toggle Vicinae 'Toggle Vicinae Window' 0
  register_launcher vicinae-toggle.desktop 'Toggle Vicinae' 268435488
  register_launcher vicinae-ai-chat.desktop 'Vicinae Quick AI' 134217760
  register_launcher vicinae-helium.desktop 'Open Helium' 268435544
fi
