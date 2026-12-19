# --- Zsh prompt key bindings ---

# Fix the Home and End keys in normal and application cursor modes.
bindkey '\e[1~' beginning-of-line
bindkey '\e[H' beginning-of-line
bindkey '\eOH' beginning-of-line
bindkey '\e[4~' end-of-line
bindkey '\e[F' end-of-line
bindkey '\eOF' end-of-line

# Consume unused special keys instead of inserting their escape sequences.
ignore-unused-key() { :; }
zle -N ignore-unused-key
() {
  local key cap
  local -i i
  local -a keys=( $'\e[2~' $'\e[5~' $'\e[6~' )
  local -a bindings

  if zmodload -i zsh/terminfo; then
    [[ -n ${terminfo[khome]} ]] && bindkey "${terminfo[khome]}" beginning-of-line
    [[ -n ${terminfo[kend]} ]] && bindkey "${terminfo[kend]}" end-of-line
    for cap in kich1 kpp knp kf{1..63}; do
      [[ -n ${terminfo[$cap]} ]] && keys+=("${terminfo[$cap]}")
    done
  fi

  bindings=("${(@f)$(for key in "${keys[@]}"; do bindkey "$key"; done)}")
  for (( i = 1; i <= $#keys; i++ )); do
    if [[ ${bindings[i]} == *' undefined-key' ]]; then
      bindkey "${keys[i]}" ignore-unused-key
    fi
  done
}

# Fix Ctrl + Left/Right Arrow for word-wise movement
bindkey '\e[1;5D' backward-word
bindkey '\e[1;5C' forward-word

# --- Swap Tab and Right Arrow for autosuggestions and completions ---

# Bare cd opens zoxide's picker; other input accepts suggestions or completes.
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(smart-tab-accept-or-complete)
smart-tab-accept-or-complete() {
  if [[ $BUFFER == 'cd ' && $CURSOR -eq ${#BUFFER} ]] && (( $+functions[__zoxide_pwd] && $+commands[fzf] )); then
    local directory
    POSTDISPLAY=
    if directory=$(command zoxide query --interactive --exclude "$(__zoxide_pwd)"); then
      BUFFER="cd ${(q)directory}"
      CURSOR=${#BUFFER}
    fi
    zle reset-prompt
  elif [[ -n "${POSTDISPLAY-}" && $CURSOR -eq ${#BUFFER} ]]; then
    zle autosuggest-accept
  elif zle -l fzf-completion >/dev/null 2>&1; then
    zle fzf-completion
  else
    zle expand-or-complete
  fi
}
zle -N smart-tab-accept-or-complete
bindkey '\t' smart-tab-accept-or-complete

# --- Multiline history navigation ---
# Fixes issue where Up Arrow jumps to history instead of moving cursor up in multiline command
# NOT SURE IF IT WORKS

autoload -Uz up-line-or-beginning-search
autoload -Uz down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
# Also bind standard terminfo keys if available (covers other terminal modes)
if [[ -n "${terminfo[kcuu1]}" ]]; then
  bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
fi
if [[ -n "${terminfo[kcud1]}" ]]; then
  bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
fi
# ---
