#!/usr/bin/env bash
set -euo pipefail

script_dir=$(dirname "$0")
DOTFILES_DIR=${DOTFILES_DIR:-$(
  CDPATH=
  cd "$script_dir/.." && pwd
)}
MISE_CONFIG=${MISE_CONFIG:-$DOTFILES_DIR/dot_config/mise/config.toml.tmpl}
MISE_TARGET=${MISE_TARGET:-$HOME/.config/mise/config.toml}
MISE_RUNTIME_TOOLS=${MISE_RUNTIME_TOOLS:-"node go python rust ruby"}

is_windows() {
  case "$(uname -s 2>/dev/null || printf unknown)" in
  CYGWIN* | MINGW* | MSYS*) return 0 ;;
  *) return 1 ;;
  esac
}

if is_windows; then
  PATH="/usr/bin:/bin:$PATH"
fi

cargo_bin=${CARGO_HOME:-$HOME/.cargo}/bin
if [ -d "$cargo_bin" ]; then
  case ":$PATH:" in
  *":$cargo_bin:"*) : ;;
  *) PATH="$cargo_bin:$PATH" ;;
  esac
fi

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf 'error: required command not found in PATH: %s\n' "$1" >&2
    return 1
  fi
}

require_rust_package_tools() {
  require_command cargo
  require_command rustc

  host=$(rustc -vV | awk '/^host:/ { print $2 }')
  case "$host" in
  *-pc-windows-gnu)
    for command_name in gcc.exe dlltool.exe ar.exe ld.exe; do
      require_command "$command_name"
    done
    ;;
  esac
}

wanted_packages() {
  awk 'NF && $1 !~ /^#/ { print $1 }' "$1"
}

is_mise_runtime_tool() {
  for runtime_tool in $MISE_RUNTIME_TOOLS; do
    [ "$1" = "$runtime_tool" ] && return 0
  done
  return 1
}

mise_tools_in_file() {
  perl -ne '
    if (/^\s*\[tools\]\s*$/) { $tools=1; next }
    if (/^\s*\[[A-Za-z0-9_.-]/) { $tools=0 }
    if (/^\s*\[tools\."([^"]+)"\]\s*$/) { print "$1 pinned\n"; next }
    next unless $tools;
    next if /^\s*#/ || /\bauto_update\s*=/;
    next unless /^\s*"?([^"=]+?)"?\s*=\s*(?:\{\s*version\s*=\s*)?"([^"]+)"/;
    my ($tool, $version) = ($1, $2);
    $version = "pinned" if /\bchecksum\s*=/;
    print "$tool $version\n";
  ' "$1"
}

update_rubygems() {
  ruby -e 'exit(RUBY_ENGINE == "truffleruby" ? 0 : 1)' || gem update --system
}

confirm_update_mise_tools() {
  printf '%s' 'Update mise tool versions to latest? [y/N] '
  read -r answer
  case "$answer" in
  y | Y | yes | YES) return 0 ;;
  *) return 1 ;;
  esac
}

pin_mise_tools() {
  while read -r tool current; do
    [[ "$current" == latest || "$current" == pinned ]] && continue
    latest_tool=$tool
    if [ "$tool" = ruby ]; then
      case "$current" in
      truffleruby-[0-9]*.* | truffleruby+graalvm-[0-9]*.*) latest_tool="ruby@${current%%.*}" ;;
      esac
    fi
    version=$(mise latest "$latest_tool")
    MISE_TOOL="$tool" MISE_CURRENT="$current" MISE_VERSION="$version" perl -0pi -e 'BEGIN { $tool=$ENV{MISE_TOOL}; $current=$ENV{MISE_CURRENT}; $version=$ENV{MISE_VERSION}; } s/^(\s*"?\Q$tool\E"?\s*=\s*(?:\{\s*version\s*=\s*)?")\Q$current\E(")/$1$version$2/mg' "$candidate"
  done <"$tools"
  if ! cmp -s "$MISE_CONFIG" "$backup"; then
    printf 'error: %s changed during the sync; leaving it unchanged\n' "$MISE_CONFIG" >&2
    return 1
  fi
  if ! cmp -s "$candidate" "$backup"; then
    cp "$candidate" "$MISE_CONFIG"
    written=1
  fi
  chezmoi apply "$MISE_TARGET"
}

