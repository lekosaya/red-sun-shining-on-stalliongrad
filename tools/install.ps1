<#
.SYNOPSIS
    Installs Red Sun Shining on Stalliongrad into the local Hearts of Iron IV
    mod folder.

.DESCRIPTION
    Copies the red_sun_shining_on_stalliongrad mod folder into the HOI4 user mod
    directory and writes red_sun_shining_on_stalliongrad.mod with the correct
    absolute path for this machine. It does NOT edit dlc_load.json, the launcher
    playset database, or any game files; enable Equestria at War and this submod
    in the launcher after running this script.

    The installer is idempotent: running it again replaces the previously
    installed copy of this mod (and nothing else).

.PARAMETER UserModDir
    The HOI4 user "mod" directory. Defaults to the Documents (or OneDrive
    Documents) Paradox Interactive\Hearts of Iron IV\mod folder.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\install.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\install.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$UserModDir = ''
)

$ErrorActionPreference = 'Stop'

$modId = 'red_sun_shining_on_stalliongrad'
$modTitle = 'Red Sun Shining on Stalliongrad'
$repoRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $repoRoot $modId
$sourceModFile = Join-Path $repoRoot ($modId + '.mod')

if (-not (Test-Path -LiteralPath (Join-Path $sourceDir 'descriptor.mod'))) {
    throw "Mod source folder is incomplete: $sourceDir"
}
if (-not (Test-Path -LiteralPath $sourceModFile)) {
    throw "Root launcher descriptor is missing: $sourceModFile"
}

if (-not $UserModDir) {
    $candidates = @(
        (Join-Path $env:USERPROFILE 'OneDrive\Documents\Paradox Interactive\Hearts of Iron IV\mod'),
        (Join-Path $env:USERPROFILE 'Documents\Paradox Interactive\Hearts of Iron IV\mod')
    )
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) { $UserModDir = $c; break }
    }
    if (-not $UserModDir) { $UserModDir = $candidates[1] }
}

$userModDirFull = [System.IO.Path]::GetFullPath($UserModDir)
$paradoxDir = Split-Path -Parent $userModDirFull
if (-not (Test-Path -LiteralPath $userModDirFull)) {
    if (Test-Path -LiteralPath $paradoxDir) {
        if ($PSCmdlet.ShouldProcess($userModDirFull, 'Create HOI4 mod directory')) {
            New-Item -ItemType Directory -Path $userModDirFull -Force | Out-Null
        }
    }
    else {
        throw "Hearts of Iron IV user directory was not found at '$paradoxDir'. Run the game once, or pass -UserModDir pointing at your HOI4 'mod' folder."
    }
}

$targetDir = [System.IO.Path]::GetFullPath((Join-Path $userModDirFull $modId))
$targetModFile = [System.IO.Path]::GetFullPath((Join-Path $userModDirFull ($modId + '.mod')))

# Safety: only ever touch mod\red_sun_shining_on_stalliongrad and its .mod descriptor.
if ((Split-Path -Parent $targetDir) -ne $userModDirFull -or (Split-Path -Leaf $targetDir) -ne $modId) {
    throw "Refusing to write outside the expected mod folder: $targetDir"
}
if ((Split-Path -Parent $targetModFile) -ne $userModDirFull -or (Split-Path -Leaf $targetModFile) -ne ($modId + '.mod')) {
    throw "Refusing to write an unexpected descriptor path: $targetModFile"
}

if (Test-Path -LiteralPath $targetDir) {
    if ($PSCmdlet.ShouldProcess($targetDir, 'Replace previously installed mod folder')) {
        Remove-Item -LiteralPath $targetDir -Recurse -Force
        Copy-Item -LiteralPath $sourceDir -Destination $targetDir -Recurse -Force
    }
}
else {
    if ($PSCmdlet.ShouldProcess($targetDir, 'Copy mod folder')) {
        Copy-Item -LiteralPath $sourceDir -Destination $targetDir -Recurse -Force
    }
}

# Build the outer launcher descriptor with the absolute path used by local mods.
$template = [System.IO.File]::ReadAllText($sourceModFile, [System.Text.Encoding]::UTF8)
$targetPathForward = $targetDir -replace '\\', '/'
$pathPattern = '(?m)^\s*path\s*=\s*"[^"]*"'
if ($template -notmatch $pathPattern) {
    throw ('Root descriptor does not contain a path = "..." field: ' + $sourceModFile)
}
$launcherDescriptor = [regex]::Replace($template, $pathPattern, 'path="' + $targetPathForward + '"')

if ($PSCmdlet.ShouldProcess($targetModFile, 'Write launcher descriptor')) {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($targetModFile, $launcherDescriptor, $utf8NoBom)
}

if ($PSBoundParameters.ContainsKey('WhatIf') -and $PSBoundParameters['WhatIf']) {
    Write-Host ''
    Write-Host 'WhatIf: no files were changed.'
    exit 0
}

$installedFiles = @(Get-ChildItem -LiteralPath $targetDir -Recurse -File)
Write-Host ''
Write-Host ("Installed " + $installedFiles.Count + " files to: " + $targetDir)
Write-Host ("Launcher descriptor: " + $targetModFile)
Write-Host ''
Write-Host 'Your launcher playset was NOT modified. To play:'
Write-Host '  1. Open the Hearts of Iron IV launcher.'
Write-Host '  2. Open Playsets and make sure "Equestria at War" is enabled first.'
Write-Host '  3. Add "' + $modTitle + '" to the same playset and place it BELOW Equestria at War (it depends on EaW).'
Write-Host '  4. Start a new game as Stalliongrad.'
