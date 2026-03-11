$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$desktopDist = Join-Path $root 'desktop\dist\win-unpacked'
$variantRoot = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $variantRoot 'out'
$version = ((Get-Content (Join-Path $root 'desktop\package.json') -Raw | ConvertFrom-Json).version)
$zipName = "deskcs-hub-lite-win32-x64-$version.zip"
$zipPath = Join-Path $outDir $zipName
$shaPath = "$zipPath.sha256"

if (!(Test-Path $desktopDist)) {
  throw "Missing packaged app directory: $desktopDist"
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

Compress-Archive -Path (Join-Path $desktopDist '*') -DestinationPath $zipPath -CompressionLevel Optimal -Force

$hash = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
Set-Content -Path $shaPath -Value $hash -NoNewline

Write-Host "Created:" $zipPath
Write-Host "SHA256:" $hash
