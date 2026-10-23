---
name: skill-test
description: "Runs the deterministic PowerShell validator Test-SkillTree.ps1 over the .claude/skills tree: frontmatter syntax, folder/name match, broken local links and slash-command references, duplicate content, line counts and compatibility drift, optionally writing a JSON inventory or failing on warnings with -Strict. Use when the user wants to validate, lint or inventory the skills, or after editing skills. Not for improving one skill's behavior, use /skill-improve."
argument-hint: "[-InventoryPath <path>] [-Strict]"
user-invocable: true
---

# Skill Test

Use this skill when auditing, shortening, or consolidating the Unity project’s
skills under `.claude/skills`.

The validator is
`.claude/skills/skill-test/scripts/Test-SkillTree.ps1`. It has no external
dependencies and does not modify the skill tree unless an inventory output is
explicitly requested.

## Validate

Run from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/skill-test/scripts/Test-SkillTree.ps1
```

The command checks a deliberately limited frontmatter syntax, folder/name
agreement, local Markdown links and explicit cross-skill slash-command
references across every non-generated Markdown file owned by a skill, duplicate
content, entrypoint line counts and hashes, and compatibility drift. It does not
claim to be a complete YAML parser.

Structural failures return exit code 1. Duplicate content and compatibility
drift are warnings during incremental cleanup.

## Write an Inventory

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/skill-test/scripts/Test-SkillTree.ps1 `
  -InventoryPath .claude/skills/skill-test/reports/inventory.json
```

The JSON output contains the deterministic inventory, issues, duplicate groups,
and drift details. Do not commit generated reports unless the task explicitly
requires a versioned baseline.

## Strict Gate

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/skill-test/scripts/Test-SkillTree.ps1 -Strict
```

Strict mode also returns exit code 1 for warnings. Use it only when duplicate
content and intentional compatibility differences have been resolved.

## Interpretation

Fix structural errors before editing skill behavior. Review duplicate groups
manually and preserve a clear owner for shared guidance. A missing skill
reference should be replaced with the current command or supported by an
intentional compatibility wrapper.

Fields such as `argument-hint`, `user-invocable`, `allowed-tools`, and `model`
are workflow-specific and are not mandatory across the complete tree.

The former `spec` and `category` modes are unavailable because their external
catalog and rubric are not present. Do not report them as passing.

## Completion Report

Report the command and exit code, skill and line counts, error and warning
counts, duplicate groups, drift counts, and any remaining behavioral-test gap.
