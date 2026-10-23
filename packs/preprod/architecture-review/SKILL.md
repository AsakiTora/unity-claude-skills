---
name: architecture-review
description: Review Unity architecture against GDD requirements, ADR consistency, project boundaries, and the pinned Unity version. Use for coverage, conflict, engine, single-GDD, or end-to-end GDD-to-test traceability reviews.
argument-hint: "[full | coverage | consistency | engine | single-gdd path/to/gdd.md | rtm]"
user-invocable: true
---

# Architecture Review

Review architecture as an advisory quality gate between Technical Setup and Pre-Production. Findings must be evidence-based; never change architecture or project documents without explicit approval.

## Modes

- No argument or `full`: coverage, consistency, Unity compatibility, architecture document coverage; include story/test linkage when stories exist.
- `coverage`: GDD technical requirements and ADR coverage only.
- `consistency`: cross-ADR conflicts, dependency order, and Unity boundary violations only.
- `engine`: Unity compatibility only; GDDs are needed only when a finding may invalidate a design assumption.
- `single-gdd <path>`: review one GDD and only relevant ADRs.
- `rtm`: build the complete GDD → ADR → Story → Test matrix and propose `docs/architecture/requirements-traceability.md`.

Read [references/review-rubric.md](references/review-rubric.md) for the selected checks. Read [references/report-and-traceability.md](references/report-and-traceability.md) before presenting or writing results; for `rtm`, read its RTM section too.

## Inputs and scope

Start with a summary scan, then fully read only material required by the mode:

- GDDs and `design/gdd/systems-index.md` for coverage/full; only the target and related ADRs for `single-gdd`.
- ADRs and `docs/architecture/architecture.md` when present.
- `docs/architecture/tr-registry.yaml` before assigning requirement IDs.
- The pinned Unity version and relevant files under `docs/engine-reference/unity/` for engine/full.
- `AGENTS.md` and relevant `.agents/` project guidance. Treat `.agents` as primary; use legacy locations only when an existing project file explicitly depends on them.
- `docs/consistency-failures.md` when present; surface recurring in-scope patterns.
- Stories under `production/epics/` for `rtm` or full reviews with stories. Discover Unity tests from test `.asmdef` files and their assembly folders, including conventional `Assets/**/Tests/**` EditMode/PlayMode layouts; treat a root `tests/` tree as optional legacy evidence.

Report the number of GDDs and ADRs reviewed and the pinned Unity version. If required sources are absent, distinguish “not documented” from “reviewed and compliant.”

## Stable technical requirements

Extract requirements that imply architectural decisions: data ownership/schema, performance budgets, Unity capability or lifecycle constraints, cross-system communication, persistence, threading/timing, and platform/input requirements.

Reuse a registry ID when the same system and intent match. Assign the next `TR-<system>-NNN` only for a genuinely new requirement. Skip deprecated entries. Never renumber or delete IDs. If matching is ambiguous, ask whether the requirement is the same or new before proceeding. Registry changes require approval.

Map each requirement to explicit ADR evidence and label it `Covered`, `Partial`, or `Gap`. Do not infer coverage merely from similar terminology. In RTM mode, also verify story references and stated test paths on disk.

## Unity-first review invariants

Apply the detailed rubric, including these project-critical rules:

- Dependencies flow from high-level orchestration to lower-level modules; lower-level modules must not reach upward through singletons, `Find*`, service locators, hidden static state, or another component's serialized internals.
- `GameManager` owns only overall lifecycle/state and dispatches contracts; `GameController` coordinates scene gameplay controllers; `UIController` coordinates UI flow.
- `GameManager` must not retain or call concrete gameplay/UI controllers. `AudioManager`, `ResourceManager`, `DataManager`, and `GestureManager` remain peers/outside that hierarchy.
- Views render prepared data and emit user intent. Gameplay intent flows through the coordinator boundary; UI does not mutate domain state or poll controllers without measured justification.
- Subscriptions are symmetric at appropriate Unity lifecycle boundaries. Standalone libraries explicitly dispose subscriptions, remain independent of AA framework classes, and synchronize shared static state if worker-thread access is possible.

Treat an unsupported or violated invariant as a concrete finding with file/ADR evidence and impact, not as a stylistic preference.

## Review flow

1. Build the requirements baseline and stable ID map when the mode includes coverage.
2. Build the coverage matrix; add story/test linkage for `rtm`, and for `full` whenever stories exist.
3. Detect ADR conflicts, unresolved dependencies, cycles, and produce a topological implementation order.
4. Check pinned Unity-version consistency, deprecated or changed APIs, lifecycle assumptions, and Unity-specific anti-patterns using available project references and direct Unity workspace tools when relevant.
5. Check whether engine findings invalidate GDD assumptions and flag affected system-index rows as proposed `Needs Revision` changes.
6. Check `architecture.md` for missing systems, unsupported data flows/API boundaries, and orphaned architecture.
7. Present evidence, matrix, gaps, conflicts, and verdict before proposing writes.

If evidence is incomplete, produce a partial report and state the unresolved scope. Do not invent a specialist result or rely on unavailable runtime tool/agent names.

## Verdicts

- `PASS`: all in-scope requirements are covered, no blocking conflict or dependency cycle exists, and Unity assumptions match the pinned version.
- `CONCERNS`: partial coverage or non-blocking gaps/issues exist.
- `FAIL`: a Foundation/Core requirement is uncovered, a blocking ADR conflict/cycle exists, or a critical Unity incompatibility/boundary violation invalidates the design.

The verdict is advisory. Identify blocking issues only for `FAIL`, and prioritize missing ADRs Foundation → Core → Feature/Presentation.

## Approval and writes

Show the complete proposed content or diff first, list every target, then request one grouped approval. Respect partial approval. Potential outputs are:

- `docs/architecture/architecture-review-<date>.md`
- `docs/architecture/traceability-index.md`
- `docs/architecture/tr-registry.yaml`
- `docs/architecture/requirements-traceability.md` (`rtm`)
- `design/gdd/systems-index.md` (`Needs Revision` rows only)
- existing `docs/consistency-failures.md` (conflicts only; never create it)
- `production/session-state/active.md` after approved report writes

Append new registry IDs; confirm before deprecating missing requirements. Never silently revise ADRs or GDDs. Session-state updates summarize approved outputs only.

## Handoff

Give the top three immediate actions and check pre-gate evidence: Unity EditMode/PlayMode test assemblies discovered from `.asmdef` files and project layout, test CI configuration, `design/accessibility-requirements.md`, and `design/ux/interaction-patterns.md`. Do not recommend the pre-production gate while required items or blocking gaps remain. Recommend rerunning this review after new ADRs are accepted.
