(
  local bundle="$HOME/zsh/.zsh_plugins.sh" tmp
  tmp=$(mktemp "$bundle.XXXXXX") || exit
  trap 'rm -f "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  antidote bundle <"$HOME/zsh/plugins.txt" >"$tmp" && mv "$tmp" "$bundle"
)
