<#
.SYNOPSIS
    Isolated in-game load test for Red Sun Shining on Stalliongrad.

.DESCRIPTION
    Creates a temporary HOI4 user directory that enables Equestria at War and
    this submod (in that order), launches hoi4.exe in windowed mode, waits for
    the logs to confirm that EaW and the submod parsed our files, stops the game
    and prints the relevant log lines. The normal user directory and playset are
    never modified. The temporary directory is kept for inspection and printed
    as SMOKE_DIR=<path>.
#>
[CmdletBinding()]
param(
    [string]$GameRoot = 'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV',
    [string]$EawRoot = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\394360\1826643372',
    [string]$RepoRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$TempDirName = 'rss_hoi4_smoke',
    [int]$TimeoutSeconds = 300
)

$ErrorActionPreference = 'Stop'
$ModName = 'red_sun_shining_on_stalliongrad'
$ModTitle = 'Red Sun Shining on Stalliongrad'
$EawName = 'Equestria at War'

$exe = Join-Path $GameRoot 'hoi4.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw ('hoi4.exe not found: ' + $exe) }
if (-not (Test-Path -LiteralPath (Join-Path $EawRoot 'descriptor.mod'))) { throw ('Equestria at War not found: ' + $EawRoot) }

$temp = Join-Path $env:TEMP $TempDirName
$resolvedTemp = [System.IO.Path]::GetFullPath($temp)
$tempBase = [System.IO.Path]::GetFullPath($env:TEMP)
if (-not $resolvedTemp.StartsWith($tempBase, [System.StringComparison]::OrdinalIgnoreCase)) { throw ('Unsafe temp path: ' + $resolvedTemp) }
if ($resolvedTemp -eq $tempBase) { throw 'Refusing to use the temp root itself' }

