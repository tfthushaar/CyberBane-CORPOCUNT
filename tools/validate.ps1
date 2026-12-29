<#
.SYNOPSIS
  Compile-validates CyberBane - Corpo Expansion with Cyberbane (and MADMAX) against an installed Cyberpunk 2077.

.DESCRIPTION
  Builds an isolated sandbox of Codeware's scripts, Mod Settings, Cyberbane, MADMAX and Corpo, as the configuration
  asks, and compiles it with the game's scc against a private copy of the game's script cache. Nothing in the game
  folder is touched. scc can linger after a compile error instead of exiting, so it is polled and stopped rather than
  waited on. Runs the rules, localization and settings checks first.

  -Matrix compiles every configuration of the family's compile matrix (CyberBane/expansions.md 11.1) that involves
  Corpo, plus one without Mod Settings:
    Corpo full            Cyberbane + Corpo
    Both                  Cyberbane + MADMAX + Corpo
    No Cyberbane          MADMAX + Corpo, both must compile to nothing
    Older API             Cyberbane without its level 2 marker + Corpo, Corpo must compile to nothing
    No Mod Settings       Cyberbane + Corpo, without Mod Settings
    Level 5 (2.8.3)       Cyberbane without its level 6 marker + Corpo
    Level 3 (2.8.1)       Cyberbane without its level 4 to 6 markers + Corpo
  and, when the Browser Extension Framework's scripts are found (-BrowserDir; by default the game's own
  r6\scripts\BrowserExtension, and with them NCSE's from -NcseDir or r6\scripts\NCSE), the configurations the Partner Net site and the stock read
  depend on:
    Browser               Cyberbane + Corpo + the browser framework
    Browser, no Cyberbane The browser framework + Corpo: the site compiles and serves nothing
    Everything            Cyberbane + MADMAX + Corpo + the browser framework (+ NCSE when found)
  and, with -OfficeJobDir (Arasaka Office Job's r6\scripts folder) and the browser framework it needs:
    Arasaka Office Job    Cyberbane + MADMAX + Corpo + the browser framework (+ NCSE when found) + Arasaka Office Job
  -Part and -Parts share the matrix out between runs side by side: -Part 2 -Parts 4 compiles every fourth
  configuration, from the second.
  -WithBrowser and -WithNcse add them to a single compile.
  -WithInstalled adds every other script mod installed in the game's r6\scripts to each configuration.

  Run it on every game patch Corpo claims: -Toolchain points scc, the script cache, Codeware and Mod Settings at another
  patch's copies, laid out as %LOCALAPPDATA%\HotswapPatch231 is (redscript-*\engine\tools\scc.exe, final-*.redscripts,
  codeware-*\red4ext\plugins\Codeware\Scripts, mod_settings-*\red4ext\plugins\mod_settings).

.EXAMPLE
  ./tools/validate.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Cyberpunk 2077" -Matrix
  ./tools/validate.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Cyberpunk 2077" -Matrix -Toolchain "$env:LOCALAPPDATA\HotswapPatch231"
#>
param(
  [Parameter(Mandatory = $true)] [string]$GameDir,
  [string]$Toolchain = '',
  # Beside this repo when not given. Set below: Windows PowerShell has no $PSScriptRoot yet here under -File.
  [string]$CyberbaneDir = '',
  [string]$MadmaxDir = '',
  # The folders holding the Browser Extension Framework's and NCSE's scripts (their r6\scripts\<name> folders).
  [string]$BrowserDir = (Join-Path $GameDir 'r6/scripts/BrowserExtension'),
  [string]$NcseDir = (Join-Path $GameDir 'r6/scripts/NCSE'),
  # Arasaka Office Job's r6\scripts folder (ArasakaOfficeJob, AOJAVTransit), for its configuration; none by default.
  [string]$OfficeJobDir = '',
  [switch]$WithBrowser,
  [switch]$WithNcse,
  [switch]$NoCyberbane,
  [switch]$NoModSettings,
  [switch]$WithMadmax,
  [switch]$OlderApi,
  [switch]$WithInstalled,
  [switch]$Matrix,
  [int]$Part = 1,
  [int]$Parts = 1,
  [int]$TimeoutSeconds = 300
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $CyberbaneDir) { $CyberbaneDir = Join-Path (Split-Path -Parent $root) 'CyberBane' }
if (-not $MadmaxDir) { $MadmaxDir = Join-Path (Split-Path -Parent $root) 'CyberBane - Nomad Expansion' }
$corpo = Join-Path $root 'src/r6/scripts/CyberbaneCorpo'
$cb = Join-Path $CyberbaneDir 'src/r6/scripts/Cyberbane'
$mm = Join-Path $MadmaxDir 'src/r6/scripts/CyberbaneMadmax'
$scc = Join-Path $GameDir 'engine/tools/scc.exe'
$cache = Join-Path $GameDir 'r6/cache/final.redscripts'
$codeware = Join-Path $GameDir 'red4ext/plugins/Codeware/Scripts'
$modSettings = Join-Path $GameDir 'red4ext/plugins/mod_settings'
$installed = Join-Path $GameDir 'r6/scripts'
if ($Toolchain) {
  $pick = { param($pattern) Get-ChildItem -Path $Toolchain -Filter $pattern | Sort-Object Name -Descending | Select-Object -First 1 }
  $scc = Join-Path (& $pick 'redscript-*').FullName 'engine/tools/scc.exe'
  $cache = (& $pick 'final-*.redscripts').FullName
  $codeware = Join-Path (& $pick 'codeware-*').FullName 'red4ext/plugins/Codeware/Scripts'
  $modSettings = Join-Path (& $pick 'mod_settings-*').FullName 'red4ext/plugins/mod_settings'
  Write-Host "Toolchain: $scc, $cache, $codeware, $modSettings"
}