restore_mise_config() {
  local status=$?
  if ((status != 0 && written)); then
    if cmp -s "$MISE_CONFIG" "$candidate"; then
      cp "$backup" "$MISE_CONFIG" && chezmoi apply "$MISE_TARGET" ||
        printf 'error: could not restore %s\n' "$MISE_TARGET" >&2
    else
      printf 'error: %s changed during the sync; leaving it unchanged\n' "$MISE_CONFIG" >&2
    fi
  fi
  rm -rf "$sync_tmp"
  exit "$status"
}

mise_sync() (
  sync_mode=${1:-all}
  sync_tmp=$(mktemp -d)
  backup=$sync_tmp/config
  candidate=$sync_tmp/candidate
  tools=$sync_tmp/tools
  written=0
  trap restore_mise_config EXIT
  trap 'exit 1' HUP INT TERM
  cp "$MISE_CONFIG" "$backup"
  cp "$backup" "$candidate"

  if [ "$sync_mode" = all ]; then
    if confirm_update_mise_tools; then
      mise_tools_in_file "$candidate" >"$tools"
      pin_mise_tools
    else
      mise exec -- chezmoi apply "$MISE_TARGET"
    fi
    winget_packages
    mise_install
    mise exec -- bash "$0" update-rubygems
    mise exec -- bash "$0" install-language-packages
    mise bootstrap services apply --yes
    prune_mise_installs
  else
    chezmoi apply "$MISE_TARGET"
    mise_tools_in_file "$MISE_TARGET" | while read -r tool version; do
      [ -n "$version" ] || continue
      is_mise_runtime_tool "$tool" || printf '%s %s\n' "$tool" "$version"
    done >"$tools"
    pin_mise_tools
    while read -r tool version; do
      [ -n "$version" ] || continue
      [ "$tool" = npm:@opencode/cli ] && continue
      mise install --yes "$tool"
    done <"$tools"
    mise reshim
    update_opencode
  fi
)

prune_mise_installs() {
  mise prune --yes
  mise cache prune --yes
  mise reshim
}

mise_install() {
  mise install --yes
  mise upgrade --yes --exclude npm:@opencode/cli
  mise reshim
  update_opencode
}

update_opencode() {
  MISE_AUTO_INSTALL=0 mise exec -- python "$DOTFILES_DIR/dot_local/bin/executable_mise-auto-update"
}

install_language_packages() {
  for manager in node rust ruby go uv; do
    reconcile_packages "$manager"
  done
}

mise_packages() {
  mise_install
  mise exec -- bash "$0" install-language-packages
  mise bootstrap services apply --yes
}

node_inventory() {
  npm_cmd=$(command -v npm)
  wanted_packages "$DOTFILES_DIR/install/npmfile" >"$tmp/requested"
  "$npm_cmd" list -g --depth=0 --json | node -e '
    const fs = require("node:fs");
    const dir = process.argv[1];
    const installed = JSON.parse(fs.readFileSync(0, "utf8")).dependencies ?? {};
    const remove = new Set(Object.keys(installed));
    const install = new Set();
    for (const spec of fs.readFileSync(dir + "/requested", "utf8").split(/\r?\n/)) {
      if (!spec) continue;
      const separator = spec.lastIndexOf("@");
      const name = separator > 0 ? spec.slice(0, separator) : spec;
      const version = separator > 0 ? spec.slice(separator + 1) : "";
      const pinned = /^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$/.test(version);
      remove.delete(name);
      if (!Object.hasOwn(installed, name) || (pinned && installed[name].version !== version))
        install.add(spec);
    }
    for (const [file, entries] of Object.entries({ remove, install }))
      fs.writeFileSync(dir + "/" + file, Array.from(entries, value => value + "\n").join(""));
  ' "$tmp"
}

