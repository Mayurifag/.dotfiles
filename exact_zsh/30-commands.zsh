if_command_exists() {
  command -v "$1" >/dev/null 2>&1
}

pollCommand() {
  while true; do
    clear
    $@
    sleep 1
  done
}

prg() {
  git pull -a >/dev/null || return

  local current branch answer merged
  local -a branches
  current=$(git branch --show-current) || return
  merged=$(git for-each-ref --merged=HEAD --format='%(refname:strip=2)' refs/heads/) || return
  for branch in "${(@f)merged}"; do
    [[ -z $branch || $branch == "$current" || $branch == main || $branch == master ]] && continue
    branches+=("$branch")
  done

  if (( ${#branches} == 0 )); then
    echo 'No branches to delete.'
    return
  fi

  printf '%s\n' "${branches[@]}"
  echo 'Delete these branches merged into the current branch? (y/N)'
  read -r answer || return 1
  case $answer in
  [Yy] | [Yy][Ee][Ss]) ;;
  *) return ;;
  esac

  git remote prune origin
  git branch -d -- "${branches[@]}"
}

if if_command_exists systemctl; then
  start() {
    sudo systemctl start $1.service
  }
  restart() {
    sudo systemctl restart $1.service
  }
  stop() {
    sudo systemctl stop $1.service
  }
  enable() {
    sudo systemctl enable $1.service
  }
  status() {
    sudo systemctl status $1.service
  }
  disable() {
    sudo systemctl disable $1.service
  }
fi

# Create a new directory and enter it
mkcd() { [ -n "$1" ] && mkdir -p "$@" && builtin cd "$1"; }
backup() { cp "$1"{,.bak}; }

if if_command_exists aspell; then
  # Usage: spl paranoya
  # & paranoya 8 0: paranoia, Parana, paranoiac (as you see the first option after the 0, gives the correct spelling
  spl() {
    aspell -a <<<"$1"
  }
fi

# Delete a given line number in the known_hosts file.
# Alternative: ssh-keygen -R 182.123.212.21
knownrm() {
  re='^[0-9]+$'
  if ! [[ $1 =~ $re ]]; then
    echo "error: line number missing" >&2
  elif [[ $OSTYPE == darwin* ]]; then
    sed -i '' "${1}d" ~/.ssh/known_hosts
  else
    sed -i "${1}d" ~/.ssh/known_hosts
  fi
}

gcd() {
  local dir
  dir=$(command clone-repo "${1:-}") && builtin cd -- "$dir"
}

grom() {
  local -a candidates=(refs/remotes/origin/{main,master,dev,source}) available
  available=($(git for-each-ref --format='%(refname)' "${candidates[@]}")) || return
  local -a matches=("${(@)candidates:*available}")
  if (( ! $#matches )); then
    echo "No origin/main, origin/master, origin/dev, or origin/source branch exists." >&2
    return 1
  fi

  LEFTHOOK=0 git rebase -i "$matches[1]" && git submodule update --init --recursive
}

remove_audio() {
  ffmpeg -i $1 -c copy -an onlyVideo.mp4
}

ports() {
  sudo lsof -iTCP -sTCP:LISTEN -n -P | awk 'NR>1 {print $9, $1, $2}' | sed 's/.*://' | while read port process pid; do echo "Port $port: $(ps -p $pid -o command= | sed 's/^-//') (PID: $pid)"; done | sort -n
}

mvln() {
  if ((ARGC != 2)); then
    echo "Usage: mvln <source> <destination>" >&2
    return 1
  fi

  local source="${1%/}" target="$2"

  if [ ! -e "$source" ]; then
    echo "mvln: source '$source' does not exist" >&2
    return 1
  fi

  [[ -d "$target" ]] && target="${target%/}/${source:t}"
  if [[ -L "$target" ]]; then
    echo "mvln: refusing to overwrite '$target'" >&2
    return 1
  fi
  if [[ -L "$source" && "${source:h:P}" != "${target:h:P}" && "$(readlink -- "$source")" != /* ]]; then
    echo "mvln: moving a relative symlink to another directory would change its target" >&2
    return 1
  fi
  mv -vn -- "$source" "$2" || return
  if [[ -e "$source" || -L "$source" ]]; then
    echo "mvln: refusing to overwrite '$target'" >&2
    return 1
  fi
  ln -s -- "${target:h:P}/${target:t}" "$source"
}

lnsf() {
  if [[ -f "$1" ]]; then
    ln -sf "$1" "$2"
  elif [[ -L "$2" && ! -e "$2" ]]; then # If the source is missing, remove a broken link if it exists
    rm -f "$2"
  fi
}

cleaner() {
  _cleaner_confirm() {
    local prompt="$1 (Y/n) "
    local response
    read "response?$prompt" || return 1
    case "$response" in
      "" | [Yy] | [Yy][Ee][Ss]) return 0 ;;
      *) return 1 ;;
    esac
  }

  _cleaner_run() {
    local label="$1"
    shift
    if _cleaner_confirm "Clean $label?"; then
      echo "Cleaning $label..."
      "$@"
    fi
  }

  if_command_exists docker && _cleaner_run "unused Docker resources" docker system prune -a --volumes
  if_command_exists yay && _cleaner_run "yay cache" yay -Scc
  if_command_exists brew && _cleaner_run "Homebrew" brew cleanup
  if_command_exists mise && _cleaner_run "mise cache" mise cache clear
  if_command_exists npm && _cleaner_run "npm cache" npm cache clean --force
  if_command_exists uv && _cleaner_run "uv cache" uv cache clean
  if_command_exists cargo && _cleaner_run "cargo cache" cargo cache -a
  if_command_exists gem && _cleaner_run "old gem versions" gem cleanup
  if_command_exists claude-clean && _cleaner_run "Claude Code cache" claude-clean

  echo "Cleaning process finished."
}

fixntfs() {
  local device uuid response mount_point
  while read -r -u 3 device uuid; do
    echo "--- Checking $device (${uuid:-<no UUID>}) ---"

    if findmnt -n --source "$device" >/dev/null; then
      echo "Status: Already mounted. Skipping."
      echo ""
      continue
    fi

    # Try to find mount point by device, then by UUID from /etc/fstab
    mount_point=$(findmnt -n -o TARGET --source "$device" 2>/dev/null)
    if [[ -z "$mount_point" ]]; then
      # Search fstab for device or UUID
      mount_point=$(awk -v dev="$device" -v uuid="UUID=$uuid" '($1==dev || $1==uuid){print $2; exit}' /etc/fstab)
    fi

    if [[ -z "$mount_point" ]]; then
      echo "Status: No mount point found in /etc/fstab. Skipping."
      echo ""
      continue
    fi

    echo "Status: Not mounted. Attempting to mount at $mount_point..."
    if sudo mount "$mount_point" 2>/dev/null; then
      echo "Success: Mounted successfully at $mount_point."
    else
      echo "Failure: Could not mount partition."
      if read -r "response?Attempt to fix with 'ntfsfix -bd'? (Y/n) " &&
         [[ -z "$response" || "$response" == [Yy] ]]; then
        echo "Running: sudo ntfsfix -bd $device"
        sudo ntfsfix -bd "$device"
        echo "Fix attempt finished. Retrying mount..."
        if sudo mount "$mount_point"; then
          echo "Success: Mounted successfully at $mount_point after fix."
        else
          echo "Failure: Still unable to mount after fix."
        fi
      fi
    fi
    echo ""
  done 3< <(lsblk -n -l -o NAME,FSTYPE,UUID | awk '$2=="ntfs"{print "/dev/"$1, $3}')
}

cs-unban-me() {
  local MY_IP

  MY_IP=$(curl -fs https://api.ipify.org) || return 1
  MY_IP=$(python3 -I -c '
import ipaddress, sys
try:
    address = ipaddress.ip_address(sys.stdin.read().strip())
except ValueError:
    sys.exit("Invalid public IP address")
if getattr(address, "scope_id", None):
    sys.exit("Unexpected scoped IPv6 address")
print(address)
' <<< "$MY_IP") || return 1

  ssh -T \
    -o RemoteCommand=none \
    -o RequestTTY=no \
    c1v \
    "ids=\$(docker exec crowdsec cscli alerts list -i ${MY_IP} -o raw --color no | awk -F, 'NR>1 {print \$1}' | xargs); \
    if [ -n \"\$ids\" ]; then \
      echo \">>> Inspecting alerts: \$ids\"; \
      docker exec crowdsec cscli alerts inspect \$ids --color no; \
      echo \">>> Deleting alerts for ${MY_IP}\"; \
      docker exec crowdsec cscli alerts delete -i ${MY_IP}; \
    else \
      echo \">>> No alerts found for ${MY_IP}\"; \
    fi; \
    echo \">>> Deleting decisions (unban) for ${MY_IP}\"; \
    docker exec crowdsec cscli decisions delete -i ${MY_IP}"
}

unalias q 2>/dev/null
q() {
  if if_command_exists yawn-debug; then
    echo "Executing yawn-debug"
    yawn-debug "$@"
  elif if_command_exists yawn; then
    yawn "$@"
  else
    echo "No yawn executable found." >&2
    return 1
  fi
}

_make_directory() {
  local arg depth dir="$PWD"
  for arg; do
    case "$arg" in
      --) break ;;
      -C*|-f*|--directory|--directory=*|--file|--file=*|--makefile|--makefile=*) return 1 ;;
    esac
  done
  for depth in {0..3}; do
    if [[ -f "$dir/GNUmakefile" || -f "$dir/Makefile" || -f "$dir/makefile" ]]; then
      REPLY=$dir
      return 0
    fi
    [[ "$dir" == / ]] && break
    dir=${dir:h}
  done
  return 1
}

make() {
  local REPLY
  if _make_directory "$@" && [[ "$REPLY" != "$PWD" ]]; then
    print -ru2 -- "Makefile found in: $REPLY"
    (builtin cd -- "$REPLY" && command make "$@")
  else
    command make "$@"
  fi
}

function cd {
  if (( $+functions[z] )); then
    z "$@"
  else
    builtin cd "$@"
  fi
}
