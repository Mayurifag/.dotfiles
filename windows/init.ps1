# Idempotent setup script for Windows environment

$ErrorActionPreference = "Stop"

Write-Host "--- Starting Windows Environment Setup ---" -ForegroundColor Cyan

# Check for Administrator privileges
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Write-Host "Error: You do not have Administrator rights to run this script!" -ForegroundColor Red
  Write-Host "Please close this window and re-run PowerShell as Administrator." -ForegroundColor Yellow
  exit 1
}

# Set Execution Policy
Write-Host "`n[1/16] Setting Execution Policy..."
$currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($currentPolicy -ne "RemoteSigned") {
  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
}

# Enable Developer Mode
Write-Host "`n[2/16] Enabling Developer Mode..."
$devRegPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock"
if (!(Test-Path $devRegPath)) { New-Item -Path $devRegPath -Force | Out-Null }
Set-ItemProperty -Path $devRegPath -Name "AllowDevelopmentWithoutDevLicense" -Value 1 -Force
Set-ItemProperty -Path $devRegPath -Name "AllowAllTrustedApps" -Value 1 -Force

# UI Customization (Dark Theme, Taskbar Left, Disable Bing Search)
Write-Host "`n[3/16] Applying UI Preferences (Dark Theme, Taskbar Left, No Bing)..."
$personalize = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
Set-ItemProperty -Path $personalize -Name "AppsUseLightTheme" -Value 0 -Force
Set-ItemProperty -Path $personalize -Name "SystemUsesLightTheme" -Value 0 -Force

$advanced = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
Set-ItemProperty -Path $advanced -Name "TaskbarAl" -Value 0 -Force # Left alignment

$search = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"
if (!(Test-Path $search)) { New-Item -Path $search -Force | Out-Null }
Set-ItemProperty -Path $search -Name "BingSearchEnabled" -Value 0 -Force
Set-ItemProperty -Path $search -Name "CortanaConsent" -Value 0 -Force

# Explorer Preferences
Write-Host "`n[4/16] Configuring Explorer (Show Hidden, Show Extensions)..."
Set-ItemProperty -Path $advanced -Name "Hidden" -Value 1 -Force
Set-ItemProperty -Path $advanced -Name "HideFileExt" -Value 0 -Force

# Check and Install OpenSSH Client
Write-Host "`n[5/16] Checking OpenSSH Client..."
$sshCapability = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Client*'
if ($sshCapability.State -ne 'Installed') {
  Add-WindowsCapability -Online -Name $sshCapability.Name | Out-Null
}

# Configure SSH Agent Service
Write-Host "`n[6/16] Configuring SSH Agent Service..."
Set-Service -Name ssh-agent -StartupType Automatic
if ((Get-Service ssh-agent).Status -ne "Running") { Start-Service ssh-agent }

# Enable WSL2
Write-Host "`n[7/16] Enabling WSL2 (VirtualMachinePlatform + Windows Subsystem for Linux)..."
$wslState = (Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux).State
$vmState = (Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform).State
if ($wslState -ne "Enabled") {
  Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart | Out-Null
  Write-Host "  WSL feature enabled (restart required before first use)." -ForegroundColor Yellow
}
else {
  Write-Host "  WSL feature already enabled." -ForegroundColor Green
}
if ($vmState -ne "Enabled") {
  Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart | Out-Null
  Write-Host "  VirtualMachinePlatform enabled (restart required before first use)." -ForegroundColor Yellow
}
else {
  Write-Host "  VirtualMachinePlatform already enabled." -ForegroundColor Green
}
wsl --set-default-version 2
if ($LASTEXITCODE -ne 0) {
  Write-Warning "Could not set WSL2 as the default. Retry 'wsl --set-default-version 2' after restarting."
}

# Download and Install apps via Winget
Write-Host "`n[8/16] Installing apps via Winget..."
$dotfilesUrl = "https://raw.githubusercontent.com/Mayurifag/.dotfiles/master"
$readManifest = {
  param($file)
  $manifest = Invoke-RestMethod -Uri "$dotfilesUrl/install/$file"
  $manifest -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^#' }
}
foreach ($app in (& $readManifest Wingetfile)) {
  Write-Host "Installing $app..." -ForegroundColor Yellow
  winget install --id $app --exact --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) {
    winget list --id $app --exact --accept-source-agreements --disable-interactivity | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Winget could not install or find $app." }
  }
}

# Refresh Environment Variables for the current process
Write-Host "`n[9/16] Refreshing environment PATH..."
$refreshPath = {
  $env:PATH = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
  foreach ($dir in "C:\Program Files (x86)\GnuWin32\bin", "C:\Program Files\Git\usr\bin", "C:\Program Files\Git\mingw64\bin",
      "$env:LOCALAPPDATA\mise\shims", "C:\Program Files\Docker\Docker\resources\bin") {
    if ((Test-Path -LiteralPath $dir) -and ($env:PATH -split ';') -notcontains $dir) {
      $env:PATH = "$dir;$env:PATH"
    }
  }
}
& $refreshPath

