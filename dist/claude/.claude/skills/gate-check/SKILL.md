---
name: gate-check
description: "Evidence-based PASS, CONCERNS or FAIL verdict on whether the Unity project may advance into a phase (systems-design, technical-setup, pre-production, production, polish, release), checking required artifacts, compile state, tests and traceability; never fixes gaps and asks before writing the report or production/stage.txt. Use at pipeline phase boundaries, e.g. after the systems index, architecture or epics. To only detect the current stage use project-stage-detect."
argument-hint: "[systems-design|technical-setup|pre-production|production|polish|release] [--review full|lean|solo]"
user-invocable: true
---

# Unity Phase Gate Check

Assess readiness to advance; do not repair the project to manufacture a pass. This is distinct from `project-stage-detect`, which only identifies the current stage.

## Resolve the gate

Stages are Concept, Systems Design, Technical Setup, Pre-Production, Production, Polish, and Release.

- If a target is supplied, validate the transition into that phase.
- Otherwise detect the current stage using `production/stage.txt` and the artifact heuristics used by `project-stage-detect`, then obtain user confirmation before continuing.
- Resolve review mode from `--review`, then `production/review-mode.txt`, otherwise `lean`.
- `solo` uses repository evidence only. `lean` and `full` may use the project's available director-review mechanism when it exists; absence of that mechanism is not itself a gate failure.

Read [references/unity-gate-rubrics.md](references/unity-gate-rubrics.md) for the selected transition only. Do not load or evaluate unrelated gates.

## Evidence workflow

1. Read `CLAUDE.md` and the `.claude/` docs it imports.
2. Read `docs/consistency-failures.md` when present and increase scrutiny for unresolved entries relevant to the target phase.
3. Verify every required artifact exists and contains substantive, non-placeholder content. Record a path and concise observation for each result.
4. Verify quality requirements from source evidence. Never convert an unknown into a pass; label it `MANUAL CHECK NEEDED` and ask only when its answer could change the verdict.
5. For Unity implementation gates, inspect the real project layout rather than assuming generic `src/` or `tests/` folders:
   - `ProjectSettings/ProjectVersion.txt`, `Packages/manifest.json`, and relevant project settings;
   - runtime code under `Assets/`, assembly definitions, scenes, prefabs, and addressable/resource configuration as applicable;
   - EditMode and PlayMode tests in the project's actual test assemblies;
   - Unity compilation status, test results, build reports, profiler evidence, and target-platform configuration.
6. Use the Unity MCP tools (`read_console`, `run_tests`, `refresh_unity`; see the Unity Development Guide) when available, otherwise the batchmode commands in `CLAUDE.md`. If the gate observes a Unity compilation failure:
   - record that evidence and lock the current gate verdict to `FAIL`;
   - complete the mandatory `CLAUDE.md` self-healing loop as a separate workspace-maintenance action;
   - do not replace the failed observation with repaired-state evidence or revise the current verdict;
   - require a fresh user-requested gate run to assess the repaired revision.
7. Cross-check design requirements, ADRs, control manifest, epics/stories, implementation, tests, and QA evidence where the selected gate requires traceability.
8. Draft a verdict, then challenge it with five attempts to disprove it. At least two challenges must re-read a concrete artifact or rerun a concrete check. Revise the verdict when evidence warrants it.

## Blocking rules

- `FAIL`: any required artifact is missing or empty; Unity has unresolved compile errors; required tests/builds fail; an explicit rubric blocker is present; or an available director assessment returns NOT READY.
- `CONCERNS`: all hard requirements pass, but recommendations, manual checks, or non-blocking readiness risks remain; or an available director assessment returns CONCERNS.
- `PASS`: every required item and quality check is supported by evidence, with no unresolved manual check or blocker.

The verdict is advisory. A user may explicitly accept documented risk and advance, but the report must retain the original evidence and recommended verdict.

## Output and mutation boundaries

Read [references/report-and-routing.md](references/report-and-routing.md) when composing the report or suggesting remediation.

- Present the checklist, evidence, blockers, recommendations, verdict, and chain-of-verification result.
- Do not create missing artifacts, change code, rerun the gate automatically, or delegate fixes as part of this skill. The only exception is the mandatory compile self-heal above; it remains separate from the current gate assessment and cannot turn its verdict into PASS or CONCERNS.
- Ask before writing a report to `production/gate-checks/`.
- A PASS does not authorize a stage change. Ask separately before writing the target stage to `production/stage.txt`.
- Preserve the file's established newline convention when updating the stage.
- After the assessment, route only to the smallest relevant follow-up skill(s). Do not start them without a separate user request.
