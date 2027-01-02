# Builds dist\PhoneClipboardIsland and a ZIP for Releases. Needs nothing but Windows itself
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $root 'src'
$dist = Join-Path $root 'dist'
$app = Join-Path $dist 'PhoneClipboardIsland'
$zip = Join-Path $dist 'PhoneClipboardIsland.zip'

if (Test-Path $app) { Remove-Item $app -Recurse -Force }
if (Test-Path $zip) { Remove-Item $zip -Force }
New-Item -ItemType Directory -Force $app | Out-Null

# Only known files, so that personal data can never slip into the archive
foreach ($file in 'server.ps1', 'island.ps1', 'faces.ps1', 'window.ps1', 'strings.ps1', 'allow.ps1', 'files.ps1', 'transfer.ps1', 'hello.ps1', 'files.html', 'languages.txt', 'colors.txt', 'icon.ico') {
    Copy-Item (Join-Path $src $file) $app
}
foreach ($file in 'README.md', 'README.uk.md', 'LICENSE') { Copy-Item (Join-Path $root $file) $app }
Copy-Item (Join-Path $root 'docs') $app -Recurse

$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /codepage:65001 "/win32icon:$src\icon.ico" /r:System.Windows.Forms.dll "/out:$app\PhoneClipboardIsland.exe" "$src\launcher.cs"
if ($LASTEXITCODE -ne 0) { throw 'The launcher did not compile' }

Compress-Archive -Path $app -DestinationPath $zip
Write-Output "Ready: $zip"