foreach ($p in @($scc, $cache, $codeware, $corpo)) {
  if (-not (Test-Path $p)) { throw "Required path not found: $p" }
}

& (Join-Path $PSScriptRoot 'check_removed.ps1')
foreach ($check in @('check_rules.py', 'check_loc.py', 'audit_settings.py')) {
  & python -I (Join-Path $PSScriptRoot $check) | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "$check failed." }
}
# No Codeware reflection value is asked a question every object can answer (CyberBane's tools/check_reflection.py).
$reflection = Join-Path $CyberbaneDir 'tools/check_reflection.py'
if (Test-Path $reflection) {
  & python -I $reflection $corpo | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "check_reflection.py failed." }
}

# One compile. Returns $true when scc wrote a cache and reported no error.
function Invoke-Compile([string]$Name, [bool]$Cyberbane, [bool]$Madmax, [bool]$ModSettingsOn, [bool]$Older,
                        [bool]$Browser = $false, [bool]$Ncse = $false, [int]$Top = 0, [int]$Retries = 0,
                        [string]$CbSource = '', [bool]$OfficeJob = $false) {
  if ($Older) { $Top = 1 }
  # A released Cyberbane's scripts (Invoke-Release) in place of the working tree's.
  $cbFrom = if ($CbSource) { $CbSource } else { $cb }
  if ($Cyberbane -and -not (Test-Path $cbFrom)) { throw "Cyberbane not found at $cbFrom" }
  if ($Browser -and -not (Test-Path $BrowserDir)) { throw "The browser framework's scripts not found at $BrowserDir" }
  if ($Ncse -and -not (Test-Path $NcseDir)) { throw "NCSE's scripts not found at $NcseDir" }
  if ($OfficeJob -and -not (Test-Path $OfficeJobDir)) { throw "Arasaka Office Job's scripts not found at $OfficeJobDir" }
  if ($Madmax -and -not (Test-Path $mm)) { throw "MADMAX not found at $mm" }
  if ($ModSettingsOn -and -not (Test-Path $modSettings)) { throw "Mod Settings not found at $modSettings" }
  $sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ("corpo-validate-" + [Guid]::NewGuid().ToString('N'))
  $scripts = Join-Path $sandbox 'scripts'
  try {
    New-Item -ItemType Directory -Path $scripts -Force | Out-Null
    Copy-Item $codeware (Join-Path $scripts 'Codeware') -Recurse
    if ($ModSettingsOn) {
      New-Item -ItemType Directory -Path (Join-Path $scripts 'mod_settings') -Force | Out-Null
      Copy-Item (Join-Path $modSettings '*.reds') (Join-Path $scripts 'mod_settings')
    }
    if ($Cyberbane) {
      Copy-Item $cbFrom (Join-Path $scripts 'Cyberbane') -Recurse
      if ($Top -gt 0) {
        # Cyberbane as it was at an older API level: no marker module above it (level 1: Corpo must switch itself off;
        # level 3 or 5: Corpo must compile without what the levels above it add).
        # Every marker there is, by its own number: a fixed last level left the next one's marker in.
        Get-ChildItem -Path (Join-Path $scripts 'Cyberbane/API') -Filter 'Api*Module.reds' | Where-Object {
          $_.Name -match '^Api(\d+)Module\.reds$' -and [int]$Matches[1] -gt $Top
        } | Remove-Item -Force
      }
    }
    if ($Madmax) { Copy-Item $mm (Join-Path $scripts 'CyberbaneMadmax') -Recurse }
    if ($Browser) { Copy-Item $BrowserDir (Join-Path $scripts 'BrowserExtension') -Recurse }
    if ($Ncse) { Copy-Item $NcseDir (Join-Path $scripts 'NCSE') -Recurse }
    if ($OfficeJob) {
      Get-ChildItem -Path $OfficeJobDir -Directory | ForEach-Object { Copy-Item $_.FullName (Join-Path $scripts $_.Name) -Recurse }
    }
    if ($WithInstalled) {
      Get-ChildItem -Path $installed -Directory | Where-Object {
        $_.Name -notin @('Cyberbane', 'CyberbaneMadmax', 'CyberbaneCorpo', 'BrowserExtension', 'NCSE', '__folder_managed_by_vortex')
      } | ForEach-Object { Copy-Item $_.FullName (Join-Path $scripts $_.Name) -Recurse }
      Get-ChildItem -Path $installed -File -Filter *.reds | ForEach-Object { Copy-Item $_.FullName $scripts }
      # The scripts RED4ext plugins carry (ArchiveXL, TweakXL and the like), which installed mods call into.
      Get-ChildItem -Path (Join-Path $GameDir 'red4ext/plugins') -Directory | Where-Object {
        $_.Name -notin @('Codeware', 'mod_settings')
      } | ForEach-Object {
        $plugin = $_
        Get-ChildItem -Path $plugin.FullName -Directory | Where-Object { $_.Name -in @('Scripts', 'scripts', 'redscript') } |
          ForEach-Object { Copy-Item $_.FullName (Join-Path $scripts ('plugin_' + $plugin.Name)) -Recurse }
      }
    }
    Copy-Item $corpo (Join-Path $scripts 'CyberbaneCorpo') -Recurse
    $base = Join-Path $sandbox 'base.redscripts'
    Copy-Item $cache $base
    $out = Join-Path $sandbox 'out.redscripts'
    $log = Join-Path $sandbox 'scc.out'

    Write-Host "`n== $Name (Cyberbane: $Cyberbane$(if ($Top -gt 0) { ", level $Top only" }), MADMAX: $Madmax, Mod Settings: $ModSettingsOn, browser framework: $Browser, NCSE: $Ncse, installed mods: $([bool]$WithInstalled))"
    $proc = Start-Process -FilePath $scc -ArgumentList @('-compile', "`"$scripts`"", '-outputCacheFile', "`"$out`"", "`"$base`"") `
      -WorkingDirectory $sandbox -RedirectStandardOutput $log -RedirectStandardError (Join-Path $sandbox 'scc.err') `
      -PassThru -NoNewWindow
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
      Start-Sleep -Milliseconds 500
      if ($proc.HasExited) { break }
      if ((Test-Path $out) -and ((Get-Item $out).Length -gt 0)) { Start-Sleep -Seconds 2; break }
      if ((Test-Path $log) -and (Select-String -Path $log -Pattern '\[ERROR' -Quiet)) {
        $before = (Get-Item $log).Length; Start-Sleep -Seconds 8
        if ((Get-Item $log).Length -eq $before) { break }
      }
    }
    if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }

    # Every error and warning scc gave, each with the lines that say what and where, unfiltered.
    $said = @()
    if (Test-Path $log) { $said = @(Get-Content $log) }
    $errors = @($said | Where-Object { $_ -match '^\[ERROR' })
    $i = 0
    while ($i -lt $said.Count) {
      if ($said[$i] -match '^\[(ERROR|WARN)') {
        Write-Host $said[$i]
        $j = $i + 1
        while ($j -lt $said.Count -and $j -le $i + 4 -and $said[$j] -notmatch '^\[') { Write-Host "  $($said[$j])"; $j++ }
      }
      $i++
    }
    $ok = (Test-Path $out) -and ((Get-Item $out).Length -gt 0) -and ($errors.Count -eq 0)
    if ($ok) {
      Write-Host "OK: $Name compiles cleanly." -ForegroundColor Green
    } elseif ($errors.Count -eq 0 -and $Retries -lt 2) {
      # scc now and then stops without writing a cache or a word of why, sometimes twice in a row; that says nothing
      # about the scripts, so the same compile runs again, up to twice, before it counts.
      Write-Host "scc stopped without a cache or an error for $Name; compiling it once more." -ForegroundColor Yellow
      return Invoke-Compile $Name $Cyberbane $Madmax $ModSettingsOn $Older $Browser $Ncse $Top ($Retries + 1) $CbSource $OfficeJob
    } else {
      Write-Host "FAILED: $Name (see scc's output above)." -ForegroundColor Red
    }
    return $ok
  }
  finally {
    if (Test-Path $sandbox) { Remove-Item $sandbox -Recurse -Force -ErrorAction SilentlyContinue }
  }
}

