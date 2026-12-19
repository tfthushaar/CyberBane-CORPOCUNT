<#
.SYNOPSIS
  Packages CyberBane - Corpo Expansion as a zip for Vortex or a manual install.

.DESCRIPTION
  Stamps the version into Core/Version.reds, runs every check (removed scripts, the family's rules, the localization,
  the settings), and writes dist/CyberbaneCorpo-<version>.zip with r6/scripts/CyberbaneCorpo/** at its root. Entries are
  written with forward slashes through System.IO.Compression: PowerShell 5.1's Compress-Archive writes backslashes,
  which some extractors and Vortex flatten into one folder.

  The version moves only when the user names the next one.

.EXAMPLE
  ./tools/build.ps1 -Version 0.1.0
#>
param(
  [Parameter(Mandatory = $true)]
  [ValidatePattern('^\d+\.\d+\.\d+$')]
  [string]$Version
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'src'
$versionFile = Join-Path $src 'r6/scripts/CyberbaneCorpo/Core/Version.reds'

$text = Get-Content $versionFile -Raw
$text = [regex]::Replace($text, 'public func CCVersion\(\) -> String = "[^"]*"', "public func CCVersion() -> String = `"$Version`"")
[System.IO.File]::WriteAllText($versionFile, $text, (New-Object System.Text.UTF8Encoding($false)))

# The README's version badge follows it, so it never falls behind a release.
$readme = Join-Path $root 'README.md'
$readmeText = [System.IO.File]::ReadAllText($readme)
$readmeText = [regex]::Replace($readmeText, 'badge/version-\d+\.\d+\.\d+-', "badge/version-$Version-")
[System.IO.File]::WriteAllText($readme, $readmeText, (New-Object System.Text.UTF8Encoding($false)))

& (Join-Path $PSScriptRoot 'check_removed.ps1')
foreach ($check in @('check_rules.py', 'check_loc.py', 'audit_settings.py')) {
  & python -I (Join-Path $PSScriptRoot $check) | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "$check failed." }
}

$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$zip = Join-Path $dist "CyberbaneCorpo-$Version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
try {
  $count = 0
  Get-ChildItem -Path $src -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring($src.Length + 1).Replace('\', '/')
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $_.FullName, $relative) | Out-Null
    $count += 1
  }
} finally {
  $archive.Dispose()
}
Write-Host "Built $zip ($count files)." -ForegroundColor Green
