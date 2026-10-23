<#
.SYNOPSIS
    Copy selected skill packs and project instructions from this library into one Unity project,
    in the layout each coding agent reads.

.DESCRIPTION
    packs/ and template/ are the only source. Each target is generated from them:

      claude  .claude/skills, .claude/{agents,docs,hooks,rules}, settings.json, statusline.sh, CLAUDE.md
              (Claude Code; full feature set: hooks, subagents, path-scoped rules)
      agents  .agents/skills, .agents/docs, .agents/rules, AGENTS.md, GEMINI.md
              (Codex, Antigravity, Gemini CLI, GitHub Copilot, Cursor and other Agent Skills tools;
              `.claude/` paths and `CLAUDE.md` in the copied text are rewritten to `.agents/` / `AGENTS.md`)
      cursor  .cursor/rules/*.mdc generated from the rules (path globs kept); use together with `agents`

    Skills: every skill of the chosen packs is copied to the target's skills folder. Skills this
    script installed earlier but that are no longer selected are removed. Skills the project added
    by hand are never touched.

    Other files: a file is written only when it is missing, or when it still matches what the last
    sync wrote. A file the project changed since then is kept and reported.

    State is kept per target in <Project>\.claude|.agents|.cursor\.library-sync.json.
    Use -WhatIf for a dry run.

.EXAMPLE
    .\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -WhatIf
.EXAMPLE
    .\sync.ps1 -ProjectPath D:\ProjectUnity\MyGame -Packs core,maintain -Target claude,agents,cursor
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)][string]$ProjectPath,
    [ValidateSet('core', 'maintain', 'preprod', 'team')]
    [string[]]$Packs = @('core'),
    [ValidateSet('claude', 'agents', 'cursor')]
    [string[]]$Target = @('claude'),
    # Sync skills only; skip instructions, docs, rules, hooks and settings.
    [switch]$SkipTemplate,
    # Allow a target that is not a Unity project (for testing into an empty folder).
    [switch]$AllowNonUnity
)

$ErrorActionPreference = 'Stop'
$library = $PSScriptRoot
$templateRoot = Join-Path $library 'template'
$project = [IO.Path]::GetFullPath($ProjectPath)
$utf8 = New-Object Text.UTF8Encoding $false
$textExtensions = @('.md', '.txt', '.json', '.yaml', '.yml', '.sh', '.ps1', '.py', '.cs', '.mdc')

if (-not (Test-Path -LiteralPath $project -PathType Container)) { throw "Project folder not found: $project" }
if (-not $AllowNonUnity -and -not (Test-Path -LiteralPath (Join-Path $project 'ProjectSettings\ProjectVersion.txt'))) {
    throw "Not a Unity project (no ProjectSettings\ProjectVersion.txt): $project. Pass -AllowNonUnity to override."
}
if ($Packs -notcontains 'core') { Write-Warning "Pack 'core' is not selected; most other skills expect it." }
if ($Target -contains 'cursor' -and $Target -notcontains 'agents') {
    Write-Warning "Target 'cursor' only writes rules; add 'agents' so Cursor also gets skills, docs and AGENTS.md."
}

function Get-Hash([string]$path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }

function Read-Text([string]$path) { [IO.File]::ReadAllText($path) }

function Write-Text([string]$path, [string]$text) {
    New-Item -ItemType Directory -Force -Path (Split-Path $path -Parent) | Out-Null
    [IO.File]::WriteAllText($path, $text, $utf8)
}

# Text seen by non-Claude agents: point at the .agents/ copies and AGENTS.md.
function Convert-ForAgents([string]$text) {
    $text.Replace('.claude/', '.agents/').Replace('.claude\', '.agents\').Replace('CLAUDE.md', 'AGENTS.md')
}

# Copy a folder; with -Rewrite, text files pass through Convert-ForAgents.
function Copy-Tree([string]$src, [string]$dst, [switch]$Rewrite) {
    foreach ($file in Get-ChildItem -LiteralPath $src -File -Recurse -Force) {
        $out = Join-Path $dst $file.FullName.Substring($src.Length + 1)
        if ($Rewrite -and $textExtensions -contains $file.Extension.ToLowerInvariant()) {
            Write-Text $out (Convert-ForAgents (Read-Text $file.FullName))
        }
        else {
            New-Item -ItemType Directory -Force -Path (Split-Path $out -Parent) | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $out -Force
        }
    }
}

# Split a rule file into its `paths:` globs and body.
function Read-Rule([string]$path) {
    $text = (Read-Text $path) -replace "`r`n", "`n"
    $globs = @()
    $body = $text
    if ($text -match '(?s)\A---\n(.*?)\n---\n') {
        $body = $text.Substring($Matches[0].Length)
        $globs = @([regex]::Matches($Matches[1], '(?m)^\s*-\s*"?([^"\n]+?)"?\s*$') | ForEach-Object { $_.Groups[1].Value })
    }
    $title = if ($body -match '(?m)^#\s+(.+)$') { $Matches[1].Trim() } else { [IO.Path]::GetFileNameWithoutExtension($path) }
    [pscustomobject]@{ Name = [IO.Path]::GetFileName($path); Globs = $globs; Body = $body.Trim(); Title = $title }
}

# Body of a doc inlined under an existing `##` heading: drop its own H1, demote the rest one level.
function Get-InlineBody([string]$text) {
    $text = (Convert-ForAgents ($text -replace "`r`n", "`n")).Trim()
    $text = [regex]::Replace($text, '\A#\s+[^\n]*\n+', '')
    [regex]::Replace($text, '(?m)^(#+)(?=\s)', '#$1')
}

# AGENTS.md: CLAUDE.md with library-owned imports inlined and the rest turned into pointers
# (kept well under the ~32 KB instruction limit some agents apply).
function New-AgentsMd {
    $inline = @('directory-structure.md', 'unity-dev-guide.md', 'coding-standards.md')
    $lines = @('<!-- Generated by sync.ps1 from the skill library. Edit the library, not this file. -->', '')
    foreach ($line in ((Read-Text (Join-Path $templateRoot 'CLAUDE.md')) -replace "`r`n", "`n").Split("`n")) {
        if ($line -match '^@(\S+)$') {
            $ref = $Matches[1]
            $name = [IO.Path]::GetFileName($ref)
            $src = Join-Path $templateRoot $ref
            if ($inline -contains $name -and (Test-Path -LiteralPath $src)) {
                $lines += Get-InlineBody (Read-Text $src)
            }
            elseif ($ref -like '.claude/*') { $lines += "Read ``$(Convert-ForAgents $ref)`` before working on related tasks." }
            else { $lines += "Read ``$ref`` (created by /setup-engine) before using engine APIs." }
            continue
        }
        $lines += (Convert-ForAgents $line).Replace('Claude Code subagents (`.agents/agents/`)', 'coding agents')
    }
    $rules = Get-ChildItem -LiteralPath (Join-Path $templateRoot '.claude\rules') -Filter *.md | Sort-Object Name | ForEach-Object { Read-Rule $_.FullName }
    $lines += '', '## Rules', ''
    foreach ($r in $rules | Where-Object { $_.Globs.Count -eq 0 }) {
        $lines += "### $($r.Title)", '', (Get-InlineBody $r.Body)
        $lines += ''
    }
    $lines += 'Read the matching rule file in `.agents/rules/` before editing files that match its pattern:', ''
    $lines += '| Rule | Applies to |', '|---|---|'
    foreach ($r in $rules | Where-Object { $_.Globs.Count -gt 0 }) {
        $lines += "| ``.agents/rules/$($r.Name)`` - $($r.Title) | ``$($r.Globs -join '`, `')`` |"
    }
    $lines += '', '## Skills', '', 'Task skills live in `.agents/skills/<name>/SKILL.md`. Load the matching skill before starting a task it covers.', ''
    $lines -join "`n"
}

# Cursor rule: same body, `paths:` globs become `globs:`; rules without globs always apply.
function New-CursorRule($rule) {
    $always = if ($rule.Globs.Count -eq 0) { 'true' } else { 'false' }
    @('---', "description: $($rule.Title)", "globs: $($rule.Globs -join ', ')", "alwaysApply: $always", '---', '',
        (Convert-ForAgents $rule.Body), '') -join "`n"
}

# Pick the skills of the chosen packs.
$selected = @{}
foreach ($pack in $Packs) {
    foreach ($dir in Get-ChildItem -LiteralPath (Join-Path $library "packs\$pack") -Directory) {
        if ($selected.ContainsKey($dir.Name)) { throw "Skill '$($dir.Name)' exists in two packs." }
        $selected[$dir.Name] = $dir.FullName
    }
}

$staging = Join-Path ([IO.Path]::GetTempPath()) ("library-sync-" + [guid]::NewGuid().ToString('N'))

try {
    foreach ($t in $Target) {
        $stateDir = Join-Path $project ".$t"
        $statePath = Join-Path $stateDir '.library-sync.json'
        $state = @{ skills = @(); files = @{} }
        if (Test-Path -LiteralPath $statePath) {
            $raw = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
            $state.skills = @($raw.skills)
            foreach ($p in $raw.files.PSObject.Properties) { $state.files[$p.Name] = $p.Value }
        }
        $conflicts = @()

        # --- Skills -----------------------------------------------------------
        $added = 0; $updated = 0; $removed = 0; $managed = @()
        if ($t -ne 'cursor') {
            $skillsDir = Join-Path $stateDir 'skills'
            foreach ($name in ($selected.Keys | Sort-Object)) {
                $dst = Join-Path $skillsDir $name
                $exists = Test-Path -LiteralPath $dst
                if ($exists -and $state.skills -notcontains $name) {
                    $conflicts += ".$t\skills\$name (project's own skill with the same name; left unchanged)"
                    continue
                }
                $managed += $name
                if ($PSCmdlet.ShouldProcess($dst, $(if ($exists) { 'Replace skill' } else { 'Add skill' }))) {
                    if ($exists) { Remove-Item -LiteralPath $dst -Recurse -Force }
                    if ($t -eq 'agents') { Copy-Tree $selected[$name] $dst -Rewrite }
                    else {
                        New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
                        Copy-Item -LiteralPath $selected[$name] -Destination $dst -Recurse
                    }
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
        }

        # --- Instructions, docs, rules ---------------------------------------
        $written = 0; $kept = 0
        $newFiles = @{}
        if ($SkipTemplate) { $newFiles = $state.files }
        else {
            switch ($t) {
                'claude' { $sourceRoot = $templateRoot }
                'agents' {
                    $sourceRoot = Join-Path $staging 'agents'
                    Copy-Tree (Join-Path $templateRoot '.claude\docs') (Join-Path $sourceRoot '.agents\docs') -Rewrite
                    Copy-Tree (Join-Path $templateRoot '.claude\rules') (Join-Path $sourceRoot '.agents\rules') -Rewrite
                    Write-Text (Join-Path $sourceRoot 'AGENTS.md') (New-AgentsMd)
                    Write-Text (Join-Path $sourceRoot 'GEMINI.md') "<!-- Generated by sync.ps1. Gemini CLI / Antigravity: project instructions live in AGENTS.md. -->`n@./AGENTS.md`n"
                }
                'cursor' {
                    $sourceRoot = Join-Path $staging 'cursor'
                    foreach ($f in Get-ChildItem -LiteralPath (Join-Path $templateRoot '.claude\rules') -Filter *.md) {
                        $rule = Read-Rule $f.FullName
                        Write-Text (Join-Path $sourceRoot (".cursor\rules\" + [IO.Path]::ChangeExtension($rule.Name, '.mdc'))) (New-CursorRule $rule)
                    }
                }
            }
            foreach ($file in Get-ChildItem -LiteralPath $sourceRoot -File -Recurse -Force) {
                $rel = $file.FullName.Substring($sourceRoot.Length + 1)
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
                if ($PSCmdlet.ShouldProcess($dst, 'Write file')) {
                    New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
                    Copy-Item -LiteralPath $file.FullName -Destination $dst -Force
                }
                $newFiles[$rel] = $srcHash
                $written++
            }
        }

        if ($PSCmdlet.ShouldProcess($statePath, 'Save sync state')) {
            New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
            [ordered]@{
                library  = $library
                target   = $t
                packs    = $Packs
                syncedAt = (Get-Date).ToString('s')
                skills   = $managed
                files    = $newFiles
            } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $statePath -Encoding UTF8
        }

        Write-Host "[$t] Packs: $($Packs -join ', ')  ->  $project"
        if ($t -ne 'cursor') { Write-Host "[$t] Skills: $added added, $updated updated, $removed removed" }
        if (-not $SkipTemplate) { Write-Host "[$t] Files: $written written, $kept kept (project changes)" }
        foreach ($c in $conflicts) { Write-Warning "[$t] $c" }
    }
}
finally {
    if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
}
