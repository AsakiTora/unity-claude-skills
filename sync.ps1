<#
.SYNOPSIS
    Copy selected skill packs and the Claude template from this library into one Unity project.

.DESCRIPTION
    Skills: every skill of the chosen packs is copied to <Project>\.claude\skills\<name>.
    Skills this script installed earlier but that are no longer selected are removed.
    Skills the project added by hand are never touched.

    Template (.claude agents/docs/hooks/rules, settings.json, statusline.sh, CLAUDE.md):
    a file is written only when it is missing, or when it still matches what the last
    sync wrote. A file the project changed since then is kept and reported.

    State is kept in <Project>\.claude\.library-sync.json. Use -WhatIf for a dry run.

.EXAMPLE
    .\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)][string]$ProjectPath,
    [ValidateSet('core', 'maintain', 'preprod', 'team')]
    [string[]]$Packs = @('core'),
    [switch]$SkipTemplate,
    # Allow a target that is not a Unity project (for testing into an empty folder).
    [switch]$AllowNonUnity
)

$ErrorActionPreference = 'Stop'
$library = $PSScriptRoot
$project = [IO.Path]::GetFullPath($ProjectPath)

if (-not (Test-Path -LiteralPath $project -PathType Container)) { throw "Project folder not found: $project" }
if (-not $AllowNonUnity -and -not (Test-Path -LiteralPath (Join-Path $project 'ProjectSettings\ProjectVersion.txt'))) {
    throw "Not a Unity project (no ProjectSettings\ProjectVersion.txt): $project. Pass -AllowNonUnity to override."
}
if ($Packs -notcontains 'core') { Write-Warning "Pack 'core' is not selected; most other skills expect it." }

$claudeDir = Join-Path $project '.claude'
$skillsDir = Join-Path $claudeDir 'skills'
$statePath = Join-Path $claudeDir '.library-sync.json'

function Get-Hash([string]$path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }

$state = @{ skills = @(); files = @{} }
if (Test-Path -LiteralPath $statePath) {
    $raw = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
    $state.skills = @($raw.skills)
    foreach ($p in $raw.files.PSObject.Properties) { $state.files[$p.Name] = $p.Value }
}

# --- Skills ---------------------------------------------------------------
$selected = @{}
foreach ($pack in $Packs) {
    foreach ($dir in Get-ChildItem -LiteralPath (Join-Path $library "packs\$pack") -Directory) {
        if ($selected.ContainsKey($dir.Name)) { throw "Skill '$($dir.Name)' exists in two packs." }
        $selected[$dir.Name] = $dir.FullName
    }
}

$added = 0; $updated = 0; $removed = 0; $conflicts = @(); $managed = @()
foreach ($name in ($selected.Keys | Sort-Object)) {
    $dst = Join-Path $skillsDir $name
    $exists = Test-Path -LiteralPath $dst
    if ($exists -and $state.skills -notcontains $name) {
        $conflicts += "skills\$name (project's own skill with the same name; left unchanged)"
        continue
    }
    $managed += $name
    if ($PSCmdlet.ShouldProcess($dst, $(if ($exists) { 'Replace skill' } else { 'Add skill' }))) {
        if ($exists) { Remove-Item -LiteralPath $dst -Recurse -Force }
        New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
        Copy-Item -LiteralPath $selected[$name] -Destination $dst -Recurse
    }
    if ($exists) { $updated++ } else { $added++ }
}
foreach ($name in $state.skills) {
    if ($selected.ContainsKey($name)) { continue }
    $dst = Join-Path $skillsDir $name
    if ((Test-Path -LiteralPath $dst) -and $PSCmdlet.ShouldProcess($dst, 'Remove skill no longer in selected packs')) {
        Remove-Item -LiteralPath $dst -Recurse -Force
    }
    $removed++
}

# --- Template -------------------------------------------------------------
$written = 0; $kept = 0
$newFiles = @{}
if (-not $SkipTemplate) {
    $templateRoot = Join-Path $library 'template'
    foreach ($file in Get-ChildItem -LiteralPath $templateRoot -File -Recurse -Force) {
        $rel = $file.FullName.Substring($templateRoot.Length + 1)
        $dst = Join-Path $project $rel
        $srcHash = Get-Hash $file.FullName
        if (Test-Path -LiteralPath $dst) {
            $dstHash = Get-Hash $dst
            if ($dstHash -eq $srcHash) { $newFiles[$rel] = $srcHash; continue }
            if ($state.files[$rel] -ne $dstHash) {
                $conflicts += "$rel (changed in the project; kept)"
                if ($state.files.ContainsKey($rel)) { $newFiles[$rel] = $state.files[$rel] }
                $kept++
                continue
            }
        }
        if ($PSCmdlet.ShouldProcess($dst, 'Write template file')) {
            New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $dst -Force
        }
        $newFiles[$rel] = $srcHash
        $written++
    }
}
else {
    $newFiles = $state.files
}

if ($PSCmdlet.ShouldProcess($statePath, 'Save sync state')) {
    New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
    [ordered]@{
        library  = $library
        packs    = $Packs
        syncedAt = (Get-Date).ToString('s')
        skills   = $managed
        files    = $newFiles
    } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $statePath -Encoding UTF8
}

Write-Host "Packs: $($Packs -join ', ')  ->  $project"
Write-Host "Skills: $added added, $updated updated, $removed removed"
if (-not $SkipTemplate) { Write-Host "Template files: $written written, $kept kept (project changes)" }
foreach ($c in $conflicts) { Write-Warning $c }
