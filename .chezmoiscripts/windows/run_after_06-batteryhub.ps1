#Requires -Version 7.4
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

Write-Host '[chezmoi] running windows/batteryhub'

$release = '2.9'
$version = [version]"$release.0"
$checksum = '4d7fee280aea747377e09b38e91611094b10d156320192711f8609374b6095c1'
$app = Join-Path $env:LOCALAPPDATA 'Programs\BatteryHub\Taskbar\batteryhub-taskbar.exe'
$uninstall = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BatteryHub Taskbar'
function Test-BatteryHubInstallation {
    $installed = Get-ItemProperty -LiteralPath $uninstall -ErrorAction SilentlyContinue
    $installedVersion = [version]'0.0'
    (Test-Path -LiteralPath $app -PathType Leaf) -and
        [version]::TryParse($installed.DisplayVersion, [ref]$installedVersion) -and
        $installedVersion -ge $version
}

if (-not (Test-BatteryHubInstallation)) {
    if (Get-Process -Name 'batteryhub-taskbar' -ErrorAction SilentlyContinue) {
        Write-Warning '[batteryhub] BatteryHub is running; install the pinned version after it exits.'
        return
    }

    $stage = Join-Path $env:TEMP "batteryhub-$([guid]::NewGuid())"
    New-Item -ItemType Directory -Path $stage | Out-Null
    try {
        $asset = "BatteryHub-Taskbar-Setup-v$release.exe"
        $setup = Join-Path $stage $asset
        & gh release download "v$release" --repo 'ferloom/Wireless-Device-Battery-Monitor' --pattern $asset --output $setup
        if ((Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash -ne $checksum) {
            throw '[batteryhub] Installer checksum mismatch.'
        }

        $oldTemp = $env:TEMP
        $oldTmp = $env:TMP
        try {
            $env:TEMP = $stage
            $env:TMP = $stage
            $arguments = '/install', '/S', '/autostart=yes', '/desktop=no', '/nolaunch', '/nonotify'
            $process = Start-Process -FilePath $setup -ArgumentList $arguments -NoNewWindow -Wait -PassThru
            if ($process.ExitCode -ne 0) {
                throw "[batteryhub] Installer failed (exit $($process.ExitCode))."
            }
        } finally {
            $env:TEMP = $oldTemp
            $env:TMP = $oldTmp
        }
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
    if (-not (Test-BatteryHubInstallation)) {
        throw '[batteryhub] Installation verification failed.'
    }
}

$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (-not (Test-Path -LiteralPath $run)) {
    New-Item -Path $run | Out-Null
}
$startup = Get-Item -LiteralPath $run
if ($null -eq $startup.GetValue('BatteryHub Taskbar')) {
    New-ItemProperty -LiteralPath $run -Name 'BatteryHub Taskbar' -Value "`"$app`"" -PropertyType String | Out-Null
}
if ($startup.GetValue('BatteryHub Taskbar') -ne "`"$app`"") {
    throw '[batteryhub] Unexpected BatteryHub Taskbar startup command. Check the Run entry.'
}

$legacy = $startup.GetValue('WirelessBattery')
if ($legacy -match '^".+[\\/]mise[\\/]installs[\\/]github-krisgfx9-wireless-device-battery-monitor[\\/].+[\\/]WirelessBattery\.exe"$') {
    Remove-ItemProperty -LiteralPath $run -Name 'WirelessBattery'
}
$legacy = $startup.GetValue('KJ-BatteryHub')
if ($legacy -match '^".+[\\/]mise[\\/]installs[\\/]github-kjerne-kj-batteryhub[\\/].+[\\/]KJ-BatteryHub\.exe"$') {
    Remove-ItemProperty -LiteralPath $run -Name 'KJ-BatteryHub'
}
