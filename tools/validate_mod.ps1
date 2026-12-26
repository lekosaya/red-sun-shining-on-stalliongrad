<#
.SYNOPSIS
    Static validator for Red Sun Shining on Stalliongrad.

.DESCRIPTION
    Checks the submod without launching the game:
      * required files, descriptor fields and the no-replace_path rule
      * brace balance and ASCII-only script files
      * localisation UTF-8 BOM, header and key syntax
      * focus tree IDs, coordinates, prerequisites, icons and localisation
      * event / idea / decision / scripted-effect cross references
      * idea pictures, decision icons, event pictures and sprite references
      * modifier names against the installed game's modifier documentation
      * AI strategy plans only reference focuses that exist in the new tree
    Exits with code 1 if any check fails.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$GameRoot = 'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV',
    [string]$EawRoot = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\394360\1826643372'
)

$ErrorActionPreference = 'Stop'

$ModName = 'red_sun_shining_on_stalliongrad'
$ModRoot = Join-Path $RepoRoot $ModName
$ModTitle = 'Red Sun Shining on Stalliongrad'

$script:Failures = New-Object System.Collections.Generic.List[string]
$script:Warnings = New-Object System.Collections.Generic.List[string]
$script:Passes = 0

function Check {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:Passes++; Write-Host ("[PASS] " + $Message) }
    else { Write-Host ("[FAIL] " + $Message); $script:Failures.Add($Message) }
}
function Warn {
    param([string]$Message)
    Write-Host ("[WARN] " + $Message)
    $script:Warnings.Add($Message)
}
function Read-Utf8Text {
    param([string]$Path)
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}
function Remove-ScriptComments {
    param([string]$Text)
    return [regex]::Replace($Text, '(?m)#.*$', '')
}
function Test-BraceBalance {
    param([string]$Text)
    $depth = 0
    foreach ($ch in $Text.ToCharArray()) {
        if ($ch -eq [char]'{') { $depth++ }
        elseif ($ch -eq [char]'}') {
            $depth--
            if ($depth -lt 0) { return $false }
        }
    }
    return ($depth -eq 0)
}
function Get-BraceBlock {
    param([string]$Text, [int]$OpenIndex)
    if ($OpenIndex -lt 0 -or $OpenIndex -ge $Text.Length) { return $null }
    if ($Text[$OpenIndex] -ne [char]'{') { return $null }
    $depth = 0
    for ($i = $OpenIndex; $i -lt $Text.Length; $i++) {
        $ch = $Text[$i]
        if ($ch -eq [char]'{') { $depth++ }
        elseif ($ch -eq [char]'}') {
            $depth--
            if ($depth -eq 0) { return $Text.Substring($OpenIndex, ($i - $OpenIndex + 1)) }
        }
    }
    return $null
}
function Get-BlockById {
    param([string]$Text, [string]$Id)
    $pattern = '(?m)(?<![A-Za-z0-9_])' + [regex]::Escape($Id) + '\s*=\s*\{'
    $m = [regex]::Match($Text, $pattern)
    if (-not $m.Success) { return $null }
    return Get-BraceBlock -Text $Text -OpenIndex ($m.Index + $m.Length - 1)
}
function Get-SpriteNamesFromTree {
    param([string]$Root, [hashtable]$Into)
    if (-not (Test-Path -LiteralPath $Root)) { return }
    $files = @(Get-ChildItem -LiteralPath $Root -Filter *.gfx -Recurse -File -ErrorAction SilentlyContinue)
    foreach ($f in $files) {
        $txt = ''
        try { $txt = Read-Utf8Text $f.FullName } catch { continue }
        $txt = Remove-ScriptComments $txt
        foreach ($m in [regex]::Matches($txt, 'name\s*=\s*"?(GFX_[A-Za-z0-9_]+)"?')) {
            $Into[$m.Groups[1].Value] = $true
        }
    }
}
function Get-LocKeys {
    param([string]$Path, [hashtable]$Into)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $start = 0
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $start = 3 }
    $text = [System.Text.Encoding]::UTF8.GetString($bytes, $start, ($bytes.Length - $start))
    foreach ($line in ($text -split "`r?`n")) {
        $m = [regex]::Match($line, '^\s+([A-Za-z0-9_.\-]+):\d*\s*"(.*)"\s*$')
        if ($m.Success) { $Into[$m.Groups[1].Value] = $m.Groups[2].Value }
    }
}

# ---------------------------------------------------------------------------
# 1. Files, descriptors and hygiene
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Files and hygiene =='

