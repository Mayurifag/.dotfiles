autoload -Uz bracketed-paste-magic url-quote-magic
bracketed-paste() {
  zle -A self-insert _saved-self-insert
  {
    zle -N self-insert url-quote-magic
    bracketed-paste-magic "$@"
  } always {
    zle -A _saved-self-insert self-insert
    zle -D _saved-self-insert
  }
}
zle -N bracketed-paste

pastefinish() {
  setopt localoptions extendedglob
  PASTED=${PASTED%%[[:space:]]##}
  PASTED=${PASTED##[[:space:]]##}
}
zstyle :bracketed-paste-magic paste-finish pastefinish

ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(bracketed-paste)
