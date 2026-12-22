$ErrorActionPreference = 'Stop'
$failed = $false
foreach ($path in $args) {
    $source = Get-Content -LiteralPath $path -Raw
    if ($path -match '(\.tmpl|_ps1)$') {
        $source = $source -replace '(?m)^[ \t]*\{\{.*\}\}[ \t]*$', ''
        $source = $source -replace '\{\{[^\r\n}]*\}\}', 'template'
    }
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseInput($source, $path, [ref]$null, [ref]$errors)
    foreach ($errorRecord in $errors) {
        [Console]::Error.WriteLine("${path}:$($errorRecord.Extent.StartLineNumber): $($errorRecord.Message)")
        $failed = $true
    }
}
if ($failed) { exit 1 }
