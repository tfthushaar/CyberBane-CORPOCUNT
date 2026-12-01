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
  and, when the Browser Extension Framework's and NCSE's scripts are found (-BrowserDir, -NcseDir; by default the game's
  own r6\scripts\BrowserExtension and r6\scripts\NCSE), the configurations the Partner Net site and the stock read
  depend on:
    Browser               Cyberbane + Corpo + the browser framework
    Browser, no Cyberbane The browser framework + Corpo: the site compiles and serves nothing
    Everything            Cyberbane + MADMAX + Corpo + the browser framework + NCSE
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
  [string]$CyberbaneDir = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'CyberBane'),
  [string]$MadmaxDir = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'CyberBane - Nomad Expansion'),
  # The folders holding the Browser Extension Framework's and NCSE's scripts (their r6\scripts\<name> folders).
  [string]$BrowserDir = (Join-Path $GameDir 'r6/scripts/BrowserExtension'),
  [string]$NcseDir = (Join-Path $GameDir 'r6/scripts/NCSE'),
  [switch]$WithBrowser,
  [switch]$WithNcse,
  [switch]$NoCyberbane,
  [switch]$NoModSettings,
  [switch]$WithMadmax,
  [switch]$OlderApi,
  [switch]$WithInstalled,
  [switch]$Matrix,
  [int]$TimeoutSeconds = 300
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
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

# One compile. Returns $true when scc wrote a cache and reported no error.
function Invoke-Compile([string]$Name, [bool]$Cyberbane, [bool]$Madmax, [bool]$ModSettingsOn, [bool]$Older,
                        [bool]$Browser = $false, [bool]$Ncse = $false, [int]$Top = 0, [bool]$Retried = $false) {
  if ($Older) { $Top = 1 }
  if ($Cyberbane -and -not (Test-Path $cb)) { throw "Cyberbane not found at $cb" }
  if ($Browser -and -not (Test-Path $BrowserDir)) { throw "The browser framework's scripts not found at $BrowserDir" }
  if ($Ncse -and -not (Test-Path $NcseDir)) { throw "NCSE's scripts not found at $NcseDir" }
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
      Copy-Item $cb (Join-Path $scripts 'Cyberbane') -Recurse
      if ($Top -gt 0) {
        # Cyberbane as it was at an older API level: no marker module above it (level 1: Corpo must switch itself off;
        # level 3 or 5: Corpo must compile without what the levels above it add).
        foreach ($level in ($Top + 1)..6) {
          $marker = Join-Path $scripts "Cyberbane/API/Api$($level)Module.reds"
          if (Test-Path $marker) { Remove-Item $marker -Force }
        }
      }
    }
    if ($Madmax) { Copy-Item $mm (Join-Path $scripts 'CyberbaneMadmax') -Recurse }
    if ($Browser) { Copy-Item $BrowserDir (Join-Path $scripts 'BrowserExtension') -Recurse }
    if ($Ncse) { Copy-Item $NcseDir (Join-Path $scripts 'NCSE') -Recurse }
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
    } elseif ($errors.Count -eq 0 -and -not $Retried) {
      # scc now and then stops without writing a cache or a word of why; that says nothing about the scripts, so the
      # same compile runs once more before it counts.
      Write-Host "scc stopped without a cache or an error for $Name; compiling it once more." -ForegroundColor Yellow
      return Invoke-Compile $Name $Cyberbane $Madmax $ModSettingsOn $Older $Browser $Ncse $Top $true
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
if ($Matrix) {
  $results += Invoke-Compile 'Corpo full' $true $false $true $false
  $results += Invoke-Compile 'Both' $true $true $true $false
  $results += Invoke-Compile 'No Cyberbane' $false $true $true $false
  $results += Invoke-Compile 'Older API' $true $false $true $true
  $results += Invoke-Compile 'No Mod Settings' $true $false $false $false
  $results += Invoke-Compile 'Level 5 (2.8.3)' $true $false $true $false $false $false 5
  $results += Invoke-Compile 'Level 3 (2.8.1)' $true $false $true $false $false $false 3
  if ((Test-Path $BrowserDir) -and (Test-Path $NcseDir)) {
    $results += Invoke-Compile 'Browser' $true $false $true $false $true $false
    $results += Invoke-Compile 'Browser, no Cyberbane' $false $false $true $false $true $false
    $results += Invoke-Compile 'Everything' $true $true $true $false $true $true
  } else {
    Write-Host "`nSKIPPED the browser and NCSE configurations: no scripts at $BrowserDir or $NcseDir." -ForegroundColor Yellow
  }
} else {
  $results += Invoke-Compile 'Requested' (-not $NoCyberbane) ([bool]$WithMadmax) (-not $NoModSettings) ([bool]$OlderApi) ([bool]$WithBrowser) ([bool]$WithNcse)
}
$failed = @($results | Where-Object { -not $_ }).Count
if ($failed -gt 0) { throw "$failed configuration(s) failed to compile." }
Write-Host "`nAll $($results.Count) configuration(s) compile cleanly." -ForegroundColor Green
