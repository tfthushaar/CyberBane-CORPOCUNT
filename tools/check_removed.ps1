<#
.SYNOPSIS
  Fails if any script Corpo has ever shipped is missing from src.

.DESCRIPTION
  Installing a new version over an old one does not remove files, so a deleted script stays on every install that
  updated by extracting the zip, and is still compiled. Once anything it calls is gone it fails to compile, and that
  stops every script mod the player has. So no .reds file is ever deleted: a file Corpo no longer needs becomes a stub
  at the same path.

  The list comes from the whole git history of every branch, renames counted as the old path going. Before the first
  commit there is nothing shipped to lose, and the check says so and passes.

  Run by tools/build.ps1 and tools/validate.ps1.
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$inRepo = $false
if (Get-Command git -ErrorAction SilentlyContinue) {
  # PowerShell 5.1 turns a native command's stderr into an error under Stop; only git's exit code is wanted here.
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $null = & git -C $root rev-parse --verify HEAD 2>&1
  $inRepo = ($LASTEXITCODE -eq 0)
  $ErrorActionPreference = $previous
}
if (-not $inRepo) {
  Write-Host "check_removed: no git history yet, so no shipped script can be missing." -ForegroundColor Yellow
  exit 0
}

$ever = & git -C $root log --all --no-renames --format= --name-only -- src
if ($LASTEXITCODE -ne 0) { throw "Could not read the git history, so removed scripts cannot be checked." }
$paths = @($ever | Where-Object { $_ -like '*.reds' } | Sort-Object -Unique)
$missing = @($paths | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) })
if ($missing.Count -gt 0) {
  Write-Host "Scripts that were shipped and are now missing (put a stub back at each path):" -ForegroundColor Red
  $missing | ForEach-Object { Write-Host "  $_" }
  throw "$($missing.Count) shipped script(s) missing."
}
Write-Host "check_removed: all $($paths.Count) scripts in the history are present."