if (Test-Path -LiteralPath $resolvedTemp) { Remove-Item -LiteralPath $resolvedTemp -Recurse -Force }
$tmpModDir = Join-Path $resolvedTemp ('mod\' + $ModName)
New-Item -ItemType Directory -Path $tmpModDir -Force | Out-Null
Copy-Item -Path (Join-Path $RepoRoot ($ModName + '\*')) -Destination $tmpModDir -Recurse -Force

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# Temporary descriptor for EaW: copy EaW's own descriptor (including all of its
# replace_path lines, which are essential for EaW to load and not crash), and
# point its path directly at the workshop copy.
$eawPath = ($EawRoot -replace '\\', '/')
$eawTemplate = [System.IO.File]::ReadAllText((Join-Path $EawRoot 'descriptor.mod'), [System.Text.Encoding]::UTF8)
$eawPathPattern = '(?m)^\s*path\s*=\s*"[^"]*"'
if ($eawTemplate -notmatch $eawPathPattern) { throw 'EaW descriptor.mod has no path field' }
$eawModDescriptor = [regex]::Replace($eawTemplate, $eawPathPattern, 'path="' + $eawPath + '"')
[System.IO.File]::WriteAllText((Join-Path $resolvedTemp 'mod\eaw_local.mod'), $eawModDescriptor, $utf8NoBom)

# Temporary descriptor for our submod (copy inside the temp userdir).
$tmpModPath = ($tmpModDir -replace '\\', '/')
$ourDescriptor = @(
    'version="0.1.0"'
    'tags={'
    "`t`"Alternative History`""
    "`t`"Gameplay`""
    "`t`"National Focuses`""
    '}'
    ('name="' + $ModTitle + '"')
    'supported_version="1.20.*"'
    ('path="' + $tmpModPath + '"')
    'dependencies={'
    "`t`"$EawName`""
    '}'
) -join "`n"
[System.IO.File]::WriteAllText((Join-Path $resolvedTemp ('mod\' + $ModName + '.mod')), $ourDescriptor + "`n", $utf8NoBom)

$dlcLoad = @(
    '{'
    '  "enabled_mods": ['
    '    "mod/eaw_local.mod",'
    ('    "mod/' + $ModName + '.mod"')
    '  ],'
    '  "disabled_dlcs": []'
    '}'
) -join "`n"
[System.IO.File]::WriteAllText((Join-Path $resolvedTemp 'dlc_load.json'), $dlcLoad + "`n", $utf8NoBom)

# Reuse the user's display/language settings without touching their user dir.
$settingsCandidates = @(
    (Join-Path $env:USERPROFILE 'OneDrive\Documents\Paradox Interactive\Hearts of Iron IV\settings.txt'),
    (Join-Path $env:USERPROFILE 'Documents\Paradox Interactive\Hearts of Iron IV\settings.txt')
)
$copiedSettings = $false
foreach ($candidate in $settingsCandidates) {
    if (Test-Path -LiteralPath $candidate) {
        Copy-Item -LiteralPath $candidate -Destination (Join-Path $resolvedTemp 'settings.txt') -Force
        $copiedSettings = $true
        break
    }
}
if (-not $copiedSettings) {
    [System.IO.File]::WriteAllText((Join-Path $resolvedTemp 'settings.txt'), "language=`"english`"`n", $utf8NoBom)
}

function Read-SharedText {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return '' }
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8)
        return $sr.ReadToEnd()
    }
    finally { $fs.Dispose() }
}

Write-Host ('Launching HOI4 with isolated userdir: ' + $resolvedTemp)
$p = Start-Process -FilePath $exe -ArgumentList @("-userdir=$resolvedTemp", '-windowed') -PassThru
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
$loaded = $false
$setupLog = Join-Path $resolvedTemp 'logs\setup.log'
$systemLog = Join-Path $resolvedTemp 'logs\system.log'
$errorLog = Join-Path $resolvedTemp 'logs\error.log'
try {
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 4
        $proc = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
        if ($null -eq $proc) { Write-Host 'Game process exited before log criteria were met.'; break }
        try {
            $setupText = Read-SharedText -Path $setupLog
            $systemText = Read-SharedText -Path $systemLog
            $eawActive = $systemText -match ('Active Mod: ' + [regex]::Escape($EawName))
            $ourActive = $systemText -match ('Active Mod: ' + [regex]::Escape($ModTitle))
            $filesParsed = ($setupText -match 'rss_events\.txt') -and ($setupText -match 'rss_decisions\.txt') -and ($setupText -match 'zzz_RSS_ideas\.txt')
            if ($eawActive -and $ourActive -and $filesParsed) {
                Start-Sleep -Seconds 6
                $loaded = $true
                break
            }
        }
        catch {
            # Logs are still being written; try again on the next poll.
            continue
        }
    }
    if ($loaded) { Write-Host 'Log criteria met: EaW and Red Sun Shining on Stalliongrad loaded and our files were parsed.' }
    else { Write-Host 'Timed out or exited before criteria were met.' }
}
finally {
    $proc = Get-Process -Id $p.Id -ErrorAction SilentlyContinue
    if ($null -ne $proc) {
        Stop-Process -Id $p.Id -Force
        Start-Sleep -Seconds 2
    }
}

Write-Host '--- setup.log selected ---'
$setupText = Read-SharedText -Path $setupLog
if ($setupText) {
    ($setupText -split "`r?`n") | Where-Object { $_ -match 'rss_|red_sun_shining|STG\.txt|STG_decisions|eaw_STG_on_actions' } | Select-Object -First 80 | ForEach-Object { $_ }
}
else { Write-Host '(no setup.log)' }
Write-Host '--- system.log selected ---'
$systemText = Read-SharedText -Path $systemLog
if ($systemText) {
    ($systemText -split "`r?`n") | Where-Object { $_ -match 'Active Mod|Red Sun Shining|Equestria at War' } | Select-Object -First 20 | ForEach-Object { $_ }
}
else { Write-Host '(no system.log)' }
Write-Host '--- error.log ---'
$errorText = Read-SharedText -Path $errorLog
if ($errorText) {
    $errLines = @($errorText -split "`r?`n")
    $ourErrLines = @($errLines | Where-Object { $_ -match 'rss_|red_sun_shining|STG\.txt|STG_decisions|STG_historical_strategy_plan|STG_alternate_strategy_plan' })
    Write-Host ('error.log lines: ' + $errLines.Count + ', lines mentioning our files: ' + $ourErrLines.Count)
    if ($ourErrLines.Count -gt 0) { $ourErrLines | Select-Object -First 60 | ForEach-Object { Write-Host $_ } }
    if ($errLines.Count -le 60) { $errLines | ForEach-Object { Write-Host $_ } }
    else {
        Write-Host '--- first 25 lines ---'
        $errLines | Select-Object -First 25 | ForEach-Object { Write-Host $_ }
        Write-Host '--- last 25 lines ---'
        $errLines | Select-Object -Last 25 | ForEach-Object { Write-Host $_ }
    }
}
else { Write-Host '(empty or missing)' }
Write-Host ('SMOKE_OK=' + $(if ($loaded) { 1 } else { 0 }))
Write-Host ('SMOKE_DIR=' + $resolvedTemp)
if (-not $loaded) { exit 1 }
exit 0