$requiredFiles = @(
    'descriptor.mod',
    'common\national_focus\STG.txt',
    'common\on_actions\eaw_STG_on_actions.txt',
    'common\on_actions\rss_on_actions.txt',
    'common\scripted_effects\rss_effects.txt',
    'common\scripted_localisation\rss_scripted_localisation.txt',
    'common\scripted_guis\rss_party_line_gui.txt',
    'interface\rss_party_line_gui.gui',
    'common\ideas\zzz_RSS_ideas.txt',
    'common\decisions\STG_decisions.txt',
    'common\decisions\rss_decisions.txt',
    'common\decisions\categories\rss_decision_categories.txt',
    'common\ai_strategy_plans\STG_historical_strategy_plan.txt',
    'common\ai_strategy_plans\STG_alternate_strategy_plan.txt',
    'events\rss_events.txt',
    'localisation\english\rss_l_english.yml',
    'localisation\replace\english\rss_overrides_l_english.yml'
)
foreach ($rel in $requiredFiles) {
    Check (Test-Path -LiteralPath (Join-Path $ModRoot $rel)) ("Required mod file exists: " + $rel)
}
$repoModFile = Join-Path $RepoRoot ($ModName + '.mod')
Check (Test-Path -LiteralPath $repoModFile) ("Root launcher descriptor exists: " + $ModName + '.mod')

$modFiles = @(Get-ChildItem -LiteralPath $ModRoot -Recurse -File)
$scriptFiles = @($modFiles | Where-Object { $_.Extension -in @('.txt', '.gfx', '.mod') })
if (Test-Path -LiteralPath $repoModFile) { $scriptFiles += @(Get-Item -LiteralPath $repoModFile) }
foreach ($file in $scriptFiles) {
    $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
    $hasHighByte = $false
    foreach ($b in $bytes) { if ($b -gt 127) { $hasHighByte = $true; break } }
    Check (-not $hasHighByte) ("Script file is ASCII: " + $file.Name)
}

$descriptorPath = Join-Path $ModRoot 'descriptor.mod'
if (Test-Path -LiteralPath $descriptorPath) {
    $dt = Read-Utf8Text $descriptorPath
    Check ($dt -match ('(?m)^\s*name\s*=\s*"' + [regex]::Escape($ModTitle) + '"')) 'descriptor.mod name is correct'
    Check ($dt -match '(?m)^\s*version\s*=\s*"\d+\.\d+\.\d+"') 'descriptor.mod has a semantic version'
    Check ($dt -match '(?m)^\s*supported_version\s*=\s*"1\.20\.\*"') 'descriptor.mod supported_version is 1.20.*'
    Check ($dt -match '(?m)^\s*dependencies\s*=\s*\{[^}]*"Equestria at War"') 'descriptor.mod depends on Equestria at War'
    Check ($dt -notmatch '(?m)^\s*replace_path\s*=') 'descriptor.mod does not use replace_path'
}
if (Test-Path -LiteralPath $repoModFile) {
    $ot = Read-Utf8Text $repoModFile
    Check ($ot -match ('(?m)^\s*name\s*=\s*"' + [regex]::Escape($ModTitle) + '"')) ($ModName + '.mod name is correct')
    Check ($ot -match '(?m)^\s*supported_version\s*=\s*"1\.20\.\*"') ($ModName + '.mod supported_version is 1.20.*')
    Check ($ot -match ('(?m)^\s*path\s*=\s*"mod/' + [regex]::Escape($ModName) + '"')) ($ModName + '.mod path points to mod/' + $ModName)
    Check ($ot -notmatch '(?m)^\s*replace_path\s*=') ($ModName + '.mod does not use replace_path')
}

# ---------------------------------------------------------------------------
# 2. Brace balance
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Brace balance =='
foreach ($file in $scriptFiles) {
    $text = Remove-ScriptComments (Read-Utf8Text $file.FullName)
    Check (Test-BraceBalance $text) ("Braces balanced: " + $file.Name)
}

# ---------------------------------------------------------------------------
# 3. Global reference data (EaW + vanilla sprites, ideas, localisation)
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Building reference indexes =='

$sprites = @{}
Get-SpriteNamesFromTree -Root (Join-Path $EawRoot 'interface') -Into $sprites
Get-SpriteNamesFromTree -Root (Join-Path $GameRoot 'interface') -Into $sprites
Get-SpriteNamesFromTree -Root (Join-Path $ModRoot 'interface') -Into $sprites
Write-Host ("Sprites indexed: " + $sprites.Count)

$eawLoc = @{}
Get-LocKeys -Path (Join-Path $EawRoot 'localisation\english\country_STG_l_english.yml') -Into $eawLoc
$ourLoc = @{}
Get-LocKeys -Path (Join-Path $ModRoot 'localisation\english\rss_l_english.yml') -Into $ourLoc
Get-LocKeys -Path (Join-Path $ModRoot 'localisation\replace\english\rss_overrides_l_english.yml') -Into $ourLoc
$allLoc = @{}
foreach ($k in $eawLoc.Keys) { $allLoc[$k] = $eawLoc[$k] }
foreach ($k in $ourLoc.Keys) { $allLoc[$k] = $ourLoc[$k] }
Write-Host ("Localisation keys indexed (STG EaW + ours): " + $allLoc.Count)

