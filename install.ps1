# Install (or update) Keydeck Desktop on Windows from the latest GitHub release,
# with Start menu and desktop shortcuts.
# Nothing needs administrator rights; run it again to update.
param([switch]$Uninstall)
$ErrorActionPreference = 'Stop'

$repo = 'bramble-apps/bramble-office'
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Keydeck'
$menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Keydeck'
$desk = [Environment]::GetFolderPath('Desktop')
$app = @{ Name = 'Keydeck'; Exe = 'keydeck.exe' }

if ($Uninstall) {
    Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $desk "$($app.Name).lnk")
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $menu, $dest
    Write-Host 'Keydeck removed (your documents are untouched).'
    return
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("keydeck-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
    Write-Host 'Downloading Keydeck for Windows...'
    $zip = Join-Path $tmp 'keydeck.zip'
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest "https://github.com/$repo/releases/latest/download/Keydeck-windows-x86_64.zip" -OutFile $zip -UseBasicParsing
    Expand-Archive $zip -DestinationPath $tmp -Force
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    Move-Item (Join-Path $tmp 'keydeck') $dest
    Get-ChildItem $dest -Recurse | Unblock-File

    New-Item -ItemType Directory -Force $menu | Out-Null
    $shell = New-Object -ComObject WScript.Shell
    $exe = Join-Path $dest $app.Exe
    if (Test-Path $exe) {
        foreach ($dir in @($menu, $desk)) {
            $lnk = $shell.CreateShortcut((Join-Path $dir "$($app.Name).lnk"))
            $lnk.TargetPath = $exe
            $lnk.WorkingDirectory = $dest
            $lnk.IconLocation = "$exe,0"
            $lnk.Save()
        }
        Write-Host "  installed $($app.Name)"
    }
    Write-Host ''
    Write-Host 'Keydeck is installed in the Start menu and on the desktop.'
} finally {
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $tmp
}
