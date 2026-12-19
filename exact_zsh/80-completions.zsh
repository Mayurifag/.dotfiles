if (( $+commands[mise] && $+functions[compdef] )); then
  () {
    local -a packaged=(${^fpath}/_mise(N))
    (( $#packaged )) || source <(command mise completion zsh)
  }
fi

_enhanced_make_completion() {
  local REPLY
  _make_directory "${words[@]}" || { _make "$@"; return; }
  local -a targets
  targets=("${(@f)$(builtin cd -- "$REPLY" && command make -qp |
    awk -F':' '/^[a-zA-Z0-9][^$#\/\t=]*:([^=]|$)/ && $1 !~ /^(GNUmakefile|Makefile|makefile)$/ {print $1}')}")
  compadd -- $targets
}

if (( $+functions[compdef] )); then
  compdef _enhanced_make_completion make
fi