$eawIdeas = @{}
$ideaDir = Join-Path $EawRoot 'common\ideas'
if (Test-Path -LiteralPath $ideaDir) {
    foreach ($f in @(Get-ChildItem -LiteralPath $ideaDir -Filter *.txt -File)) {
        $txt = Remove-ScriptComments (Read-Utf8Text $f.FullName)
        foreach ($m in [regex]::Matches($txt, '(?m)^\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{')) {
            $n = $m.Groups[1].Value
            if ($n -notin @('allowed','available','modifier','removal_cost','picture','research_bonus','cancel','allowed_civil_war','equipment_bonus','rule','ai_will_do','enable','targeted_modifier','on_remove','research_bonus','country','ideas','targeted_modifier')) {
                $eawIdeas[$n] = $true
            }
        }
    }
}

# ---------------------------------------------------------------------------
# 4. Localisation syntax
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Localisation =='

$locPath = Join-Path $ModRoot 'localisation\english\rss_l_english.yml'
if (Test-Path -LiteralPath $locPath) {
    $locBytes = [System.IO.File]::ReadAllBytes($locPath)
    $hasBom = ($locBytes.Length -ge 3 -and $locBytes[0] -eq 0xEF -and $locBytes[1] -eq 0xBB -and $locBytes[2] -eq 0xBF)
    Check $hasBom 'rss_l_english.yml starts with a UTF-8 BOM'
    $locText = [System.Text.Encoding]::UTF8.GetString($locBytes, 3, ($locBytes.Length - 3))
    $locLines = $locText -split "`r?`n"
    Check ($locLines.Count -gt 0 -and $locLines[0].Trim() -eq 'l_english:') 'Localisation header is l_english:'
    $malformed = New-Object System.Collections.Generic.List[string]
    $seenLoc = @{}
    $dups = New-Object System.Collections.Generic.List[string]
    for ($i = 1; $i -lt $locLines.Count; $i++) {
        $line = $locLines[$i]
        if ($line.Trim() -eq '' -or $line.TrimStart().StartsWith('#')) { continue }
        $m = [regex]::Match($line, '^\s+([A-Za-z0-9_.\-]+):\d*\s+"(.*)"\s*$')
        if (-not $m.Success) { $malformed.Add(('line ' + ($i + 1))); continue }
        $k = $m.Groups[1].Value
        if ($seenLoc.ContainsKey($k)) { $dups.Add($k) } else { $seenLoc[$k] = $true }
    }
    Check ($malformed.Count -eq 0) 'Every localisation line is a well-formed key/value pair'
    if ($malformed.Count -gt 0) { Write-Host ('       - ' + ($malformed -join ', ')) }
    Check ($dups.Count -eq 0) 'No duplicate localisation keys in our file'
    if ($dups.Count -gt 0) { Write-Host ('       - ' + (($dups | Select-Object -Unique) -join ', ')) }
}
$replaceLocPath = Join-Path $ModRoot 'localisation\replace\english\rss_overrides_l_english.yml'
if (Test-Path -LiteralPath $replaceLocPath) {
    $rlBytes = [System.IO.File]::ReadAllBytes($replaceLocPath)
    $rlHasBom = ($rlBytes.Length -ge 3 -and $rlBytes[0] -eq 0xEF -and $rlBytes[1] -eq 0xBB -and $rlBytes[2] -eq 0xBF)
    Check $rlHasBom 'rss_overrides_l_english.yml starts with a UTF-8 BOM'
    $rlText = [System.Text.Encoding]::UTF8.GetString($rlBytes, 3, ($rlBytes.Length - 3))
    $rlLines = $rlText -split "`r?`n"
    Check ($rlLines.Count -gt 0 -and $rlLines[0].Trim() -eq 'l_english:') 'Overrides localisation header is l_english:'
    $rlMalformed = 0
    for ($i = 1; $i -lt $rlLines.Count; $i++) {
        $line = $rlLines[$i]
        if ($line.Trim() -eq '' -or $line.TrimStart().StartsWith('#')) { continue }
        if (-not [regex]::IsMatch($line, '^\s+([A-Za-z0-9_.\-]+):\d*\s+"(.*)"\s*$')) { $rlMalformed++ }
    }
    Check ($rlMalformed -eq 0) 'Every overrides localisation line is a well-formed key/value pair'
}

# ---------------------------------------------------------------------------
# 5. Focus tree
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Focus tree =='

