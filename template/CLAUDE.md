# Claude Code Game Studios -- Unity Project

Indie Unity game development with Claude Code subagents (`.claude/agents/`).
Each agent owns a specific domain, enforcing separation of concerns and quality.

## Technology Stack

- **Engine**: Unity 6 (exact version pinned by `/setup-engine`)
- **Language**: C#
- **Version Control**: Git with trunk-based development
- **Build System**: Unity Editor / Unity Build Pipeline
- **Asset Pipeline**: Unity AssetDatabase / Addressables

## Project Structure

@.claude/docs/directory-structure.md

## Engine Version Reference

@docs/engine-reference/unity/VERSION.md

## Technical Preferences

@.claude/docs/technical-preferences.md

## Unity Development Guide

@.claude/docs/unity-dev-guide.md

## Unity Workflow Rules

- **`.meta` files**: every asset move, rename or delete carries its `.meta` file.
  Never hand-write or regenerate GUIDs; let the Editor create `.meta` files.
  After moving, renaming or deleting files outside the Editor, run `/unity-project-check`.
- **Scenes and prefabs**: change them through the Unity Editor (`unity:unity-cli`
  or the Unity MCP tools), not by editing the YAML directly.
- **No git worktrees**: a new worktree forces a full `Library/` reimport and two
  Editors cannot open one project. Work on a branch in this checkout instead.
- **Compile check** (Editor closed): `"<Unity.exe>" -batchmode -quit -projectPath . -logFile -`
  then look for `error CS` in the output. With the Editor open, read the Console.
- **Tests**: prefer EditMode tests; add PlayMode tests only when a scene or frame
  loop is required.
  `"<Unity.exe>" -batchmode -projectPath . -runTests -testPlatform EditMode -testResults TestResults.xml -logFile -`
  (`-runTests` exits by itself; do not add `-quit`).
- `<Unity.exe>` is the Editor matching the pinned version, normally
  `C:\Program Files\Unity\Hub\Editor\<version>\Editor\Unity.exe`.

## Coordination Rules

@.claude/docs/coordination-rules.md

## Collaboration Protocol

**User-driven collaboration, not autonomous execution.**
Every task follows: **Question -> Options -> Decision -> Draft -> Approval**

- Agents MUST ask "May I write this to [filepath]?" before using Write/Edit tools
- Agents MUST show drafts or summaries before requesting approval
- Multi-file changes require explicit approval for the full changeset
- No commits without user instruction

> **First session?** If the project has no engine configured and no game concept,
> run `/start` to begin the guided onboarding flow, then `/setup-engine`.

## Coding Standards

@.claude/docs/coding-standards.md

## Context Management

@.claude/docs/context-management.md
