ZSH_AUTOSUGGEST_MANUAL_REBIND=1
safe_source "$HOME/zsh/.zsh_plugins.sh"

if (( $+commands[mise] )); then
  eval "$(command mise activate zsh)"
fi

if [[ -t 0 ]] && (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