Write-Host "`n[10/16] Installing git-crypt shim..."
$gitCryptShimDir = Join-Path $HOME ".local\bin"
$gitCryptShim = Join-Path $gitCryptShimDir "git-crypt.cmd"
$gitCryptShimBody = @'
@echo off
setlocal
if not defined GIT_CONFIG_GLOBAL set "GIT_CONFIG_GLOBAL=%USERPROFILE%\.gitconfig"
"C:\msys64\usr\bin\git-crypt.exe" %*
'@
if (!(Test-Path $gitCryptShimDir)) { New-Item -ItemType Directory -Path $gitCryptShimDir -Force | Out-Null }
if (!(Test-Path $gitCryptShim) -or (Get-Content -Raw $gitCryptShim) -ne $gitCryptShimBody) {
  Set-Content -Path $gitCryptShim -Value $gitCryptShimBody -NoNewline
}
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (($userPath -split ';').TrimEnd('\') -notcontains $gitCryptShimDir) {
  $updatedPath = (@($userPath, $gitCryptShimDir) | Where-Object { $_ }) -join ';'
  [Environment]::SetEnvironmentVariable("Path", $updatedPath, "User")
}

# Configure mise in PowerShell profile
# Always target the PS7 profile explicitly — using $PROFILE here would write to the
# PS5.1 profile if init.ps1 is invoked via powershell.exe instead of pwsh.exe.
Write-Host "`n[11/16] Configuring mise in PowerShell profile..."
$ps7Profile = "$env:USERPROFILE\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
$profileDir = Split-Path -Parent $ps7Profile
if (!(Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }
$miseLine = 'mise activate pwsh | Out-String | Invoke-Expression'
if (!(Test-Path $ps7Profile) -or !(Select-String -Path $ps7Profile -Pattern 'mise activate pwsh', 'DotfilesProfile\.psm1' -Quiet)) {
  Add-Content -Path $ps7Profile -Value $miseLine
}

Write-Host "`n[12/16] Checking make..."
if (Get-Command make -ErrorAction SilentlyContinue) {
  Write-Host "  make found: $(make --version 2>&1 | Select-Object -First 1)" -ForegroundColor Green
}
else {
  Write-Host "  Warning: make not found on PATH. GnuWin32.Make may not have installed correctly." -ForegroundColor Yellow
  Write-Host "  This is non-blocking — packages will be installed directly." -ForegroundColor Yellow
}

# Bootstrap mise config (chezmoi hasn't run yet — download from GitHub)
Write-Host "`n[13/16] Bootstrapping mise config..."
$miseConfigDir = Join-Path $HOME ".config\mise"
$miseConfigFile = Join-Path $miseConfigDir "config.toml"

if (!(Test-Path $miseConfigFile) -or (Get-Content -Raw $miseConfigFile) -match '\[%|(?m)^\s*\{\{-?\s*/\*\s*chezmoi:template:') {
  $rawConfig = Invoke-RestMethod -Uri "$dotfilesUrl/dot_config/mise/config.toml.tmpl"

  if (!(Test-Path $miseConfigDir)) {
    New-Item -ItemType Directory -Path $miseConfigDir -Force | Out-Null
  }
  $templateData = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-$([guid]::NewGuid()).toml"
  $chezmoiArgs = @("--config", "NUL", "--config-format", "toml", "--source", $miseConfigDir,
    "--override-data-file", $templateData,
    "execute-template", "--left-delimiter", "[%", "--right-delimiter", "%]")
  $chezmoiPin = [regex]::Matches($rawConfig, '(?m)^chezmoi\s*=\s*"(\d+\.\d+\.\d+)"\s*$')
  if ($chezmoiPin.Count -ne 1) { throw "Expected one exact chezmoi version in the mise template." }
  # Do not let mise load the broken config while bootstrapping its renderer.
  $previousIgnoredConfigs = $env:MISE_IGNORED_CONFIG_PATHS
  try {
    Invoke-RestMethod -Uri "$dotfilesUrl/.chezmoidata.toml" -OutFile $templateData
    $env:MISE_IGNORED_CONFIG_PATHS = (@($previousIgnoredConfigs, $miseConfigFile) | Where-Object { $_ }) -join [IO.Path]::PathSeparator
    $cleanConfig = $rawConfig | mise exec --yes "chezmoi@$($chezmoiPin[0].Groups[1].Value)" -- chezmoi @chezmoiArgs
    if ($LASTEXITCODE -ne 0) { throw "Failed to render the mise config with chezmoi." }
  }
  finally {
    $env:MISE_IGNORED_CONFIG_PATHS = $previousIgnoredConfigs
    if (Test-Path -LiteralPath $templateData) { Remove-Item -LiteralPath $templateData }
  }
  Set-Content -Path $miseConfigFile -Value ($cleanConfig -join "`n") -NoNewline -Encoding utf8
  Write-Host "  Created or repaired Windows mise config at $miseConfigFile" -ForegroundColor Green
}
else {
  Write-Host "  mise config has no unresolved template markers at $miseConfigFile — preserving" -ForegroundColor Green
}

# Install mise runtimes
Write-Host "`n[14/16] Installing mise runtimes (node, go, python, rust, ruby, uv, bun, chezmoi, ...)..."
Write-Host "  This may take several minutes on first run." -ForegroundColor Yellow
mise install --yes
if ($LASTEXITCODE -ne 0) { throw "Failed to install mise runtimes." }

# Refresh PATH to pick up mise shims
& $refreshPath
mise bootstrap services apply --yes
if ($LASTEXITCODE -ne 0) { throw "Failed to apply mise services." }

# Install language packages (npm, cargo, go, gem, uv)
Write-Host "`n[15/16] Installing language packages..."
$packages = @{}
foreach ($file in "npmfile", "Rustfile", "Gofile", "Rubyfile", "uv-file") {
  $packages[$file] = @(& $readManifest $file)
}

Write-Host "  Installing npm global packages..." -ForegroundColor Yellow
$npmPkgs = $packages.npmfile
if ($npmPkgs.Count) {
  npm install -g @npmPkgs
  if ($LASTEXITCODE -ne 0) { throw "Failed to install npm packages." }
}

Write-Host "  Installing Rust packages (cargo)..." -ForegroundColor Yellow
foreach ($pkg in $packages.Rustfile) {
  cargo install $pkg
  if ($LASTEXITCODE -ne 0) { throw "Failed to install Rust package: $pkg" }
}

Write-Host "  Installing Go packages..." -ForegroundColor Yellow
foreach ($pkg in $packages.Gofile) {
  go install "$pkg@latest"
  if ($LASTEXITCODE -ne 0) { throw "Failed to install Go package: $pkg" }
}

Write-Host "  Installing Ruby gems..." -ForegroundColor Yellow
gem update --system
if ($LASTEXITCODE -ne 0) { throw "Failed to update RubyGems." }
$rubyPkgs = $packages.Rubyfile
if ($rubyPkgs.Count) {
  gem install @rubyPkgs
  if ($LASTEXITCODE -ne 0) { throw "Failed to install Ruby gems." }
}

Write-Host "  Installing uv tools..." -ForegroundColor Yellow
foreach ($pkg in $packages["uv-file"]) {
  $uvArgs = -split $pkg
  uv tool install @uvArgs
  if ($LASTEXITCODE -ne 0) { throw "Failed to install uv tool: $($uvArgs[0])" }
}

Write-Host "  Language packages installed." -ForegroundColor Green

# Set EJSON_KEYDIR user environment variable (ejson defaults to /opt/ejson/keys on all platforms)
Write-Host "`n[16/16] Setting EJSON_KEYDIR environment variable..."
$ejsonKeyDir = Join-Path $env:USERPROFILE ".ejson\keys"
[System.Environment]::SetEnvironmentVariable("EJSON_KEYDIR", $ejsonKeyDir, "User")
$env:EJSON_KEYDIR = $ejsonKeyDir
Write-Host "  EJSON_KEYDIR set to: $ejsonKeyDir" -ForegroundColor Green

# Post-install instructions
Write-Host "`nSetup complete! Manual steps remaining:" -ForegroundColor Cyan
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  NEXT STEPS (do these in order):" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Restart your PC if WSL2 features were just enabled above." -ForegroundColor Yellow
Write-Host "   After restart, Docker Desktop first launch will finish WSL2 backend setup." -ForegroundColor White
Write-Host ""
Write-Host "2. SSH Key (KeePassXC):" -ForegroundColor Yellow
Write-Host "   Open KeePassXC -> Settings -> SSH Agent -> Enable SSH Agent integration." -ForegroundColor White
Write-Host "   Then enable the SSH key entry in your KeePass database for agent use." -ForegroundColor White
Write-Host "   Verify with: ssh-add -l" -ForegroundColor White
Write-Host ""
Write-Host "3. EJSON Keys:" -ForegroundColor Yellow
Write-Host '   New-Item -ItemType Directory -Force "$env:USERPROFILE\.ejson" | Out-Null; cmd /c mklink /D "%USERPROFILE%\.ejson\keys" "D:\OpenCloud\Personal\Software\dotfiles\ejson\keys"' -ForegroundColor White
Write-Host ""
Write-Host "4. Run preflight check (IN A NEW TERMINAL!!!):" -ForegroundColor Yellow
Write-Host '   Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Mayurifag/.dotfiles/master/windows/preflight.ps1" | Invoke-Expression' -ForegroundColor Green
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
