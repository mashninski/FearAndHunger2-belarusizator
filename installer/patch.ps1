<#
  Fear & Hunger 2: Termina — Belarusian translation installer (release).
  Беларускі пераклад Fear & Hunger 2: Termina — усталёўшчык.

  Usage / Выкарыстанне:
    powershell -NoProfile -ExecutionPolicy Bypass -File patch.ps1 -Action Install  [-GamePath "<game folder>"]
    powershell -NoProfile -ExecutionPolicy Bypass -File patch.ps1 -Action Remove   [-GamePath "<game folder>"]
    powershell -NoProfile -ExecutionPolicy Bypass -File patch.ps1 -Action Reapply  [-GamePath "<game folder>"]
    powershell -NoProfile -ExecutionPolicy Bypass -File patch.ps1 -Action Check    [-GamePath "<game folder>"]

  What it changes in the game folder / Што мяняецца ў папцы гульні:
    www/js/plugins/FH2_BelarusianDraft.js  (added / дадаецца)
    www/js/plugins.js                      (one line appended / дапісваецца адзін радок)
  No original game files are shipped: the patched plugins.js is generated from your own copy
  and verified against the expected SHA-256.
  A backup of plugins.js and a log are kept in -BackupRoot (default: %LOCALAPPDATA%\FH2-Belarusian).