$results = @()
# Corpo against a released Cyberbane, its scripts taken from the Cyberbane repo at that release's commit. The level
# configurations below only drop the newer marker modules from today's Cyberbane, which still carries every newer
# CyberbaneAPI call: Corpo 1.0.0 and 1.0.1 called TurfHolder (new in 2.9.0) from code every level runs, compiled in all of
# them, and stopped every script mod for a player on Cyberbane 2.7.5 to 2.8.9.
function Invoke-Release([string]$Version, [string]$Commit) {
  $snap = Join-Path ([System.IO.Path]::GetTempPath()) ("corpo-cb-" + $Version + "-" + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $snap -Force | Out-Null
  try {
    $zip = Join-Path $snap 'cb.zip'
    & git -C $CyberbaneDir archive --format=zip -o $zip $Commit src/r6/scripts/Cyberbane
    if ($LASTEXITCODE -ne 0) { throw "git archive of Cyberbane $Version ($Commit) failed." }
    Expand-Archive -Path $zip -DestinationPath $snap -Force
    return Invoke-Compile "Cyberbane $Version as released" $true $false $true $false $false $false 0 0 (Join-Path $snap 'src/r6/scripts/Cyberbane')
  } finally {
    Remove-Item $snap -Recurse -Force -ErrorAction SilentlyContinue
  }
}

# Every Cyberbane release Corpo says it runs on (README: "from 2.7.5"), oldest first.
$releases = @('2.7.5:48acbcc', '2.8.1:1d54cb4', '2.8.5:5b59b77', '2.8.9:bceb8f4', '2.9.0:b7a4989', '2.9.1:21b337d', '2.9.2:b001811', '2.9.3:e854a63', '2.9.4:5113944', '2.9.5:4fcd169', '2.9.6:fd25ee7', '2.9.7:a51985e', '2.9.8:03edd0b', '2.9.9:eddef4e',
             '3.0.0:63676ce', '3.0.1:97d99b2', '3.0.2:70b89d1', '3.0.3:1aa87bb', '3.0.4:956af42', '3.0.5:b263b73', '3.0.6:ea2d3fe', '3.0.7:8d09442', '3.0.8:dea2253', '3.0.9:723a23a', '3.10.0:4ac0364', '3.1.0:da4e2e6', '3.1.1:aaf2fd2', '3.2.0:004b22a')

$script:turn = 0
function Test-Turn {
  $script:turn++
  return ($Parts -le 1) -or ((($script:turn - 1) % $Parts) -eq ($Part - 1))
}

if ($Matrix) {
  foreach ($release in $releases) {
    $version, $commit = $release.Split(':')
    if (Test-Turn) { $results += Invoke-Release $version $commit }
  }
  if (Test-Turn) { $results += Invoke-Compile 'Corpo full' $true $false $true $false }
  if (Test-Turn) { $results += Invoke-Compile 'Both' $true $true $true $false }
  if (Test-Turn) { $results += Invoke-Compile 'No Cyberbane' $false $true $true $false }
  if (Test-Turn) { $results += Invoke-Compile 'Older API' $true $false $true $true }
  if (Test-Turn) { $results += Invoke-Compile 'No Mod Settings' $true $false $false $false }
  if (Test-Turn) { $results += Invoke-Compile 'Level 5 (2.8.3)' $true $false $true $false $false $false 5 }
  if (Test-Turn) { $results += Invoke-Compile 'Level 3 (2.8.1)' $true $false $true $false $false $false 3 }
  if (Test-Path $BrowserDir) {
    if (Test-Turn) { $results += Invoke-Compile 'Browser' $true $false $true $false $true $false }
    if (Test-Turn) { $results += Invoke-Compile 'Browser, no Cyberbane' $false $false $true $false $true $false }
    if (Test-Turn) { $results += Invoke-Compile 'Everything' $true $true $true $false $true (Test-Path $NcseDir) }
  } else {
    Write-Host "`nSKIPPED the browser configurations: no scripts at $BrowserDir." -ForegroundColor Yellow
  }
  if ($OfficeJobDir -and (Test-Path $BrowserDir)) {
    if (Test-Turn) { $results += Invoke-Compile 'Arasaka Office Job' $true $true $true $false $true (Test-Path $NcseDir) 0 0 '' $true }
  } elseif ($OfficeJobDir) {
    Write-Host "`nSKIPPED Arasaka Office Job: it needs the browser framework, and there are no scripts at $BrowserDir." -ForegroundColor Yellow
  }
} else {
  $results += Invoke-Compile 'Requested' (-not $NoCyberbane) ([bool]$WithMadmax) (-not $NoModSettings) ([bool]$OlderApi) ([bool]$WithBrowser) ([bool]$WithNcse)
}
$failed = @($results | Where-Object { -not $_ }).Count
if ($failed -gt 0) { throw "$failed configuration(s) failed to compile." }
Write-Host "`nAll $($results.Count) configuration(s) compile cleanly." -ForegroundColor Green