$focusPath = Join-Path $ModRoot 'common\national_focus\STG.txt'
$focusText = Remove-ScriptComments (Read-Utf8Text $focusPath)
Check ($focusText -match '(?m)^focus_tree\s*=\s*\{') 'Focus file contains focus_tree = {'
Check ($focusText -match '(?m)^\s*id\s*=\s*stalliongrad\s*$') 'Focus tree id is stalliongrad'
Check ($focusText -notmatch '(?m)^\s*shared_focus\s*=') 'No shared_focus blocks in STG.txt'

$focusBlocks = New-Object System.Collections.Generic.List[object]
foreach ($m in [regex]::Matches($focusText, '(?m)^\tfocus\s*=\s*\{')) {
    $block = Get-BraceBlock -Text $focusText -OpenIndex ($m.Index + $m.Length - 1)
    if ($null -eq $block) { continue }
    $idM = [regex]::Match($block, '(?m)^\s*id\s*=\s*([A-Za-z_][A-Za-z0-9_]*)\s*$')
    $iconM = [regex]::Match($block, '(?m)^\s*icon\s*=\s*(GFX_[A-Za-z0-9_]+)')
    $xM = [regex]::Match($block, '(?m)^\s*x\s*=\s*(-?\d+)')
    $yM = [regex]::Match($block, '(?m)^\s*y\s*=\s*(-?\d+)')
    $focusBlocks.Add([pscustomobject]@{
        Id = $(if ($idM.Success) { $idM.Groups[1].Value } else { '' })
        Icon = $(if ($iconM.Success) { $iconM.Groups[1].Value } else { '' })
        X = $(if ($xM.Success) { [int]$xM.Groups[1].Value } else { -999 })
        Y = $(if ($yM.Success) { [int]$yM.Groups[1].Value } else { -999 })
        Body = $block
    })
}
$focusIds = @{}
$coordSeen = @{}
$dupFocus = New-Object System.Collections.Generic.List[string]
$dupCoord = New-Object System.Collections.Generic.List[string]
foreach ($f in $focusBlocks) {
    Check ($f.Id -ne '') 'Focus block has an id'
    if ($f.Id -ne '') {
        if ($focusIds.ContainsKey($f.Id)) { $dupFocus.Add($f.Id) } else { $focusIds[$f.Id] = $f }
    }
    $ck = ("" + $f.X + "," + $f.Y)
    if ($coordSeen.ContainsKey($ck)) { $dupCoord.Add($ck) } else { $coordSeen[$ck] = $f.Id }
}
Check ($focusBlocks.Count -ge 80) ("Focus count is substantial (" + $focusBlocks.Count + ")")
Check ($dupFocus.Count -eq 0) 'All focus IDs are unique'
if ($dupFocus.Count -gt 0) { Write-Host ('       - ' + ($dupFocus -join ', ')) }
Check ($dupCoord.Count -eq 0) 'All focus coordinates are unique'
if ($dupCoord.Count -gt 0) { Write-Host ('       - ' + ($dupCoord -join ', ')) }
$tightPairs = New-Object System.Collections.Generic.List[string]
for ($i = 0; $i -lt $focusBlocks.Count; $i++) {
    for ($j = $i + 1; $j -lt $focusBlocks.Count; $j++) {
        $a = $focusBlocks[$i]; $b = $focusBlocks[$j]
        if ($a.X -ge $b.X) { $dx = $a.X - $b.X } else { $dx = $b.X - $a.X }
        if ($a.Y -ge $b.Y) { $dy = $a.Y - $b.Y } else { $dy = $b.Y - $a.Y }
        if ($dy -le 1 -and $dx -lt 2 -and -not ($dx -eq 0 -and $dy -eq 1)) {
            $tightPairs.Add($a.Id + '/' + $b.Id + ' @ ' + $a.X + ',' + $a.Y + ' vs ' + $b.X + ',' + $b.Y)
        }
    }
}
Check ($tightPairs.Count -eq 0) 'No focuses overlap or crowd horizontally (x spacing >= 2 unless vertically stacked)'
if ($tightPairs.Count -gt 0) { Write-Host ('       - ' + ($tightPairs -join ', ')) }

$missingPrereq = New-Object System.Collections.Generic.List[string]
$missingIcon = New-Object System.Collections.Generic.List[string]
$missingFocusLoc = New-Object System.Collections.Generic.List[string]
foreach ($f in $focusBlocks) {
    foreach ($pm in [regex]::Matches($f.Body, '(?m)^\s*focus\s*=\s*([A-Za-z_][A-Za-z0-9_]*)\s*$')) {
        $ref = $pm.Groups[1].Value
        if (-not $focusIds.ContainsKey($ref)) { $missingPrereq.Add($f.Id + ' -> ' + $ref) }
    }
    if ($f.Icon -ne '' -and -not $sprites.ContainsKey($f.Icon)) { $missingIcon.Add($f.Id + ' -> ' + $f.Icon) }
    if ($f.Id -ne '' -and -not $allLoc.ContainsKey($f.Id)) { $missingFocusLoc.Add($f.Id) }
}
Check ($missingPrereq.Count -eq 0) 'All prerequisite / mutually_exclusive focus references resolve'
if ($missingPrereq.Count -gt 0) { Write-Host ('       - ' + ($missingPrereq -join ', ')) }
Check ($missingIcon.Count -eq 0) 'All focus icons resolve to EaW or vanilla sprites'
if ($missingIcon.Count -gt 0) { Write-Host ('       - ' + ($missingIcon -join ', ')) }
Check ($missingFocusLoc.Count -eq 0) 'Every focus has a localisation key'
if ($missingFocusLoc.Count -gt 0) { Write-Host ('       - ' + ($missingFocusLoc -join ', ')) }