rust_inventory() {
  [ "$mode" = clean ] || require_rust_package_tools
  wanted_packages "$DOTFILES_DIR/install/Rustfile" | sort -u >"$tmp/want"
  cargo install --list | awk '/^[^[:space:]].*:$/ { sub(/:.*/, "", $1); print $1 }' | sort -u >"$tmp/have"
}

ruby_inventory() {
  wanted_packages "$DOTFILES_DIR/install/Rubyfile" >"$tmp/requested"
  ruby -rrubygems - "$tmp" <<'RUBY'
dir = ARGV.fetch(0)
requested = File.readlines(File.join(dir, "requested"), chomp: true).uniq.sort
specs = Gem::Specification.to_a
installed = specs.group_by(&:name)
protected = specs.select(&:default_gem?).map(&:name)
begin
  require "bundled_gems"
  bundled = Gem::BUNDLED_GEMS
  protected.concat(bundled::SINCE.keys) if bundled.const_defined?(:SINCE)
  protected.concat(bundled::EXACT.values) if bundled.const_defined?(:EXACT)
  protected.concat(bundled::PREFIXED.keys) if bundled.const_defined?(:PREFIXED)
rescue LoadError
end
protected.concat(%w[debug matrix minitest net-ftp net-imap net-pop net-smtp power_assert
                    prime rake rbs readline repl_type_completor rexml rss rubygems-update test-unit typeprof])

wanted = requested | protected
wanted.each do |name|
  spec = installed[name]&.max_by(&:version)
  next unless spec
  spec.runtime_dependencies.each { |dep| wanted << dep.name unless wanted.include?(dep.name) }
end
File.open(File.join(dir, "remove"), "wb") { |f| f.puts(installed.keys - wanted) }
File.open(File.join(dir, "install"), "wb") { |f| f.puts(requested - installed.keys) }
RUBY
}

go_inventory() {
  command -v go >/dev/null
  wanted_packages "$DOTFILES_DIR/install/Gofile" | awk -F/ '{
    name = NF > 1 && $NF ~ /^v[0-9]+$/ ? $(NF-1) : $NF
    print name, $0
  }' >"$tmp/requested"
  cut -d' ' -f1 "$tmp/requested" | sort -u >"$tmp/want"
  bin=$(go env GOBIN)
  [ -n "$bin" ] || bin="$(go env GOPATH)/bin"
  go_suffix=
  if is_windows; then
    go_suffix=.exe
  fi
  if [ -d "$bin" ]; then
    if [ "$go_suffix" = .exe ]; then
      find "$bin" -maxdepth 1 -type f -name '*.exe' -exec basename {} .exe \; | awk '$0 != "go" && $0 != "gofmt"' | sort -u >"$tmp/have"
    else
      find "$bin" -maxdepth 1 -type f -perm -100 -exec basename {} \; | awk '$0 != "go" && $0 != "gofmt"' | sort -u >"$tmp/have"
    fi
  else
    : >"$tmp/have"
  fi
}

uv_inventory() {
  uv_package_names <"$DOTFILES_DIR/install/uv-file" | sort -u >"$tmp/want"
  uv tool list >"$tmp/list"
  awk '/^[[:alnum:]_][[:alnum:]_.-]* / { print $1 }' "$tmp/list" | sort -u >"$tmp/have"
}

uv_package_names() {
  awk 'NF && $1 !~ /^#/ { pkg=$1; sub(/\[.*/, "", pkg); sub(/[<>=!~@].*/, "", pkg); gsub(/[-_.]+/, "-", pkg); print tolower(pkg) }'
}

