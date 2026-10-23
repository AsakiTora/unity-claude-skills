---
name: unity-project-check
description: "Runs a read-only Python check of the Unity project for .meta and GUID mistakes made outside the Editor: duplicate or malformed GUIDs, assets moved or renamed without their .meta, leftover .meta files, missing script references in scenes/prefabs/assets, and MonoBehaviour/ScriptableObject class names that differ from the file name. Use after creating, moving, renaming or deleting files under Assets/ from the shell or an agent, before committing such changes, or when Unity shows Missing Script. Not for asset naming or size budgets, use /asset-audit."
argument-hint: "[project-dir] [--strict]"
user-invocable: true
allowed-tools: Read, Bash
---

# Unity Project Check

Unity links assets by the GUID in each `.meta` file. Edits made outside the Editor
(agent file moves, `git mv`, shell renames) break those links silently until the next
import. This skill runs `scripts/check_unity_project.py` to catch that before Unity does.
The script only reads files; it never writes, and it does not replace opening the
project in Unity.

## Run

From the project root (the folder holding `Assets/` and `ProjectSettings/`):

```bash
python -I .agents/skills/unity-project-check/scripts/check_unity_project.py . --max-issues 200
```

- `--json` prints one JSON object (`error_count`, `warning_count`, `issues[]` with
  `code`, `file`, `line`, `message`, `fix`) — use it when you need to filter results.
- `--strict` also fails on warnings (a new file's missing `.meta` never counts).
- Exit code: `0` no errors, `1` errors (or warnings with `--strict`), `2` not a Unity
  project / usage problem.
- Needs Python 3.10+ and nothing else. A large project (~15k files) takes under a minute.

## Read the result

**Errors — fix before committing:**

| Code | Meaning | Fix |
|---|---|---|
| `duplicate-guid` | Two `.meta` files share a GUID (usually a copied `.meta`) | Delete the copied `.meta` so Unity issues a new GUID — only for the copy, never the original |
| `moved-without-meta` | An asset moved or was renamed but its `.meta` stayed behind | Move the old `.meta` next to the asset and rename it `<file>.meta` |
| `malformed-meta` | A `.meta` has no valid 32-hex `guid:` line | Restore it from git; do not invent a GUID |
| `missing-script` | A scene/prefab/asset references a script GUID that no `.meta` has | Find the script that lost its `.meta` (often `moved-without-meta`) and restore it |

**Warnings — review:**

- `missing-meta` — normal for a brand-new file or folder; Unity creates it on import. If the
  file was moved, it is really a `moved-without-meta`.
- `orphan-meta` — the asset is gone; delete the `.meta` if the deletion was intended.
- `meta-name-case` — `.meta` name differs only in case; rename it to match exactly.
- `class-name-mismatch` — a `MonoBehaviour`/`ScriptableObject` class name differs from its
  file name, so Unity cannot attach it. Rename the file (and its `.meta`) or the class.
- `missing-script` is reported as a warning instead of an error when packages could not be
  read (e.g. `Library/PackageCache` missing); re-run after Unity has resolved packages.

## Rules

- Never "fix" by generating GUIDs or rewriting `.meta` files by hand; restore from git or
  move the existing `.meta`.
- Third-party folders (`Assets/Plugins/`, vendor SDKs) are reported too; do not edit them —
  report the finding to the user instead.
- Report the summary (files checked, errors, warnings) and each error with its fix. Re-run
  until there are 0 errors.

## Source

Script from [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills)
(`skills/unity/unity-csharp-scripting/scripts/check_unity_project.py`), unmodified,
Apache License 2.0 — see `LICENSE` and `NOTICE` in this folder.