$legacyReq = @('vasya_1','vasya_2','polya_1','polya_2','conditions','elections','new_leaders','vasya_leader','sinister_leader','darkwing_leader','equestrian_cores','equestrian_cores2','STG_colleges_and_universities','rocket_technology','STG_liquid_magic','end_food_problem1','end_food_problem2','STG_food_market','world_revolution','peterhoof_academy','konzan_research_facility','fighting_for_victory','the_palace','STG_advisors','manifesto_of_materialism')
foreach ($lid in $legacyReq) { Check ($focusIds.ContainsKey($lid)) ("Legacy focus ID preserved: " + $lid) }

# ---------------------------------------------------------------------------
# 6. Events, scripted effects, ideas, decisions
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== Events and scripted effects =='

$eventsPath = Join-Path $ModRoot 'events\rss_events.txt'
$eventsText = Remove-ScriptComments (Read-Utf8Text $eventsPath)
Check ($eventsText -match '(?m)^add_namespace\s*=\s*rss\s*$') 'Events file declares namespace rss'
$eventIds = @{}
foreach ($m in [regex]::Matches($eventsText, '(?m)^\s*id\s*=\s*(rss\.\d+)\s*$')) { $eventIds[$m.Groups[1].Value] = $true }
Check ($eventIds.Count -ge 13) ("Events defined: " + $eventIds.Count)
# Every event must have title, desc and option name loc keys.
$eventLocMissing = New-Object System.Collections.Generic.List[string]
foreach ($eid in $eventIds.Keys) {
    foreach ($suffix in @('.t', '.d')) {
        if (-not $allLoc.ContainsKey($eid + $suffix)) { $eventLocMissing.Add($eid + $suffix) }
    }
}
foreach ($m in [regex]::Matches($eventsText, '(?m)^\s*name\s*=\s*(rss\.\d+\.[a-z])\s*$')) {
    if (-not $allLoc.ContainsKey($m.Groups[1].Value)) { $eventLocMissing.Add($m.Groups[1].Value) }
}
foreach ($m in [regex]::Matches($eventsText, '(?m)^\s*picture\s*=\s*(GFX_[A-Za-z0-9_]+)\s*$')) {
    Check ($sprites.ContainsKey($m.Groups[1].Value)) ("Event picture resolves: " + $m.Groups[1].Value)
}
Check ($eventLocMissing.Count -eq 0) 'Every event title, description and option has localisation'
if ($eventLocMissing.Count -gt 0) { Write-Host ('       - ' + (($eventLocMissing | Select-Object -Unique) -join ', ')) }

# Event refs in our script files must exist in our events file (new rss.N refs).
$missingEventRef = New-Object System.Collections.Generic.List[string]
$ourScriptTexts = @()
foreach ($f in $scriptFiles) {
    if ($f.FullName -like '*\events\rss_events.txt') { continue }
    $ourScriptTexts += (Remove-ScriptComments (Read-Utf8Text $f.FullName))
}
foreach ($t in $ourScriptTexts) {
    foreach ($m in [regex]::Matches($t, 'country_event\s*=\s*\{\s*id\s*=\s*(rss\.\d+)')) {
        if (-not $eventIds.ContainsKey($m.Groups[1].Value)) { $missingEventRef.Add($m.Groups[1].Value) }
    }
    foreach ($m in [regex]::Matches($t, 'country_event\s*=\s*(rss\.\d+)\b')) {
        if (-not $eventIds.ContainsKey($m.Groups[1].Value)) { $missingEventRef.Add($m.Groups[1].Value) }
    }
}
Check ($missingEventRef.Count -eq 0) 'Every rss event reference resolves to a defined event'
if ($missingEventRef.Count -gt 0) { Write-Host ('       - ' + (($missingEventRef | Select-Object -Unique) -join ', ')) }

