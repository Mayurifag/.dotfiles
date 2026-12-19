$ErrorActionPreference = 'Stop'

Write-Host '[chezmoi] running windows/60-mpv-config'

$mpvSource = Join-Path $env:USERPROFILE ".config\mpv"
$mpvTarget = Join-Path $env:APPDATA "mpv"

if (-not (Test-Path -LiteralPath $mpvSource -PathType Container)) {
    throw "[mpv] Missing $mpvSource. Apply the mpv config first."
}

$backup = $null
$item = Get-Item -LiteralPath $mpvTarget -Force -ErrorAction SilentlyContinue
if ($item) {
    if ($item.LinkType -in @('Junction', 'SymbolicLink') -and $item.Target -eq $mpvSource) {
        Write-Host "[mpv] Junction already correct: $mpvTarget -> $mpvSource" -ForegroundColor Green
        exit 0
    }
    $backup = "$mpvTarget.bak"
    if (Get-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue) {
        $backup += ".$([guid]::NewGuid())"
    }
    Write-Host "[mpv] Backing up existing $mpvTarget to $backup"
    Move-Item -LiteralPath $mpvTarget -Destination $backup
}

Write-Host "[mpv] Creating junction: $mpvTarget -> $mpvSource"
try {
    New-Item -ItemType Junction -Path $mpvTarget -Target $mpvSource | Out-Null
} catch {
    if ($backup -and -not (Get-Item -LiteralPath $mpvTarget -Force -ErrorAction SilentlyContinue)) {
        Move-Item -LiteralPath $backup -Destination $mpvTarget
    }
    throw
}
Write-Host "[mpv] Done. mpv will load config from chezmoi-managed dir." -ForegroundColor Green
