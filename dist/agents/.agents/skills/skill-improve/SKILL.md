---
name: skill-improve
description: "Improves one existing skill under .agents/skills through a baseline-validate, narrow-fix, retest loop using the skill-test validator, preserving its inputs, outputs and invocation name, then reports before/after line counts and validator results. Use when the user asks to fix, tighten or shorten a specific project skill, e.g. /skill-improve tech-debt. Not for writing a new skill, use superpowers:writing-skills; not for validating the whole tree only, use /skill-test."
argument-hint: "[skill-name]"
user-invocable: true
---

# Skill Improve

Improve one existing skill without broadening its purpose. Skills live in
`.agents/skills`.

---

## Select and Baseline

Read the skill name from the first argument. If missing, output usage and stop:

```
Usage: /skill-improve [skill-name]
Example: /skill-improve tech-debt
```

Verify `.agents/skills/[name]/SKILL.md` exists. If not, stop with:
"Skill '[name]' not found."

---

Read the full entrypoint and the supporting resources required by its routing.
Identify callers before removing, renaming, or relocating resources.

Run the normal validator from the repository root and record its exit code,
errors, warnings, duplicate groups, drift, and the target entrypoint line count:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .agents/skills/skill-test/scripts/Test-SkillTree.ps1
```

The validator has no legacy `static`, `category`, `spec`, or `audit` modes.

---

## Diagnose and Change

Base changes on an observed problem: validation output, duplicated guidance,
broken routing, excessive context loading, or a realistic request the skill
handles poorly. Preserve authorization boundaries, Unity architecture rules,
inputs, outputs, and established invocation names.

Prefer a narrow correction. Move substantial conditional procedures or schemas
to linked references only when progressive disclosure reduces unnecessary
context. Do not create placeholders or wrappers without a concrete caller.

Show the proposed behavioral change before writing when the user requested
review rather than implementation. Otherwise, a request to improve the skill
authorizes scoped edits. Never revert unrelated work with Git commands.

---

## Retest

After editing:

1. Mirror the changed skill folder exactly into `.agents/skills/[name]/`, unless
   the task explicitly excludes compatibility sync.
2. Run the normal validator again.
3. Exercise at least one realistic request for the changed behavior. Add a
   boundary or failure-path case when the workflow is risky or multi-mode.
4. Run deterministic scripts or tests owned by the skill.
5. Run `git diff --check` and inspect the scoped diff for unrelated changes.

Use strict validation only when the whole tree is expected to have no warnings:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .agents/skills/skill-test/scripts/Test-SkillTree.ps1 -Strict
```

If results regress, correct the change or restore only the exact content saved
for this edit. Do not use destructive repository-wide restore commands.

---

## Report

Report before/after line counts, validator exit codes and issue counts, realistic
checks performed, compatibility drift, and any remaining gap. Keep the change
only when it improves the observed issue without introducing a regression.