# Scripted effects defined in our file.
$effectsText = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot 'common\scripted_effects\rss_effects.txt'))
$ourEffects = @{}
foreach ($m in [regex]::Matches($effectsText, '(?m)^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{')) { $ourEffects[$m.Groups[1].Value] = $true }
Check ($ourEffects.Count -ge 6) ("Scripted effects defined: " + $ourEffects.Count)
$effectRefs = @('rss_famine_advance','rss_plan_add_progress','rss_party_line_shift_vasya','rss_party_line_shift_altidiya','rss_party_line_shift_sinister','rss_party_line_shift_darkwing','rss_party_line_normalize')
foreach ($er in $effectRefs) { Check ($ourEffects.ContainsKey($er)) ("Scripted effect defined: " + $er) }

# Scripted localisation keys.
$slText = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot 'common\scripted_localisation\rss_scripted_localisation.txt'))
$missingSlLoc = New-Object System.Collections.Generic.List[string]
foreach ($m in [regex]::Matches($slText, 'localization_key\s*=\s*([A-Za-z0-9_]+)')) {
    if (-not $ourLoc.ContainsKey($m.Groups[1].Value)) { $missingSlLoc.Add($m.Groups[1].Value) }
}
foreach ($m in [regex]::Matches($slText, 'name\s*=\s*([A-Za-z0-9_]+)')) {
    Check ($ourLoc.ContainsKey($m.Groups[1].Value + '_tt') -or $m.Groups[1].Value -in @('RSSPartyLineStatusLoc','RSSPartyLineCommitmentLoc')) ("Scripted localisation name present: " + $m.Groups[1].Value)
}
Check ($missingSlLoc.Count -eq 0) 'All scripted localisation keys exist in our localisation'
if ($missingSlLoc.Count -gt 0) { Write-Host ('       - ' + ($missingSlLoc -join ', ')) }

Write-Host ''
Write-Host '== Ideas =='

$ideasPath = Join-Path $ModRoot 'common\ideas\zzz_RSS_ideas.txt'
$ideasText = Remove-ScriptComments (Read-Utf8Text $ideasPath)
$ourIdeas = @{}
$missingIdeaPic = New-Object System.Collections.Generic.List[string]
$missingIdeaMod = New-Object System.Collections.Generic.List[string]
$missingIdeaLoc = New-Object System.Collections.Generic.List[string]
$modifierDocs = $null
$modDocPath = Join-Path $GameRoot 'documentation\modifiers_documentation.md'
if (Test-Path -LiteralPath $modDocPath) { $modifierDocs = [System.IO.File]::ReadAllText($modDocPath) }
foreach ($m in [regex]::Matches($ideasText, '(?ms)^\t\t([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{')) {
    $iid = $m.Groups[1].Value
    $block = Get-BraceBlock -Text $ideasText -OpenIndex ($m.Index + $m.Length - 1)
    $ourIdeas[$iid] = $true
    $pm = [regex]::Match($block, '(?m)^\s*picture\s*=\s*([A-Za-z0-9_]+)')
    if ($pm.Success) {
        if (-not $sprites.ContainsKey('GFX_idea_' + $pm.Groups[1].Value)) { $missingIdeaPic.Add($iid + ' -> GFX_idea_' + $pm.Groups[1].Value) }
    } else { $missingIdeaPic.Add($iid + ' -> no picture') }
    if ($null -ne $modifierDocs) {
        $modBlock = Get-BlockById -Text $block -Id 'modifier'
        if ($null -ne $modBlock) {
            foreach ($line in ($modBlock -split "`r?`n")) {
                $lm = [regex]::Match($line, '^\s*([a-z_][a-z0-9_]*)\s*=\s*-?\d')
                if ($lm.Success) {
                    $key = $lm.Groups[1].Value
                    $docHit = [regex]::IsMatch($modifierDocs, '(?m)^##\s+' + [regex]::Escape($key) + '\s*$')
                    $eawHit = $false
                    if ($key -eq 'communism_drift') {
                        # EaW's own STG ideas use communism_drift even though it is not listed in the 1.20 docs dump.
                        $eawIdeasPath = Join-Path $EawRoot 'common\ideas\zzz_STG_ideas.txt'
                        if (Test-Path -LiteralPath $eawIdeasPath) { $eawHit = ((Read-Utf8Text $eawIdeasPath) -match ('(?m)^\s*communism_drift\s*=')) }
                    }
                    if (-not ($docHit -or $eawHit)) { $missingIdeaMod.Add($iid + ' -> ' + $key) }
                }
            }
        }
    }
    if (-not $allLoc.ContainsKey($iid)) { $missingIdeaLoc.Add($iid) }
    if (-not $allLoc.ContainsKey($iid + '_desc')) { $missingIdeaLoc.Add($iid + '_desc') }
}
Check ($ourIdeas.Count -ge 20) ("New ideas defined: " + $ourIdeas.Count)
Check ($missingIdeaPic.Count -eq 0) 'All new idea pictures resolve to EaW or vanilla idea sprites'
if ($missingIdeaPic.Count -gt 0) { Write-Host ('       - ' + ($missingIdeaPic -join ', ')) }
Check ($missingIdeaMod.Count -eq 0) 'All new idea modifier keys exist in 1.20 modifier documentation'
if ($missingIdeaMod.Count -gt 0) { Write-Host ('       - ' + ($missingIdeaMod -join ', ')) }
Check ($missingIdeaLoc.Count -eq 0) 'Every new idea has name and description localisation'
if ($missingIdeaLoc.Count -gt 0) { Write-Host ('       - ' + ($missingIdeaLoc -join ', ')) }