#>
param(
    [ValidateSet('Check','Install','Remove','Reapply')][string]$Action = 'Check',
    [string]$GamePath = '',
    [string]$BackupRoot = ''
)
$ErrorActionPreference = 'Stop'
$packageRoot = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$manifest = Get-Content -LiteralPath (Join-Path $packageRoot 'release-manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$pluginRel = 'www/js/plugins/FH2_BelarusianDraft.js'
$pluginsRel = 'www/js/plugins.js'

function Say([string]$en, [string]$be) { Write-Output $en; Write-Output ('  ' + $be) }
function Sha([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return 'missing' }
    if ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Refuse linked file: $path" }
    return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}
function ShaText([string]$text) {
    $sha = [Security.Cryptography.SHA256]::Create()
    return (($sha.ComputeHash($utf8.GetBytes($text)) | ForEach-Object { $_.ToString('x2') }) -join '')
}
function IsGame([string]$p) { return $p -and (Test-Path -LiteralPath (Join-Path $p 'Game.exe')) -and (Test-Path -LiteralPath (Join-Path $p 'www\js\rpg_core.js')) }

# --- locate the game ---------------------------------------------------------
function FindGame {
    $name = 'Fear & Hunger 2 Termina'
    $dir = $packageRoot
    while ($dir) { if (IsGame $dir) { return $dir }; $parent = Split-Path -Parent $dir; if ($parent -eq $dir) { break }; $dir = $parent }
    $libs = @()
    foreach ($key in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam') {
        try { $v = Get-ItemProperty -Path $key -ErrorAction Stop; foreach ($n in 'SteamPath','InstallPath') { if ($v.$n) { $libs += ($v.$n -replace '/','\') } } } catch {}
    }
    foreach ($s in @($libs)) {
        $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) { $libs += ($m.Groups[1].Value -replace '\\\\','\') }
        }
    }
    foreach ($l in ($libs | Select-Object -Unique)) { $c = Join-Path $l "steamapps\common\$name"; if (IsGame $c) { return $c } }
    return $null
}
if (-not $GamePath) { $GamePath = FindGame }
if (-not $GamePath) {
    Say 'Game folder not found automatically.' 'Папка гульні не знойдзена аўтаматычна.'
    $GamePath = Read-Host 'Game folder / Папка гульні (where Game.exe is / дзе ляжыць Game.exe)'
}
$GamePath = $GamePath.Trim('"')
if (-not (IsGame $GamePath)) { throw "Fear & Hunger 2: Termina not found in: $GamePath" }
$gameRoot = [IO.Path]::GetFullPath($GamePath).TrimEnd('\')
if (-not $BackupRoot) { $BackupRoot = Join-Path $env:LOCALAPPDATA 'FH2-Belarusian' }
$backupDir = [IO.Path]::GetFullPath($BackupRoot).TrimEnd('\')
if ($backupDir.StartsWith($gameRoot + '\', [StringComparison]::OrdinalIgnoreCase) -or $backupDir -eq $gameRoot) { throw 'Backup folder must be outside the game folder.' }
$logPath = Join-Path $backupDir 'patch-log.txt'
function Log([string]$msg) {
    New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
    Add-Content -LiteralPath $logPath -Encoding UTF8 -Value ("{0:yyyy-MM-dd HH:mm:ss}  {1}  v{2}  {3}  {4}" -f (Get-Date), $Action, $manifest.version, $gameRoot, $msg)
}
function GamePathOf([string]$rel) { return Join-Path $gameRoot ($rel -replace '/','\') }

# --- state ---------------------------------------------------------------------
$pluginPath = GamePathOf $pluginRel
$pluginsPath = GamePathOf $pluginsRel
$pluginsHash = Sha $pluginsPath
$pluginHash = Sha $pluginPath
$pluginsState = if ($pluginsHash -eq $manifest.plugins_js.original) { 'original' } elseif ($pluginsHash -eq $manifest.plugins_js.patched) { 'patched' } else { 'unknown' }
$pluginState = if ($pluginHash -eq 'missing') { 'missing' } elseif ($pluginHash -eq $manifest.plugin.sha256) { 'current' } else { 'other' }

function CheckBaseline {
    $hard = @(); $soft = @()
    foreach ($f in $manifest.baseline) {
        if ($f.file -eq $pluginsRel) { continue }
        if ((Sha (GamePathOf $f.file)) -ne $f.sha256) {
            # The plugin itself verifies code/asset hashes and falls back to English on any change,
            # so every baseline difference is a hard incompatibility (D-038).
            $hard += $f.file
        }
    }
    return @{ hard = $hard; soft = $soft }
}

if ($Action -ne 'Check') {
    $running = Get-Process -Name Game -ErrorAction SilentlyContinue | Where-Object { $_.Path -and ($_.Path -ieq (Join-Path $gameRoot 'Game.exe')) }
    if ($running) { throw 'Close the game first. / Спачатку закрыйце гульню.' }
}

# --- Check ---------------------------------------------------------------------
if ($Action -eq 'Check') {
    $b = CheckBaseline
    Write-Output ("Game folder: $gameRoot")
    Write-Output ("Translation package v$($manifest.version) for Steam build $($manifest.steam_build)")
    Write-Output ("plugins.js: $pluginsState;  translation plugin: $pluginState")
    if ($b.hard.Count -or $pluginsState -eq 'unknown') {
        Say 'INCOMPATIBLE: the game version differs from the one this translation was made for (or other mods are installed).' 'НЕСУМЯШЧАЛЬНА: версія гульні адрозніваецца (або ўсталяваныя іншыя моды).'
        $b.hard | Select-Object -First 10 | ForEach-Object { Write-Output "  changed: $_" }
        if ($pluginsState -eq 'unknown') { Write-Output "  changed: $pluginsRel" }
        exit 2
    }
    if ($b.soft.Count) { Say "Note: $($b.soft.Count) non-script files differ from the reference build (usually harmless)." "Заўвага: $($b.soft.Count) файлаў (не даныя і не скрыпты) адрозніваюцца (звычайна не шкодзіць)." }
    if ($pluginsState -eq 'patched' -and $pluginState -eq 'current') { Say 'Compatible. The translation is INSTALLED.' 'Сумяшчальна. Пераклад УСТАЛЯВАНЫ.' }
    elseif ($pluginsState -eq 'original') { Say 'Compatible. The translation is NOT installed (run Install or Reapply).' 'Сумяшчальна. Пераклад НЕ ўсталяваны (запусціце Install або Reapply).' }
    else { Say 'Compatible, but the installation is incomplete (run Reapply).' 'Сумяшчальна, але ўсталёўка няпоўная (запусціце Reapply).' }
    exit 0
}

# --- Remove --------------------------------------------------------------------
if ($Action -eq 'Remove') {
    if ($pluginsState -eq 'patched') {
        $backup = Join-Path $backupDir 'plugins.js.original'
        if ((Sha $backup) -eq $manifest.plugins_js.original) {
            Copy-Item -LiteralPath $backup -Destination $pluginsPath -Force
        } else {
            # Reconstruct the original exactly: drop the appended line, CRLF -> LF; verified by hash.
            $text = [IO.File]::ReadAllText($pluginsPath, $utf8)
            $suffix = "`r`n" + $manifest.plugins_js.line + "`r`n"
            if (-not $text.EndsWith($suffix)) { throw 'Cannot restore plugins.js (no backup). Use Steam "Verify integrity of game files".' }
            $orig = $text.Substring(0, $text.Length - $suffix.Length).Replace("`r`n", "`n")
            if ((ShaText $orig) -ne $manifest.plugins_js.original) { throw 'Cannot restore plugins.js (no backup). Use Steam "Verify integrity of game files".' }
            [IO.File]::WriteAllText($pluginsPath, $orig, $utf8)
        }
        if ((Sha $pluginsPath) -ne $manifest.plugins_js.original) { throw 'plugins.js restore verification failed.' }
    } elseif ($pluginsState -eq 'unknown') {
        throw 'plugins.js was changed by something else; refusing to touch it. Use Steam "Verify integrity of game files". / plugins.js зменены іншым модам; выкарыстайце праверку цэласнасці Steam.'
    }
    if ($pluginState -ne 'missing') { Remove-Item -LiteralPath $pluginPath -Force }
    Log 'removed'
    Say 'Translation removed. The game is back to the original English version.' 'Пераклад выдалены. Гульня вернута да арыгінальнай англійскай версіі.'
    exit 0
}

# --- Install / Reapply ---------------------------------------------------------
$b = CheckBaseline
if ($b.hard.Count) {
    Say 'This game version differs from the one the translation was made for; nothing was changed. Wait for an updated translation.' 'Версія гульні адрозніваецца ад той, пад якую зроблены пераклад; нічога не зменена. Чакайце абноўленага перакладу.'
    $b.hard | Select-Object -First 10 | ForEach-Object { Write-Output "  changed: $_" }
    Log ('refused: game version differs (' + ($b.hard -join ', ') + ')')
    exit 2
}
if ($pluginsState -eq 'unknown') {
    Say 'plugins.js was changed by another mod or by a game update; nothing was changed.' 'plugins.js зменены іншым модам ці абнаўленнем; нічога не зменена.'
    Log 'refused: plugins.js unknown'
    exit 2
}
if ($Action -eq 'Install' -and $pluginsState -eq 'patched' -and $pluginState -eq 'current') {
    Say 'Already installed.' 'Ужо ўсталявана.'; exit 0
}
$srcPlugin = Join-Path $packageRoot ($pluginRel -replace '/','\')
if ((Sha $srcPlugin) -ne $manifest.plugin.sha256) { throw 'Package damaged: translation plugin checksum mismatch. Re-download the archive.' }

New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
if ($pluginsState -eq 'original') {
    Copy-Item -LiteralPath $pluginsPath -Destination (Join-Path $backupDir 'plugins.js.original') -Force
    $text = [IO.File]::ReadAllText($pluginsPath, $utf8)
    $patched = ($text + "`n" + $manifest.plugins_js.line + "`n").Replace("`r`n", "`n").Replace("`n", "`r`n")
    if ((ShaText $patched) -ne $manifest.plugins_js.patched) { throw 'Generated plugins.js does not match the expected checksum; nothing was changed.' }
}
Copy-Item -LiteralPath $srcPlugin -Destination $pluginPath -Force
if ((Sha $pluginPath) -ne $manifest.plugin.sha256) { throw 'Write verification failed (plugin).' }
if ($pluginsState -eq 'original') {
    [IO.File]::WriteAllText($pluginsPath, $patched, $utf8)
    if ((Sha $pluginsPath) -ne $manifest.plugins_js.patched) {
        Copy-Item -LiteralPath (Join-Path $backupDir 'plugins.js.original') -Destination $pluginsPath -Force
        throw 'Write verification failed (plugins.js); original restored.'
    }
}
Log ("installed (plugins.js was $pluginsState, plugin was $pluginState)")
Say 'Translation installed. Start the game, choose "Language" on the title screen, then "Беларуская".' 'Пераклад усталяваны. Запусціце гульню, на тытульным экране выберыце «Language», потым «Беларуская».'
exit 0
