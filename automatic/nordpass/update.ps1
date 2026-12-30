Import-Module Chocolatey-AU
Import-Module "$env:ChocolateyInstall/helpers/chocolateyInstaller.psm1"
Import-Module "$PSScriptRoot/../../scripts/au_extensions.psm1"

# The download page is behind a browser check, but the download url never changes
$url64 = 'https://downloads.npass.app/windows/NordPassSetup.exe'
$softwareName = 'NordPass*'
$dest = "$env:TEMP\NordPassSetup.exe"

function global:au_SearchReplace {
  @{
    ".\tools\chocolateyBeforeModify.ps1" = @{
      "(?i)^([$]serviceName\s*=\s*)'.*'" = "`${1}'$softwareName'"
    }
    ".\tools\chocolateyInstall.ps1"      = @{
      "(?i)^(\s*softwareName\s*=\s*)'.*'"   = "`${1}'$softwareName'"
      "(?i)^(\s*url64Bit\s*=\s*)'.*'"       = "`${1}'$($Latest.URL64)'"
      "(?i)^(\s*checksum64\s*=\s*)'.*'"     = "`${1}'$($Latest.Checksum64)'"
      "(?i)^(\s*checksumType64\s*=\s*)'.*'" = "`${1}'$($Latest.ChecksumType64)'"
    }
    ".\tools\chocolateyUninstall.ps1"    = @{
      "(?i)^(\s*softwareName\s*=\s*)'.*'" = "`${1}'$softwareName'"
    }
  }
}

function global:au_AfterUpdate {
  Update-Changelog -useIssueTitle
  Remove-Item -Force $dest
}

function GetResultInformation([string]$url64) {
  Get-WebFile $url64 $dest | Out-Null
  $version = Get-Item $dest | % { $_.VersionInfo.ProductVersion.Trim() }
  if ($version -match "(\d+\.){3}0$") {
    $version = $version -replace "\.0$", ""
  }

  $alg = 'sha512'

  return @{
    URL64          = $url64
    Version        = $version
    RemoteVersion  = $version
    Checksum64     = Get-FileHash $dest -Algorithm $alg | % Hash
    ChecksumType64 = $alg
  }
}

function global:au_GetLatest {
  $result = Update-OnETagChanged -execUrl $url64 -OnETagChanged {
    GetResultInformation $url64
  } -OnUpdated { @{ URL64 = $url64 } }

  return $result
}

update -ChecksumFor none
