function Get-BootstrapConfig {
  param([string]$ConfigPath)
  if (!(Test-Path $ConfigPath)) {
    throw "Bootstrap config not found: $ConfigPath"
  }
  return Get-Content $ConfigPath -Raw | ConvertFrom-Json
}

function Assert-BootstrapRequirements {
  param($Config)
  if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    throw "This installer currently supports Windows x64 only."
  }
  if ([Environment]::OSVersion.Version.Build -lt [int]$Config.minWindowsBuild) {
    throw "This installer requires Windows build $($Config.minWindowsBuild) or newer."
  }
  try {
    $null = Invoke-WebRequest -Uri 'https://github.com' -Method Head -UseBasicParsing -TimeoutSec 10
  } catch {
    throw "Internet connection is required for bootstrap installation."
  }
  $targetDrive = [System.IO.Path]::GetPathRoot(${env:ProgramFiles})
  $drive = Get-PSDrive -Name $targetDrive.Substring(0,1)
  $freeMb = [math]::Round($drive.Free / 1MB, 0)
  if ($freeMb -lt [int]$Config.requiredFreeSpaceMb) {
    throw "Not enough free disk space. Required: $($Config.requiredFreeSpaceMb) MB, available: $freeMb MB."
  }
}

function Invoke-DownloadFile {
  param(
    [string]$Url,
    [string]$Destination
  )
  Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing
}

function Assert-FileSha256 {
  param(
    [string]$Path,
    [string]$ExpectedSha256
  )
  $actual = (Get-FileHash -Path $Path -Algorithm SHA256).Hash.ToLowerInvariant()
  $expected = $ExpectedSha256.ToLowerInvariant()
  if ($actual -ne $expected) {
    throw "SHA256 mismatch for $Path. Expected $expected, got $actual."
  }
}
