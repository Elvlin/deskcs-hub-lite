param(
  [string]$ConfigPath = "$PSScriptRoot\bootstrap-config.json"
)

. "$PSScriptRoot\..\scripts\bootstrap-common.ps1"

$config = Get-BootstrapConfig -ConfigPath $ConfigPath
Assert-BootstrapRequirements -Config $config

$tempRoot = Join-Path $env:TEMP "deskcs-bootstrap-$($config.appVersion)-github"
$downloadDir = Join-Path $tempRoot "downloads"
$installDir = Join-Path ${env:ProgramFiles} $config.installDirName
$packageZip = Join-Path $downloadDir "deskcs-full-package.zip"

New-Item -ItemType Directory -Force -Path $downloadDir | Out-Null
New-Item -ItemType Directory -Force -Path $installDir | Out-Null

Write-Host "Downloading DeskCS package from GitHub Releases..."
Invoke-DownloadFile -Url $config.packageUrl -Destination $packageZip

if ($config.packageSha256 -and $config.packageSha256 -notmatch '^REPLACE_') {
  Assert-FileSha256 -Path $packageZip -ExpectedSha256 $config.packageSha256
}

Expand-Archive -Path $packageZip -DestinationPath $installDir -Force

Write-Host "DeskCS GitHub bootstrap install completed:"
Write-Host $installDir
