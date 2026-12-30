_terminal_report_cwd() {
  [[ -t 1 && -n "$KONSOLE_DBUS_SESSION" && -n "$FLATPAK_TTY_PROGRESS" ]] || return 0

  local LC_ALL=C cwd="$PWD" char encoded=""
  local -i i
  for ((i = 1; i <= ${#cwd}; i++)); do
    char="$cwd[i]"
    case "$char" in
      [a-zA-Z0-9/._~-]) encoded+="$char" ;;
      *) printf -v char '%%%02X' "'$char"; encoded+="$char" ;;
    esac
  done
  printf '\033]7;file://%s%s\007' "$HOST" "$encoded"
}

_terminal_title_cwd() {
  [[ -t 1 ]] || return 0
  local title="$PWD"
  if [[ "$title" == "$HOME" || "$title" == "$HOME/"* ]]; then
    title="~${title#$HOME}"
  fi

  title=${title//[[:cntrl:]]/}
  printf '\033]0;%s\007\033]1;%s\007\033]2;%s\007' "$title" "$title" "$title"
}

_iterm_report_tab_directory() {
  [[ -t 1 && $ZSH_SUBSHELL == 0 ]] || return 0
  if (( $+functions[iterm2_print_state_data] )); then
    iterm2_print_state_data
  fi

  local folder="${PWD:t}"
  folder=${folder:-/}
  folder=${folder//[[:cntrl:]]/}
  printf '\033]1337;SetUserVar=tabDirectoryPath=%s\007\033]1337;SetUserVar=tabDirectoryName=%s\007' \
    "$(printf '%s' "$PWD" | /usr/bin/base64)" "$(printf '%s' "$folder" | /usr/bin/base64)"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _terminal_report_cwd
add-zsh-hook precmd _terminal_report_cwd
add-zsh-hook precmd _terminal_title_cwd

if [[ "$TERM_PROGRAM" == iTerm.app && -z "$TMUX" ]]; then
  add-zsh-hook chpwd _iterm_report_tab_directory
  _iterm_report_tab_directory
  if [[ -o interactive && -t 1 && -r /Applications/iTerm.app/Contents/Resources/iterm2_shell_integration.zsh ]]; then
    source /Applications/iTerm.app/Contents/Resources/iterm2_shell_integration.zsh
  fi
fi
