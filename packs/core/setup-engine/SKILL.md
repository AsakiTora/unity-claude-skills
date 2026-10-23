---
name: setup-engine
description: "Pins the project's Unity version and configures it: Technology Stack in CLAUDE.md, .claude/docs/technical-preferences.md (naming, input/platform, testing, specialist routing) and docs/engine-reference/unity/VERSION.md, each written only after separate approval; also `refresh` and `upgrade <old> <new>` modes. Use when setting up or changing the Unity version, after /game-concept or when the engine shows as not configured. Not for installing the Editor or creating a project, use unity:unity-cli or unity:new-unity-project."
---

# Setup Engine

Configure Unity for the project without guessing versions or silently changing files. This library supports Unity only.

## Route

- `unity [version]`: configure Unity; verify the latest stable official release when version is omitted.
- No arguments: read the Editor version from `ProjectSettings/ProjectVersion.txt` when present, otherwise ask which Unity version to pin.
- `refresh`: read Refresh in [versioning-and-upgrade.md](references/versioning-and-upgrade.md).
- `upgrade <new>`: exactly one version token after `upgrade`; read the old version from the pinned `VERSION.md`.
- `upgrade <old> <new>`: exactly two version tokens after `upgrade`; use the first as the old version and the second as the new version.

Do not infer omitted positions or reinterpret extra tokens. Reject `upgrade` with zero or more than two version tokens, or any version expression that cannot be assigned unambiguously to the forms above. Read Upgrade in [versioning-and-upgrade.md](references/versioning-and-upgrade.md) and follow it exactly.

Read the Unity details in [unity.md](references/unity.md).

## Setup workflow

1. Establish engine/version from explicit input or project evidence. Otherwise verify the stable release from official sources and ask the user to confirm. Never guess.
2. Read `CLAUDE.md`, prepare exact Technology Stack values, show the proposal, and obtain approval before editing.
3. If `.claude/docs/technical-preferences.md` exists, read it and prepare a narrow update. If absent, prepare the full proposed primary file and state that it will be created. Include engine/language, naming, input/platform, testing, and specialist routing. Ask whether to set performance defaults or leave them unconfigured. Leave Forbidden Patterns and Allowed Libraries unconfigured; never add speculative dependencies.
4. Present the exact preferences content or diff and obtain separate approval immediately before creating or updating `.claude/docs/technical-preferences.md`. A setup approval or `CLAUDE.md` approval does not authorize this file.
5. Read the versioning reference and classify risk. Before every creation or update of `VERSION.md`, show the exact proposed content or diff and obtain a fresh approval dedicated only to that write, including for LOW risk. Place the approval immediately before the write; if the proposal changes, show it again and re-approve it. For MEDIUM/HIGH, use official sources and separately obtain approval for any additional reference files.
6. Obtain separate approval before changing the `CLAUDE.md` Engine Version Reference import or specialist Version Awareness instructions.
7. Report the final state.

Approval for one file does not authorize another. Preserve unrelated content. Ask before replacing references for another engine.

## Input/platform defaults

| Platform | Gamepad | Touch |
|---|---|---|
| PC | Partial (recommended) | None |
| Console | Full | None |
| Mobile | None | Full |
| PC + Console | Full | None |
| PC + Mobile | Partial | Full |
| Web | Partial | Partial |

Use Gamepad for action/RPG/platformer on console, Keyboard/Mouse for strategy/point-and-click/RTS, and Touch for mobile. Ask for cross-platform projects. Show derived values for confirmation and record accessibility-relevant notes.

## Version wiring

References live under `docs/engine-reference/<engine>/`; MEDIUM/HIGH-risk documents include `Last verified: [date]`. Create module references only for meaningful changes. After separate approval, import `@docs/engine-reference/<engine>/VERSION.md` under `## Engine Version Reference` in `CLAUDE.md`.

`CLAUDE.md` and `.claude/` are the only control plane. If `.claude/docs/technical-preferences.md` is absent, create it through step 4. Ignore `AGENTS.md`, `.agents/`, `.cursor/` and `.gemini/` unless the user explicitly asks to migrate content from them; then propose the `.claude/` equivalent without carrying obsolete tool/model metadata forward, and obtain separate approval for each write.

Version Awareness tells specialists to read `VERSION.md`, check deprecations/breaking changes, and verify uncertain APIs against official current documentation.

## Completion

Use this deterministic summary, then only relevant follow-ups (`VERSION.md`, `/map-systems`, `/design-system`, `/prototype`, `/game-concept`, or `/sprint-plan new`):

```text
Engine Setup Complete
Engine: [name] [version]
Language: [language]
Knowledge Risk: [LOW/MEDIUM/HIGH]
Reference Docs: [created/updated/skipped]
CLAUDE.md: [updated/unchanged]
Tech Prefs: [created/updated/unchanged]
Agent Config: [verified/updated/unchanged]
```

Use `COMPLETE` only after requested and approved work is finished.

## Guardrails

- Never guess versions, APIs, licensing, platform support, or migration facts.
- Prefer official engine documentation for current facts.
- If search results are ambiguous, show the conflict and let the user decide.
- Never overwrite reference docs without approval; update narrowly.
- Never create or update `VERSION.md` without a fresh, separate, immediately preceding approval for the exact proposed content or diff; LOW risk is not exempt, prior approval does not carry over, and a revised proposal requires re-approval.
- Show proposed configuration edits before writing.
- Do not edit source in upgrade mode; migration is separate work.
- Do not add dependencies not actively being integrated.
