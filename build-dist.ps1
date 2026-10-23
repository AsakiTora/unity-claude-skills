<#
.SYNOPSIS
    Regenerate dist/<target>/ - ready-to-copy folders for each coding agent, built from packs/ and template/.

.DESCRIPTION
    dist/claude   Claude Code            -> copy its contents into the Unity project root
    dist/agents   Codex, Antigravity, Gemini CLI, GitHub Copilot, Cursor (skills + AGENTS.md)
    dist/cursor   Cursor rules (.cursor/rules/*.mdc); copy together with dist/agents

    Every folder contains all packs (core, maintain, preprod, team). dist/ is generated output:
    never edit it; edit packs/ or template/ and run this script again. To install only some
    packs, or to keep updating a project safely, use sync.ps1 instead.

.EXAMPLE
    .\build-dist.ps1
#>
[CmdletBinding()]
param(
    [ValidateSet('core', 'maintain', 'preprod', 'team')]
    [string[]]$Packs = @('core', 'maintain', 'preprod', 'team')
)

$ErrorActionPreference = 'Stop'
$dist = Join-Path $PSScriptRoot 'dist'

foreach ($t in 'claude', 'agents', 'cursor') {
    $out = Join-Path $dist $t
    if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    & (Join-Path $PSScriptRoot 'sync.ps1') -ProjectPath $out -Packs $Packs -Target $t -AllowNonUnity -WarningAction SilentlyContinue 6>$null | Out-Null
    Remove-Item -LiteralPath (Join-Path $out ".$t\.library-sync.json") -Force
    $files = @(Get-ChildItem -LiteralPath $out -File -Recurse -Force).Count
    Write-Host "dist/$t : $files files"
}
