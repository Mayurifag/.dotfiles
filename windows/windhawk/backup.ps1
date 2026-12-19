[CmdletBinding()]
param([switch]$Quiet)

$ErrorActionPreference = 'Stop'

if (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'chezmoi-windhawk-restore.pending')) {
    throw '[windhawk-backup] Restore incomplete. Retry chezmoi apply as administrator before backing up.'
}

$profileDst = Join-Path $PSScriptRoot 'userprofile.json'
$regDst = Join-Path $PSScriptRoot 'mods-settings.reg'
$stage = Join-Path $PSScriptRoot ([guid]::NewGuid().ToString())
$profileTmp = Join-Path $stage 'userprofile.json'
$regTmp = Join-Path $stage 'mods-settings.reg'
$previous = Join-Path $stage 'previous.json'
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    [IO.File]::Copy('C:\ProgramData\Windhawk\userprofile.json', $profileTmp)
    if (-not (Test-Json -Json ([IO.File]::ReadAllText($profileTmp)))) {
        throw '[windhawk-backup] Invalid userprofile.json.'
    }

    reg export 'HKLM\SOFTWARE\Windhawk\Engine\Mods' $regTmp | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "[windhawk-backup] Registry export failed (exit $LASTEXITCODE)."
    }
    $registry = [IO.File]::ReadAllText($regTmp, [Text.Encoding]::Unicode)
    [IO.File]::WriteAllText($regTmp, $registry)

    $hadProfile = Test-Path -LiteralPath $profileDst
    if ($hadProfile) {
        [IO.File]::Replace($profileTmp, $profileDst, $previous)
    } else {
        [IO.File]::Move($profileTmp, $profileDst)
    }
    try {
        [IO.File]::Move($regTmp, $regDst, $true)
    } catch {
        if ($hadProfile) {
            [IO.File]::Move($previous, $profileDst, $true)
        } else {
            [IO.File]::Delete($profileDst)
        }
        throw
    }
    [IO.File]::Delete($previous)
} finally {
    [IO.File]::Delete($profileTmp)
    [IO.File]::Delete($regTmp)
    if (Test-Path -LiteralPath $previous) {
        Write-Warning "Previous profile retained at '$previous'."
    } else {
        [IO.Directory]::Delete($stage)
    }
}

if (-not $Quiet) {
    Write-Host '[windhawk-backup] Saved userprofile.json and mods-settings.reg.' -ForegroundColor Green
}