vicinae_package() (
  mise exec -- node --version
  build_dir="${XDG_CACHE_HOME:-$HOME/.cache}/vicinae-mise"
  mkdir -p "$build_dir"
  cp "$DOTFILES_DIR/install/vicinae/PKGBUILD" "$build_dir/PKGBUILD"
  cd "$build_dir"
  makepkg --syncdeps --install --needed --noconfirm
)

arch_packages() {
  require_command yay
  local packages=()
  while read -r pkg _ || [ -n "$pkg" ]; do
    [[ -z "$pkg" || "$pkg" == \#* ]] || packages+=("$pkg")
  done <"$DOTFILES_DIR/install/Archfile"
  vicinae_package
  if ((${#packages[@]})); then
    yay -S --needed --noconfirm "${packages[@]}"
  fi
}

winget_packages() {
  is_windows || return 0
  require_command winget
  wanted_packages "$DOTFILES_DIR/install/Wingetfile" | while IFS= read -r package; do
    winget list --id "$package" --exact --accept-source-agreements --disable-interactivity >/dev/null 2>&1 || winget install --id "$package" --exact --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
  done
}

node_install() {
  while IFS= read -r spec; do
    "$npm_cmd" install -g "$spec"
  done <"$tmp/install"
}

rust_install() {
  comm -23 "$tmp/want" "$tmp/have" | while IFS= read -r pkg; do
    [ -n "$pkg" ] && cargo install "$pkg"
  done
}

ruby_install() {
  while IFS= read -r gem; do
    gem install "$gem"
  done <"$tmp/install"
}

go_install() {
  while read -r name pkg; do
    [ -x "$bin/$name$go_suffix" ] || go install "$pkg@latest"
  done <"$tmp/requested"
}

uv_install() {
  awk 'NF && $1 !~ /^#/ { print }' "$DOTFILES_DIR/install/uv-file" | while IFS= read -r spec; do
    printf '%s\n' "$spec" | xargs uv tool install
  done
}

node_remove() { "$npm_cmd" uninstall -g "$@"; }
rust_remove() { cargo uninstall "$@"; }
ruby_remove() { gem uninstall -a -x --abort-on-dependent "$@"; }
go_remove() {
  for pkg; do
    target="$bin/$pkg$go_suffix"
    build=$(go version "$target" 2>/dev/null) || continue
    if [ -n "$build" ]; then
      rm -f "$target"
    fi
  done
}
uv_remove() { uv tool uninstall "$@"; }

reconcile_packages() (
  manager=$1
  mode=${2:-install}
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  "${manager}_inventory"
  [ -f "$tmp/remove" ] || comm -23 "$tmp/have" "$tmp/want" >"$tmp/remove"
  removals=()
  while IFS= read -r pkg; do
    [ -n "$pkg" ] && removals+=("$pkg")
  done <"$tmp/remove"
  if ((${#removals[@]})); then
    "${manager}_remove" "${removals[@]}"
  fi
  if [ "$mode" = install ]; then
    "${manager}_install"
    mise reshim
  fi
)

case "${1:-}" in
mise-sync) mise_sync ;;
mise-sync-only-software) mise_sync software ;;
clean-mise-installs) prune_mise_installs ;;
mise-packages) mise_packages ;;
mise-install) mise_install ;;
arch-packages) arch_packages ;;
vicinae-package) vicinae_package ;;
winget-packages) winget_packages ;;
install-language-packages) install_language_packages ;;
update-rubygems) update_rubygems ;;
node-packages | rust-packages | ruby-packages | go-packages | uv-packages) reconcile_packages "${1%-packages}" ;;
clean-node-packages | clean-rust-packages | clean-ruby-packages | clean-go-packages | clean-uv-packages)
  manager=${1#clean-}
  reconcile_packages "${manager%-packages}" clean
  ;;
*)
  printf '%s\n' "usage: $0 <package command>" >&2
  exit 2
  ;;
esac
