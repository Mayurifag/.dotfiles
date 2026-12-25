ZSH_AUTOSUGGEST_MANUAL_REBIND=1

{
  : "${AUTOPAIR_SPC_WIDGET:=${$(bindkey ' ')[5,-1]}}"
  : "${AUTOPAIR_BKSPC_WIDGET:=${$(bindkey '^?')[6,-1]}}"
  : "${AUTOPAIR_DELWORD_WIDGET:=${$(bindkey '^w')[6,-1]}}"
  safe_source "$HOME/zsh/.zsh_plugins.sh"
  if [[ -z $ZSH_EXECUTION_STRING ]] && (( ${precmd_functions[(I)run-compinit]} )); then
    LC_ALL=C run-compinit
  fi
  source /dev/fd/3
} 3< <( (( $+commands[mise] )) && command mise activate zsh )

if [[ -t 0 ]] && (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
