$ErrorActionPreference = 'Stop'

$toolsPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsPath\helpers.ps1"
Write-Host "Importing necessary certificate..."
Import-Certificate -FilePath "$toolsPath\io-ninja.cer" -CertStoreLocation "Cert:\LocalMachine\TrustedPublisher"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'msi'
  url            = 'https://ioninja.com/downloads/archive/ioninja/ioninja-6.0.0/ioninja-6.0.0-windows-x86.msi'
  url64bit       = 'https://ioninja.com/downloads/archive/ioninja/ioninja-6.0.0/ioninja-6.0.0-windows-amd64.msi'
  softwareName   = 'IO Ninja*'
  checksum       = '1a4001312d2aeff94368419acea7ea75521781c034673003784e62623dc515a360daaf28ec013cc3d722b8fb1c50f9d0bba261b83fbed27a43f640ace7318ffc'
  checksumType   = 'sha512'
  checksum64     = '33b250361a3337b6ad30bbe0d482a69c289c026586107e75dc2dddddf7768e36fc61324310d84e7b6aca6ddee82c9d767b57b8915603a2c9c844f3c37e257799'
  checksumType64 = 'sha512'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
