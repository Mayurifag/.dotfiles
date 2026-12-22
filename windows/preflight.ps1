# Preflight check for dotfiles setup — verifies all prerequisites before chezmoi init
# Run this in a NEW terminal after init.ps1 completes and manual steps (SSH + ejson) are done.
# Checks Git, Make, sh, git-crypt, chezmoi, ejson, ejson keys, EJSON_KEYDIR, and SSH.
#
# Usage:
#   Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Mayurifag/.dotfiles/master/windows/preflight.ps1" | Invoke-Expression

$ErrorActionPreference = "Continue"

Write-Host "--- Dotfiles Preflight Check ---" -ForegroundColor Cyan
Write-Host ""

$failed = @()

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  $failed += 'Run setup in an elevated PowerShell 7 terminal. The full chezmoi apply requires it.'
}

$setupDirs = @("$env:ProgramFiles\Git\bin", "$env:LOCALAPPDATA\mise\shims",
  "$HOME\.local\bin", "${env:ProgramFiles(x86)}\GnuWin32\bin")
$env:PATH = ($setupDirs + @($env:PATH -split ';' | Where-Object { $setupDirs -notcontains $_.TrimEnd('\') })) -join ';'

$tools = [ordered]@{
  git = 'Install Git for Windows with init.ps1.'
  gh = 'Install GitHub CLI with init.ps1.'
  mise = 'Install mise with init.ps1.'
  gcc = 'Install WinLibs POSIX UCRT with init.ps1.'
  bash = 'Ensure C:\Program Files\Git\bin is on PATH.'
  make = 'Check that GnuWin32.Make installed correctly.'
  sh = 'Check that Git for Windows installed correctly.'
  'git-crypt' = 'Install git-crypt with MSYS2 and rerun init.ps1 if the shim is missing.'
  chezmoi = 'Run init.ps1 to install chezmoi with mise.'
  ejson = 'Run init.ps1 to install ejson with mise.'
  netbird = 'Install NetBird with init.ps1.'
}
foreach ($tool in $tools.Keys) {
  Write-Host -NoNewline "  $($tool.PadRight(16, '.')) "
  $command = Get-Command $tool -CommandType Application -TotalCount 1 -ErrorAction SilentlyContinue
  if ($command) {
    $versionArg = if ($tool -eq 'netbird') { 'version' } else { '--version' }
    $version = & $command $versionArg 2>&1
    if ($?) {
      if ($tool -eq 'chezmoi') { $chezmoiCmd = $command }
      Write-Host "PASS ($($version | Select-Object -First 1))" -ForegroundColor Green
      continue
    }
  }
  Write-Host "FAIL" -ForegroundColor Red
  $failed += "${tool}: not found or could not run. $($tools[$tool])"
}

Write-Host -NoNewline "  ejson keys ...... "
$ejsonKeysDir = [Environment]::GetEnvironmentVariable('EJSON_KEYDIR', 'User')
if (-not $ejsonKeysDir -or $env:EJSON_KEYDIR -ne $ejsonKeysDir) {
  Write-Host "FAIL" -ForegroundColor Red
  $failed += 'EJSON_KEYDIR: run init.ps1 and open a new terminal to load the user setting.'
} elseif (-not (Test-Path -LiteralPath $ejsonKeysDir -PathType Container) -or
          -not (Get-ChildItem -LiteralPath $ejsonKeysDir -File -ErrorAction SilentlyContinue)) {
  Write-Host "FAIL" -ForegroundColor Red
  $failed += 'ejson keys: EJSON_KEYDIR is missing, empty, or unreadable. Symlink the keys directory as described in windows/INSTRUCTION.md.'
} else {
  Write-Host "PASS" -ForegroundColor Green
}

Write-Host -NoNewline "  ssh key ......... "
$sshOutput = ssh-add -l 2>&1
if ($? -and $sshOutput) {
  $keyCount = ($sshOutput | Measure-Object -Line).Lines
  Write-Host "PASS ($keyCount key(s) loaded)" -ForegroundColor Green
} else {
  Write-Host "FAIL" -ForegroundColor Red
  $failed += "ssh key: no keys loaded. Open KeePassXC -> enable SSH Agent integration -> add your key."
}

Write-Host ""

# Results
if ($failed.Count -gt 0) {
  Write-Host "========================================" -ForegroundColor Red
  Write-Host "  PREFLIGHT FAILED — $($failed.Count) check(s) not passed" -ForegroundColor Red
  Write-Host "========================================" -ForegroundColor Red
  Write-Host ""
  foreach ($msg in $failed) {
    Write-Host "  - $msg" -ForegroundColor Yellow
  }
  Write-Host ""
  Write-Host "Fix the issues above and run this script again." -ForegroundColor White
  exit 1
}

Write-Host "========================================" -ForegroundColor Green
Write-Host "  ALL CHECKS PASSED" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Ready to initialize chezmoi with your dotfiles." -ForegroundColor White
Write-Host "This will run: chezmoi init git@github.com:Mayurifag/.dotfiles.git --ssh" -ForegroundColor White
Write-Host ""

Read-Host "Press Enter to continue, or Ctrl+C to cancel"

Write-Host ""
Write-Host "Running chezmoi init..." -ForegroundColor Cyan
& $chezmoiCmd init git@github.com:Mayurifag/.dotfiles.git --ssh

if ($LASTEXITCODE -eq 0) {
  Write-Host ""
  Write-Host "========================================" -ForegroundColor Green
  Write-Host "  chezmoi init complete!" -ForegroundColor Green
  Write-Host "========================================" -ForegroundColor Green
  Write-Host ""
  Write-Host "Next steps:" -ForegroundColor Yellow
  Write-Host '  $env:GH_TELEMETRY = "false"' -ForegroundColor White
  Write-Host '  gh auth login' -ForegroundColor White
  Write-Host '  netbird up' -ForegroundColor White
  Write-Host '  chezmoi apply --exclude=scripts "$HOME/.config/mise/config.local.toml" "$HOME/.config/mise/config.toml"' -ForegroundColor White
  Write-Host '  make -C (chezmoi source-path) mise-packages' -ForegroundColor White
  Write-Host '  chezmoi diff    # preview remaining changes' -ForegroundColor White
  Write-Host '  chezmoi apply   # apply dotfiles' -ForegroundColor White
} else {
  Write-Host ""
  Write-Host "chezmoi init failed. Check the error above." -ForegroundColor Red
  exit 1
}