# Idea references across our focus / event / decision / effect / on_action files.
$ideaRefs = New-Object System.Collections.Generic.List[string]
foreach ($t in ($ourScriptTexts + @($ideasText))) {
    foreach ($m in [regex]::Matches($t, '(?:add_ideas|remove_ideas|has_idea)\s*=\s*([A-Za-z_][A-Za-z0-9_]*)')) { $ideaRefs.Add($m.Groups[1].Value) }
    foreach ($m in [regex]::Matches($t, 'add_idea\s*=\s*([A-Za-z_][A-Za-z0-9_]*)')) { $ideaRefs.Add($m.Groups[1].Value) }
    foreach ($m in [regex]::Matches($t, 'remove_idea\s*=\s*([A-Za-z_][A-Za-z0-9_]*)')) { $ideaRefs.Add($m.Groups[1].Value) }
    foreach ($m in [regex]::Matches($t, 'idea\s*=\s*([A-Za-z_][A-Za-z0-9_]*)\s+days')) { $ideaRefs.Add($m.Groups[1].Value) }
}
$unknownIdeaRefs = @($ideaRefs | Sort-Object -Unique | Where-Object { -not $ourIdeas.ContainsKey($_) -and -not $eawIdeas.ContainsKey($_) -and $_ -ne 'yes' })
Check ($unknownIdeaRefs.Count -eq 0) 'All idea references in our files resolve to our ideas or EaW ideas'
if ($unknownIdeaRefs.Count -gt 0) { Write-Host ('       - ' + ($unknownIdeaRefs -join ', ')) }

Write-Host ''
Write-Host '== Decisions =='

$catPath = Join-Path $ModRoot 'common\decisions\categories\rss_decision_categories.txt'
$catText = Remove-ScriptComments (Read-Utf8Text $catPath)
$catIds = @()
foreach ($m in [regex]::Matches($catText, '(?m)^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{')) {
    $cid = $m.Groups[1].Value
    $catIds += $cid
    $cb = Get-BraceBlock -Text $catText -OpenIndex ($m.Index + $m.Length - 1)
    $iconM = [regex]::Match($cb, '(?m)^\s*icon\s*=\s*([A-Za-z0-9_]+)')
    if ($iconM.Success) {
        $iconName = $iconM.Groups[1].Value
        $ok = $sprites.ContainsKey($iconName) -or $sprites.ContainsKey('GFX_decision_category_' + $iconName)
        Check $ok ("Category icon resolves (" + $cid + ' -> ' + $iconName + ')')
    }
    Check ($allLoc.ContainsKey($cid) -and $allLoc.ContainsKey($cid + '_desc')) ("Category has localisation: " + $cid)
}
Check ($catIds.Count -eq 6) ("New decision categories defined: " + $catIds.Count)

$decPath = Join-Path $ModRoot 'common\decisions\rss_decisions.txt'
$decText = Remove-ScriptComments (Read-Utf8Text $decPath)
$decisionCount = 0
$missingDecisionRefs = New-Object System.Collections.Generic.List[string]
foreach ($rootId in $catIds) {
    $rootBlock = Get-BlockById -Text $decText -Id $rootId
    if ($null -eq $rootBlock) { continue }
    $inner = $rootBlock.Substring(1, $rootBlock.Length - 2)
    foreach ($dm in [regex]::Matches($inner, '(?m)^\t([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{')) {
        $did = $dm.Groups[1].Value
        $decisionCount++
        $db = Get-BraceBlock -Text $inner -OpenIndex ($dm.Index + $dm.Length - 1)
        $iconM = [regex]::Match($db, '(?m)^\s*icon\s*=\s*([A-Za-z0-9_]+)')
        if (-not $iconM.Success) { $missingDecisionRefs.Add($did + ' -> no icon') }
        else {
            $iconName = $iconM.Groups[1].Value
            if (-not ($sprites.ContainsKey($iconName) -or $sprites.ContainsKey('GFX_decision_' + $iconName))) { $missingDecisionRefs.Add($did + ' -> ' + $iconName) }
        }
        if (-not $allLoc.ContainsKey($did)) { $missingDecisionRefs.Add($did + ' -> loc') }
        if (-not $allLoc.ContainsKey($did + '_desc')) { $missingDecisionRefs.Add($did + '_desc -> loc') }
        foreach ($tm in [regex]::Matches($db, 'custom_effect_tooltip\s*=\s*([A-Za-z0-9_]+)')) {
            if (-not $allLoc.ContainsKey($tm.Groups[1].Value)) { $missingDecisionRefs.Add($did + ' -> tooltip ' + $tm.Groups[1].Value) }
        }
        foreach ($em in [regex]::Matches($db, 'country_event\s*=\s*(rss\.\d+)\b')) {
            if (-not $eventIds.ContainsKey($em.Groups[1].Value)) { $missingDecisionRefs.Add($did + ' -> event ' + $em.Groups[1].Value) }
        }
    }
}
Check ($decisionCount -eq 40) ("New decisions defined: " + $decisionCount)
Check ($missingDecisionRefs.Count -eq 0) 'Decision icons, localisation and tooltips resolve'
if ($missingDecisionRefs.Count -gt 0) { Write-Host ('       - ' + (($missingDecisionRefs | Select-Object -Unique) -join ', ')) }

