$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$source = Resolve-Path "$HOME\Code\desktop-widgets\widgets\native"
$install = Join-Path $env:LOCALAPPDATA 'Programs\DesktopWidgets'
$app = Join-Path $install 'desktop-widgets.exe'
$startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'Desktop Widgets.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($startup)
if ((Test-Path $startup) -and $shortcut.TargetPath -ne $app) {
    throw "Another shortcut uses $startup"
}
if ((Get-Process desktop-widgets -ErrorAction Ignore).Path -contains $app) {
    throw 'Close Desktop Widgets before rebuilding.'
}
if ((Test-Path "$install.old") -or ((Test-Path $install) -and !(Test-Path $app))) {
    throw "Check $install and $install.old before replacing the installation."
}

$build = [IO.Directory]::CreateTempSubdirectory('desktop-widgets-')
$path = $env:PATH
try {
    $env:PATH = "C:\msys64\usr\bin;$path"
    $script = @'
set -euo pipefail
cd "$(cygpath -u "$1")"
mkdir cache sdk app
pacman -Sw --noconfirm --noprogressbar --cachedir "$PWD/cache" --logfile "$PWD/packages.log" \
    make patch mingw-w64-ucrt-x86_64-{pkgconf,glib2,cairo,pango,curl,libgit2,json-c,icu}
for file in cache/*.pkg.tar.zst; do
    bsdtar -xf "$file" -C sdk --exclude='.*'
done
export PATH="$PWD/sdk/ucrt64/bin:$PWD/sdk/usr/bin:/ucrt64/bin:$PATH"
source_dir=$(cygpath -u "$2")
make -B -C "$source_dir" CC=gcc
cp "$source_dir/desktop-widgets.exe" app/
bin=$(cygpath -u "$(pkg-config --variable=bindir glib-2.0)")
cp "$bin"/gspawn-win64-helper*.exe app/
ldd app/desktop-widgets.exe >dependencies
while read -r name arrow location; do
    [[ $arrow == '=>' ]] || continue
    if [[ $location == 'not found' ]]; then echo "Missing $name" >&2; exit 1; fi
    if [[ $location == */ucrt64/bin/* ]]; then cp "${location% (*}" app/; fi
done <dependencies
'@
    & 'C:\msys64\usr\bin\bash.exe' -c ($script.Replace("`r", '')) bash $build.FullName $source.Path
    $env:PATH = $path
    $archive = Join-Path $build.FullName 'Inter.zip'
    gh release download v4.1 --repo rsms/inter --pattern Inter-4.1.zip --output $archive
    if ((Get-FileHash $archive).Hash -ne '9883FDD4A49D4FB66BD8177BA6625EF9A64AA45899767DDE3D36AA425756B11E') {
        throw 'Inter archive checksum mismatch.'
    }
    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    try {
        [IO.Compression.ZipFileExtensions]::ExtractToFile(
            $zip.GetEntry('InterVariable.ttf'), (Join-Path $build.FullName 'app/InterVariable.ttf'))
        [IO.Compression.ZipFileExtensions]::ExtractToFile(
            $zip.GetEntry('LICENSE.txt'), (Join-Path $build.FullName 'app/Inter-LICENSE.txt'))
    } finally {
        $zip.Dispose()
    }
    $stagedApp = Join-Path $build.FullName 'app'
    $upgrading = Test-Path -LiteralPath $app -PathType Leaf
    [void][IO.Directory]::CreateDirectory((Split-Path $install))
    if ($upgrading) { [IO.Directory]::Move($install, "$install.old") }
    $deployed = $false
    try {
        [IO.Directory]::Move($stagedApp, $install)
        $deployed = $true
        if ($shortcut.TargetPath -ne $app -or $shortcut.WorkingDirectory -ne $install) {
            $shortcut.TargetPath = $app
            $shortcut.WorkingDirectory = $install
            $shortcut.Save()
        }
        if ($shell.CreateShortcut($startup).TargetPath -ne $app) { throw "Check $startup" }
    } catch {
        if ($deployed) { [IO.Directory]::Move($install, $stagedApp) }
        if ($upgrading) { [IO.Directory]::Move("$install.old", $install) }
        throw
    }
    Write-Host "Installed $app and $startup"
} finally {
    $env:PATH = $path
    Remove-Item -LiteralPath $build.FullName -Recurse -Force
}
