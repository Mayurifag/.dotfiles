# Windows environment setup instruction

## System preparation

- Make sure you are an Administrator user. TODO: instructions for RU/EN + switch to user
- Setup drivers
- Layout switch hotkey has to be CTRL+SHIFT
- Setup external disks (NAS/router/...)
- Setup OpenCloud
- Setup KeepassXC
- Activate all [tweaks](./tweaks/)
- Make sure `winget` is installed

Run `init.ps1` in an elevated PowerShell 7 terminal. It installs Winget apps and uses mise to install chezmoi and ejson:

```powershell
Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Mayurifag/.dotfiles/master/windows/init.ps1" | Invoke-Expression
```

## Manual setup (after init.ps1)

### SSH Key

Open KeePassXC → Settings → SSH Agent → Enable SSH Agent integration. Then enable the SSH key entry in your KeePass
database for agent use. Verify:

```powershell
ssh-add -l
```

### EJSON Keys

Symlink the ejson keys directory and set `EJSON_KEYDIR` (ejson defaults to `/opt/ejson/keys` on all platforms, which
doesn't exist on Windows):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ejson" | Out-Null; cmd /c mklink /D "%USERPROFILE%\.ejson\keys" "D:\OpenCloud\Personal\Software\dotfiles\ejson\keys"
[System.Environment]::SetEnvironmentVariable("EJSON_KEYDIR", "$env:USERPROFILE\.ejson\keys", "User")
```

### git-crypt

`git-crypt` comes from MSYS2. The setup script installs a small `~/.local/bin/git-crypt.cmd` shim so only
`git-crypt.exe` is exposed to PowerShell and other Windows shells.

Verify it with:

```powershell
& "$HOME/.local/bin/git-crypt.cmd" --version
```

If it is missing, install it with MSYS2:

```powershell
& 'C:\msys64\usr\bin\bash.exe' -lc 'pacman -S --noconfirm git-crypt'
```

## Preflight & chezmoi init

Open a **new elevated PowerShell 7 terminal** as the same user. Run preflight and the remaining setup commands in that
terminal:

```powershell
Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Mayurifag/.dotfiles/master/windows/preflight.ps1" | Invoke-Expression
```

This adds the setup tools to `PATH` for this terminal, checks the prerequisites, and runs
`chezmoi init git@github.com:Mayurifag/.dotfiles.git --ssh`.

## After chezmoi init

If Task Scheduler still lists **Developer Cleanup**,
[retire the old job](../install/MAINTENANCE.md#retire-the-old-developer-cleanup-job).
If **OpenCode Auto Update** still runs `.local\bin\mise-auto-update`, wait for any active run to finish and remove
that task before applying.

Sign in before the first apply. BatteryHub setup uses GitHub CLI to download the installer. OpenCode needs the
NetBird address. Set the telemetry opt-out for this terminal. The full apply sets it for future terminals.

```powershell
$env:GH_TELEMETRY = 'false'
gh auth login
# → GitHub.com → SSH → Login with a web browser
netbird up
```

Apply both mise files first to preserve the active OpenCode version. The shared package installer sets up the
runtimes that the full apply needs. It can remove global packages not listed in the repository. If a command fails,
stop before running the next one.

```powershell
chezmoi apply --exclude=scripts "$HOME/.config/mise/config.local.toml" "$HOME/.config/mise/config.toml"
make -C (chezmoi source-path) mise-packages
chezmoi diff    # preview remaining changes
chezmoi apply   # apply dotfiles
```

Chezmoi installs [BatteryHub Taskbar](https://github.com/ferloom/Wireless-Device-Battery-Monitor) for the current user
and enables startup. Setup verifies the unsigned installer against a pinned SHA-256 hash. The app starts at the next
sign-in and asks whether to enable automatic updates.

## Other

- Import and DO NOT FORGET ultimately TRUST gpg key (TODO: full docs)
- Setup espanso (it will write itself into PATH)
- Setup Obsidian
- Setup [Browsers.app](https://browsers.software/) as default browser
- Make [steam silent](https://leo3418.github.io/2023/07/15/minimize-steam-for-game-shortcuts.html) (requires script)
- [Enable emoji flags (chrome/...)](https://github.com/tuannvbg/unicode-flags-for-windows)
- Setup Helium with profile sync

## TODO

- [ ] Setup VSCode - sync settings
- [ ] Install GitComet, put `gitcomet.exe` on PATH, and verify system Git and SSH configuration
- [ ] Everything with settings for Windhawk
- [ ] Altsnap
- [ ] JPEGView - setup with cfg from Opencloud / migrate here
- [ ] LocalSend - desktop shortcut from Opencloud
- [ ] ShareX - autostart
- [ ] WinAero - not sure what exactly to tweak. Hidden drives hiding?
- [ ] simplewall - but needs to have pareto principle setup
- [ ] Local LLM?
- [ ] Wait for `mise` to support `winget` backend and migrate to it. <https://github.com/jdx/mise/discussions/8311>