# The copied STG decisions file must not reference removed focus IDs.
$stgDecText = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot 'common\decisions\STG_decisions.txt'))
foreach ($m in [regex]::Matches($stgDecText, 'has_completed_focus\s*=\s*([A-Za-z_][A-Za-z0-9_]*)')) {
    $ref = $m.Groups[1].Value
    if ($ref -notin @('GRF_free_elections')) {
        Check ($focusIds.ContainsKey($ref)) ("STG_decisions focus reference resolves: " + $ref)
    }
}
Check ($stgDecText -match 'country_event\s*=\s*rss\.30') 'STG_decisions Palace completion fires rss.30'

# ---------------------------------------------------------------------------
# 7. On actions and AI plans
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '== On actions and AI plans =='

$onPath = Join-Path $ModRoot 'common\on_actions\eaw_STG_on_actions.txt'
$onText = Remove-ScriptComments (Read-Utf8Text $onPath)
Check ($onText -match '(?m)^on_actions\s*=\s*\{') 'on_actions shadow file has on_actions = {'
foreach ($hook in @('on_startup','on_peace','on_leave_faction','on_government_change','on_peaceconference_ended')) {
    Check ($onText -match ('(?m)^\t' + $hook + '\s*=\s*\{')) ("on_actions hook present: " + $hook)
}
Check ($onText -notmatch 'stalliongrad\.2\b') 'Old startup event chain stalliongrad.2 is not fired'
Check ($onText -notmatch 'stalliongrad\.139\b') 'Altidiya death event stalliongrad.139 is not fired'
$rssOnPath = Join-Path $ModRoot 'common\on_actions\rss_on_actions.txt'
$rssOnText = Remove-ScriptComments (Read-Utf8Text $rssOnPath)
Check ($rssOnText -match '(?m)^\son_monthly\s*=\s*\{') 'Monthly pulse watcher exists (on_monthly)'
Check ($rssOnText -notmatch '(?m)^\s*on_monthly_pulse\s*=') 'No invalid on_monthly_pulse hook'

$planFocusRefs = New-Object System.Collections.Generic.List[string]
foreach ($pf in @('STG_historical_strategy_plan.txt','STG_alternate_strategy_plan.txt')) {
    $pt = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot ('common\ai_strategy_plans\' + $pf)))
    foreach ($m in [regex]::Matches($pt, '(?ms)ai_national_focuses\s*=\s*\{(.*?)\}')) {
        foreach ($fm in [regex]::Matches($m.Groups[1].Value, '(?m)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*$')) {
            $ref = $fm.Groups[1].Value
            if (-not $focusIds.ContainsKey($ref)) { $planFocusRefs.Add($pf + ' -> ' + $ref) }
        }
    }
}
Check ($planFocusRefs.Count -eq 0) 'AI strategy plans only reference focuses in the new tree'
if ($planFocusRefs.Count -gt 0) { Write-Host ('       - ' + ($planFocusRefs -join ', ')) }

$sgText = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot 'common\scripted_guis\rss_party_line_gui.txt'))
Check ($sgText -match 'rss_party_line_gui' -and $sgText -match 'rss_party_line_panel') 'Scripted GUI defines the Party Line panel'
$guiText = Remove-ScriptComments (Read-Utf8Text (Join-Path $ModRoot 'interface\rss_party_line_gui.gui'))
Check ($guiText -match 'name\s*=\s*"rss_party_line_panel"') 'Interface GUI defines the rss_party_line_panel window'

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host ('Passed: ' + $script:Passes + '  Failed: ' + $script:Failures.Count + '  Warnings: ' + $script:Warnings.Count)
if ($script:Failures.Count -gt 0) {
    Write-Host 'FAILURES:'
    foreach ($f in $script:Failures) { Write-Host (' - ' + $f) }
    exit 1
}
Write-Host 'All checks passed.'
exit 0
