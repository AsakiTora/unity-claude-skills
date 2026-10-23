# Architecture Review Rubric

Read only the sections required by the selected review mode.

## Coverage and traceability

Extract technical requirements from every in-scope GDD. Relevant categories are data structures and ownership, performance constraints, Unity capabilities and lifecycle, cross-system communication, persistence, threading/timing, and platform/input support.

For each requirement, inspect the ADR's requirement references and decision text:

- `Covered`: an ADR explicitly and completely addresses it.
- `Partial`: an ADR addresses only part of it or evidence is ambiguous.
- `Gap`: no ADR addresses it.

Record the requirement ID, source GDD, system, requirement, ADR evidence, and status. Count totals. Explicit evidence outranks semantic similarity.

## GDD → ADR → Story → Test linkage

In `rtm` mode, or `full` when stories exist:

1. Scan `production/epics/**/*.md`, excluding epic index files. Extract TR IDs, story path/title/status, and declared test evidence.
2. Discover test assemblies by scanning `.asmdef` files for Unity test-assembly markers such as `optionalUnityReferences: ["TestAssemblies"]`, `overrideReferences` plus test-framework references, or equivalent project conventions. Index tests from each matching assembly directory, including conventional `Assets/**/Tests/**` EditMode and PlayMode locations and arbitrary asmdef-backed locations. Include a root `tests/` tree when present, but never require it or use it as the exclusive source.
3. Resolve each story's declared test evidence against that discovered index and verify the file exists. Record its test assembly and EditMode/PlayMode classification when determinable; do not classify an ordinary runtime/editor assembly as a test assembly merely because its path contains `Tests`.
4. Classify each chain:
   - `COVERED`: ADR, story, and existing test evidence are present.
   - `MISSING`: story names a test that does not exist.
   - `NONE`: story intentionally has no automated test, with rationale such as visual/feel work.
   - `NO STORY`: ADR exists but no story references the requirement.
   - `NO ADR`: architectural coverage is missing.

Do not claim a test passes unless actual execution evidence is available; file existence proves linkage, not success.

## Cross-ADR consistency

Compare ADRs for competing ownership, incompatible integration contracts, over-allocated frame budgets, dependency cycles, incompatible communication patterns, contradictory lifecycle/persistence/threading authority, and violations of the Unity boundaries in `AGENTS.md`.

For every conflict, cite both ADRs, classify the type, state the conflicting claims, explain impact, and give concrete resolution options. Collect `Depends On` relationships, flag missing or non-accepted prerequisites, detect direct and transitive cycles, and topologically order valid dependencies by Foundation, Core, then Feature/Presentation.

## Unity compatibility

Use the pinned project Unity version and relevant `docs/engine-reference/unity/` material when available. Verify version agreement; package, API, render-pipeline, physics, input, serialization, and lifecycle support; deprecated/changed APIs; component coupling; ScriptableObject ownership; MonoBehaviour lifecycle; async/main-thread constraints; scene loading; and domain-reload assumptions.

If project references are absent, flag unverifiable claims instead of using memory as authoritative evidence. A second opinion may be requested through available collaboration mechanisms, but the review must remain valid without one.

## Architecture document coverage

When `docs/architecture/architecture.md` exists, verify that every indexed system has a layer, data flows cover GDD communication, API boundaries support integration requirements, architecture is not orphaned from design intent, and the GameManager/GameController/UIController plus independent-manager boundaries match `AGENTS.md`.

## Design revision feedback

For every high-risk Unity finding, check whether a GDD assumes contradicted behavior. Record the GDD, assumption, verified reality and evidence, and recommended action. Before proposing a systems-index update, show current and proposed rows side by side. The exact proposed status is `Needs Revision`.
