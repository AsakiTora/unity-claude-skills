[CmdletBinding()]
param(
    [string]$SkillsRoot,
    [string]$LegacyRoot,
    [string]$InventoryPath,
    [switch]$Strict,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$scriptPath = $MyInvocation.MyCommand.Path
$defaultSkillsRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$repoRoot = Split-Path (Split-Path $defaultSkillsRoot -Parent) -Parent
$reportsRoot = [IO.Path]::GetFullPath((Join-Path (Split-Path $PSScriptRoot -Parent) 'reports'))
if (-not $SkillsRoot) { $SkillsRoot = $defaultSkillsRoot }
if (-not $LegacyRoot) { $LegacyRoot = Join-Path $repoRoot '.claude\skills' }
$SkillsRoot = [IO.Path]::GetFullPath($SkillsRoot)
$LegacyRoot = [IO.Path]::GetFullPath($LegacyRoot)
if (-not (Test-Path -LiteralPath $SkillsRoot -PathType Container)) { throw "Skills root not found: $SkillsRoot" }

function Get-RelativePath([string]$BasePath, [string]$Path) {
    $base = New-Object Uri(($BasePath.TrimEnd('\') + '\'))
    $target = New-Object Uri($Path)
    [Uri]::UnescapeDataString($base.MakeRelativeUri($target).ToString()).Replace('/', '\')
}
function Get-TextInfo([string]$Path) {
    $text = [IO.File]::ReadAllText($Path)
    $normalized = $text -replace "`r`n", "`n" -replace "`r", "`n"
    $lineCount = if ($normalized.Length -eq 0) { 0 } else {
        $count = ($normalized -split "`n").Count
        if ($normalized.EndsWith("`n")) { $count-- }
        $count
    }
    [pscustomobject]@{ Text = $text; Normalized = $normalized; Lines = $lineCount }
}
function Get-Hash([string]$Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() }

$errors = New-Object Collections.Generic.List[object]
$warnings = New-Object Collections.Generic.List[object]
function Add-Issue($List, [string]$Code, [string]$Skill, [string]$Message, [string]$File = '') {
    $List.Add([pscustomobject]@{ code = $Code; skill = $Skill; file = $File; message = $Message })
}
function Test-SimpleQuotes([string]$Value) {
    $trimmed = $Value.Trim()
    if ($trimmed.StartsWith("'")) { return ($trimmed.Length -ge 2 -and $trimmed.EndsWith("'")) }
    if ($trimmed.StartsWith('"')) { return ($trimmed.Length -ge 2 -and $trimmed.EndsWith('"') -and $trimmed -notmatch '(?<!\\)\\$') }
    return $true
}
function Test-BalancedFlowDelimiters([string]$Value) {
    $square = 0; $curly = 0; $quote = [char]0; $escaped = $false
    $trimmedValue = $Value.Trim()
    if ($trimmedValue.StartsWith('"')) { $quote = '"' }
    elseif ($trimmedValue.StartsWith("'")) { $quote = "'" }
    $index = 0
    foreach ($character in $Value.ToCharArray()) {
        $index++
        if ($escaped) { $escaped = $false; continue }
        if ($quote -eq '"' -and $character -eq '\') { $escaped = $true; continue }
        if ($quote -ne [char]0) {
            if ($index -gt ($Value.Length - $trimmedValue.Length) + 1 -and $character -eq $quote) { $quote = [char]0 }
            continue
        }
        switch ($character) {
            '[' { $square++ }
            ']' { $square--; if ($square -lt 0) { return $false } }
            '{' { $curly++ }
            '}' { $curly--; if ($curly -lt 0) { return $false } }
        }
    }
    return ($quote -eq [char]0 -and $square -eq 0 -and $curly -eq 0)
}

$skillDirectories = @(Get-ChildItem -LiteralPath $SkillsRoot -Directory | Sort-Object Name)
foreach ($directory in $skillDirectories) {
    if ($directory.Name -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        Add-Issue $errors 'name.invalid-folder' $directory.Name 'Skill folder names must use lowercase kebab-case.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $directory.FullName 'SKILL.md') -PathType Leaf)) {
        Add-Issue $errors 'entrypoint.missing' $directory.Name 'Skill directory has no SKILL.md entrypoint.'
    }
}
$skillFiles = @($skillDirectories | ForEach-Object {
    $entry = Join-Path $_.FullName 'SKILL.md'
    if (Test-Path -LiteralPath $entry -PathType Leaf) { Get-Item -LiteralPath $entry }
} | Sort-Object FullName)
$skillNames = @($skillFiles | ForEach-Object { $_.Directory.Name })
$skillNameSet = @{}
foreach ($name in $skillNames) { $skillNameSet[$name] = $true }
$legacySkillNameSet = @{}
if (Test-Path -LiteralPath $LegacyRoot -PathType Container) {
    foreach ($directory in Get-ChildItem -LiteralPath $LegacyRoot -Directory) { $legacySkillNameSet[$directory.Name] = $true }
}
$slashReferenceAllowlist = @{
    # Host/plugin commands are valid slash commands but are not project skills.
    'ck' = $true; 'chrome-devtools' = $true; 'clear' = $true; 'compact' = $true; 'github' = $true
    'plugin' = $true; 'reload-plugins' = $true; 'validate' = $true
    # Documentation placeholders and filesystem tokens are not commands.
    'command' = $true; 'skill-name' = $true; 'tmp' = $true
}
$inventorySkills = New-Object Collections.Generic.List[object]
$allFiles = @(Get-ChildItem -LiteralPath $SkillsRoot -File -Recurse | Where-Object {
    $_.FullName -notmatch '[\\/]reports[\\/]'
} | Sort-Object FullName)

foreach ($file in $skillFiles) {
    $folder = $file.Directory.Name
    $info = Get-TextInfo $file.FullName
    $frontmatter = @{}
    if (-not $info.Normalized.StartsWith("---`n")) {
        Add-Issue $errors 'frontmatter.missing' $folder 'SKILL.md must start with a YAML frontmatter delimiter.'
    } else {
        $closing = $info.Normalized.IndexOf("`n---`n", 4)
        if ($closing -lt 0) {
            Add-Issue $errors 'frontmatter.unclosed' $folder 'YAML frontmatter has no closing delimiter.'
        } else {
            $yaml = $info.Normalized.Substring(4, $closing - 4)
            $activeParent = $null
            $lineNumber = 1
            foreach ($line in ($yaml -split "`n")) {
                $lineNumber++
                if ([string]::IsNullOrWhiteSpace($line) -or $line -match '^\s*#') { continue }
                if ($line -match "`t") {
                    Add-Issue $errors 'frontmatter.tab-indentation' $folder "Tabs are not supported in structural frontmatter (line $lineNumber)."
                    continue
                }
                if ($line -match '^([A-Za-z][A-Za-z0-9_-]*):(?:\s*(.*))?$') {
                    $key = $Matches[1]
                    $rawValue = $Matches[2].Trim()
                    if ($frontmatter.ContainsKey($key)) { Add-Issue $errors 'frontmatter.duplicate-key' $folder "Duplicate frontmatter key: $key" }
                    else { $frontmatter[$key] = $rawValue.Trim('"').Trim("'") }
                    if (-not (Test-SimpleQuotes $rawValue)) { Add-Issue $errors 'frontmatter.unbalanced-quotes' $folder "Unbalanced simple quotes for key: $key" }
                    if (-not (Test-BalancedFlowDelimiters $rawValue)) { Add-Issue $errors 'frontmatter.unbalanced-flow' $folder "Unbalanced quotes or flow delimiters for key: $key" }
                    if ($rawValue -match '^[>|][+-]?$') { $frontmatter[$key] = '__block__' }
                    $activeParent = $key
                } elseif ($line -match '^ +\S' -and $activeParent) {
                    if ($frontmatter[$activeParent] -eq '__block__') { $frontmatter[$activeParent] = '__block-content__' }
                } else {
                    Add-Issue $errors 'frontmatter.malformed-line' $folder "Malformed structural frontmatter at line ${lineNumber}: $line"
                }
            }
            foreach ($required in @('name', 'description')) {
                if (-not $frontmatter.ContainsKey($required) -or [string]::IsNullOrWhiteSpace($frontmatter[$required]) -or $frontmatter[$required] -eq '__block__') {
                    Add-Issue $errors 'frontmatter.required' $folder "Missing or empty frontmatter field: $required"
                }
            }
            if ($frontmatter.ContainsKey('name') -and $frontmatter['name'] -ne $folder) {
                Add-Issue $errors 'name.folder-mismatch' $folder "Frontmatter name '$($frontmatter['name'])' does not match folder '$folder'."
            }
            if ($frontmatter.ContainsKey('name') -and $frontmatter['name'] -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
                Add-Issue $errors 'name.invalid' $folder 'Frontmatter name must use lowercase kebab-case.'
            }
            foreach ($field in @('name', 'description')) {
                if ($frontmatter.ContainsKey($field) -and $frontmatter[$field] -match '(?i)^(?:todo|tbd|placeholder|replace[-_ ]?me|example)(?:\b|$)') {
                    Add-Issue $errors 'frontmatter.placeholder' $folder "Frontmatter field '$field' contains placeholder content."
                }
            }
        }
    }

    $commandNames = New-Object Collections.Generic.List[string]
    $commandSources = @{}
    # A backticked slash token is an explicit command only when it is a complete
    # token. This deliberately ignores paths, URLs, HTML tags, and examples such
    # as `/story-*` or `/skill-name` placeholders followed by template syntax.
    $ownedMarkdownFiles = @(Get-ChildItem -LiteralPath $file.DirectoryName -File -Filter '*.md' -Recurse | Where-Object {
        $_.FullName -notmatch '[\\/](?:reports|generated|__pycache__)[\\/]'
    } | Sort-Object FullName)
    foreach ($markdownFile in $ownedMarkdownFiles) {
        $markdownInfo = Get-TextInfo $markdownFile.FullName
        $relativeMarkdown = Get-RelativePath $file.DirectoryName $markdownFile.FullName
        $validationText = [regex]::Replace($markdownInfo.Text, '(?ms)^\s*(?:```|~~~).*?^\s*(?:```|~~~)\s*$', '')
        foreach ($match in [regex]::Matches($validationText, '(?<!\!)\[[^\]]*\]\(([^)]+)\)')) {
            $target = $match.Groups[1].Value.Trim().Trim('<', '>')
            $target = ($target -split '\s+["'']', 2)[0]
            if ($target -match '^(?:[a-z][a-z0-9+.-]*:|#)' -or $target -match '[{}<>]') { continue }
            $pathPart = [Uri]::UnescapeDataString(($target -split '#', 2)[0]).Replace('/', '\')
            if ([string]::IsNullOrWhiteSpace($pathPart) -or $pathPart -notmatch '[\\/.]') { continue }
            $resolved = if ([IO.Path]::IsPathRooted($pathPart)) { $pathPart } else { Join-Path $markdownFile.DirectoryName $pathPart }
            if (-not (Test-Path -LiteralPath $resolved)) { Add-Issue $errors 'link.missing' $folder "Missing local Markdown target '$target'." $relativeMarkdown }
        }
        foreach ($match in [regex]::Matches($validationText, '`/([a-z](?:[a-z0-9-]{0,62}[a-z0-9])?)`')) {
            $name = $match.Groups[1].Value; $commandNames.Add($name); $commandSources[$name] = $relativeMarkdown
        }
        $prosePattern = '(?im)\b(?:invoke|run|use|call)\s+(?:(?:the|a)\s+)?(?:(?:skill|command)\s+)?/?`?/([a-z](?:[a-z0-9-]{0,62}[a-z0-9])?)(?=`|[\s.,;:!?)]|$)'
        foreach ($match in [regex]::Matches($validationText, $prosePattern)) {
            $name = $match.Groups[1].Value; $commandNames.Add($name); $commandSources[$name] = $relativeMarkdown
        }
    }
    $references = @($commandNames | Sort-Object -Unique)
    foreach ($reference in $references) {
        if (-not $skillNameSet.ContainsKey($reference) -and -not $legacySkillNameSet.ContainsKey($reference) -and -not $slashReferenceAllowlist.ContainsKey($reference)) {
            Add-Issue $errors 'reference.missing-skill' $folder "Slash-command reference '/$reference' has no matching skill folder in either tree." $commandSources[$reference]
        }
    }
    $inventorySkills.Add([ordered]@{ name = $folder; lines = $info.Lines; bytes = $file.Length; sha256 = Get-Hash $file.FullName; references = $references })
}

$duplicateGroups = @($allFiles | Group-Object { Get-Hash $_.FullName } | Where-Object Count -gt 1 | ForEach-Object {
    [ordered]@{ sha256 = $_.Name; files = @($_.Group | ForEach-Object { Get-RelativePath $SkillsRoot $_.FullName } | Sort-Object) }
})
foreach ($group in $duplicateGroups) { Add-Issue $warnings 'file.duplicate' '' ("Identical files: " + ($group.files -join ', ')) }

$drift = [ordered]@{ legacyRootPresent = (Test-Path -LiteralPath $LegacyRoot -PathType Container); onlyInAgents = @(); onlyInClaude = @(); changed = @() }
if ($drift.legacyRootPresent) {
    $compatibilityFilter = { $_.FullName -notmatch '[\\/](?:reports|generated|__pycache__)[\\/]' }
    $agentsByPath = @{}; foreach ($file in @($allFiles | Where-Object $compatibilityFilter)) { $agentsByPath[(Get-RelativePath $SkillsRoot $file.FullName)] = Get-Hash $file.FullName }
    $legacyFiles = @(Get-ChildItem -LiteralPath $LegacyRoot -File -Recurse | Where-Object $compatibilityFilter | Sort-Object FullName)
    $legacyByPath = @{}; foreach ($file in $legacyFiles) { $legacyByPath[(Get-RelativePath $LegacyRoot $file.FullName)] = Get-Hash $file.FullName }
    $drift.onlyInAgents = @($agentsByPath.Keys | Where-Object { -not $legacyByPath.ContainsKey($_) } | Sort-Object)
    $drift.onlyInClaude = @($legacyByPath.Keys | Where-Object { -not $agentsByPath.ContainsKey($_) } | Sort-Object)
    $drift.changed = @($agentsByPath.Keys | Where-Object { $legacyByPath.ContainsKey($_) -and $agentsByPath[$_] -ne $legacyByPath[$_] } | Sort-Object)
    if ($drift.onlyInAgents.Count -or $drift.onlyInClaude.Count -or $drift.changed.Count) { Add-Issue $warnings 'tree.drift' '' "Skill trees differ: agents-only=$($drift.onlyInAgents.Count), claude-only=$($drift.onlyInClaude.Count), changed=$($drift.changed.Count)." }
} else { Add-Issue $warnings 'tree.legacy-missing' '' "Legacy skill root not found: $LegacyRoot" }

$totalEntryLines = 0
foreach ($skill in $inventorySkills) { $totalEntryLines += [int]$skill['lines'] }
$inventory = [ordered]@{
    schemaVersion = 1; skillsRoot = $SkillsRoot; skillCount = $inventorySkills.Count
    totalEntryLines = $totalEntryLines
    skills = @($inventorySkills | ForEach-Object { $_ }); duplicateGroups = $duplicateGroups; drift = $drift
    errors = @($errors | ForEach-Object { $_ }); warnings = @($warnings | ForEach-Object { $_ })
}
$json = $inventory | ConvertTo-Json -Depth 8
if ($InventoryPath) {
    $absoluteInventoryPath = if ([IO.Path]::IsPathRooted($InventoryPath)) { $InventoryPath } else { Join-Path $repoRoot $InventoryPath }
    $absoluteInventoryPath = [IO.Path]::GetFullPath($absoluteInventoryPath)
    $reportsPrefix = $reportsRoot.TrimEnd('\') + '\'
    if (-not $absoluteInventoryPath.StartsWith($reportsPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "InventoryPath must be beneath: $reportsRoot"
    }
    if ((Test-Path -LiteralPath $absoluteInventoryPath -PathType Leaf) -and -not $Force) {
        throw "Inventory already exists; pass -Force to replace it: $absoluteInventoryPath"
    }
    $parent = Split-Path $absoluteInventoryPath -Parent
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
    [IO.File]::WriteAllText($absoluteInventoryPath, $json + [Environment]::NewLine, (New-Object Text.UTF8Encoding($false)))
}

Write-Host "Skill inventory: $($inventory.skillCount) skills, $($inventory.totalEntryLines) SKILL.md lines"
Write-Host "Validation: $($errors.Count) error(s), $($warnings.Count) warning(s)"
Write-Host "Duplicates: $($duplicateGroups.Count) group(s)"
Write-Host "Drift: agents-only=$($drift.onlyInAgents.Count), claude-only=$($drift.onlyInClaude.Count), changed=$($drift.changed.Count)"
foreach ($issue in $errors) { $where = if ($issue.file) { "$($issue.skill)/$($issue.file)" } else { $issue.skill }; Write-Host "ERROR [$($issue.code)] ${where}: $($issue.message)" }
foreach ($issue in $warnings) { $where = if ($issue.file) { "$($issue.skill)/$($issue.file)" } else { $issue.skill }; Write-Host "WARN  [$($issue.code)] ${where}: $($issue.message)" }
if ($InventoryPath) { Write-Host "Inventory written: $absoluteInventoryPath" }
if ($errors.Count -gt 0 -or ($Strict -and $warnings.Count -gt 0)) { exit 1 }
exit 0
