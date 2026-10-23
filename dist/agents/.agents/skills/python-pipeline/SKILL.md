---
name: python-pipeline
description: "Pick Python libraries for Unity editor/tools work: sprite batching, audio convert, Excel/CSV balance data, CLI under tools/, HTTP, OpenCV asset QA. Use when writing Python next to Unity, asking which package to use, or scaffolding tools/python. Reads docs/reference/awesome-python-unity-pipeline.md."
argument-hint: "[image|audio|data|cli|http|vision|ml] [task]"
---

# Python pipeline (Unity)

Recommend and scaffold **Python tools beside Unity**, using the shortlist in `docs/reference/awesome-python-unity-pipeline.md`. Gameplay stays C# in Unity.

## Phase 1: Classify the job

Map the request to one extra in `tools/python/pyproject.toml`:

| Extra | Jobs |
|---|---|
| `image` | sprite resize, format convert, atlas prep |
| `audio` | cut/convert SFX/BGM, read tags |
| `data` | Excel/CSV/JSON for balance, loot, localization tables |
| `cli` | `tools/` command-line entrypoints |
| `http` | download, CDN, REST |
| `vision` | OpenCV split sheets, template match (editor only) |
| `ml` | train/export offline; never as Unity runtime |

If the job is "write a game in Python", stop and say this repo is Unity. Point at the shortlist's out-of-scope engines.

Done when one extra (or a short list) is named.

## Phase 2: Read the shortlist

Read `docs/reference/awesome-python-unity-pipeline.md`. Pick packages **from that file** for the extra(s) in Phase 1.

If the shortlist has no fit, then read the matching section in `docs/reference/awesome-python.md` and say it is an extension beyond the default extras.

Prefer already-listed **Default extra** packages over heavy optional ones (rembg, librosa, ultralytics, pytorch).

Done when every recommended package is named with the Unity use (one line each).

## Phase 3: Environment

Python tooling lives in `tools/python/`.

- If `tools/python/pyproject.toml` is missing, say so and offer to recreate it.
- Install only the extras in play: `pip install -e ".[image]"` (from `tools/python`, venv `.venv`).
- Do not pip-install PyTorch, TensorFlow, or YOLO unless the user asked for that extra.

New scripts go under `tools/python/` (or a subfolder named for the job). Use **typer** for CLIs. Ask "May I write this to [path]?" before creating files.

Done when the user has a concrete install command and, if they approved, a script path.

## Handoff

- Unity C# / GDD / stories → studio skills (`/dev-story`, `/design-system`).
- Hard library facts (API, version) → `/research` against official docs, not this shortlist.
