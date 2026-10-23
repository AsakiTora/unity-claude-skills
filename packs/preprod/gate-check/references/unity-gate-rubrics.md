# Unity gate rubrics

Read only the section for the transition being assessed. Items labelled **recommended** are non-blocking unless evidence shows that their absence invalidates another hard requirement.

## Concept to Systems Design

Required:

- `design/gdd/game-concept.md` contains the core loop, target audience, and a Visual Identity Anchor with one visual rule and at least two supporting principles; game pillars are defined there or in `design/gdd/game-pillars.md`.
- A design review exists and does not conclude `MAJOR REVISION NEEDED`.

Recommended: a concept prototype under `prototypes/` with a substantive report and `PROCEED` verdict.

## Systems Design to Technical Setup

Required:

- `design/gdd/systems-index.md` enumerates all MVP systems, their priority, and dependencies.
- Every MVP GDD exists, contains the required design sections, and has no unresolved major-revision verdict.
- A substantive `design/gdd/gdd-cross-review-*.md` exists; its verdict is not FAIL and all blocking cross-GDD inconsistencies are resolved or explicitly accepted.
- Dependencies are bidirectionally consistent and older GDDs do not retain stale references.

## Technical Setup to Pre-Production

Required:

- Unity version is pinned in `ProjectSettings/ProjectVersion.txt`; `Packages/manifest.json` is coherent; target platforms and render/input choices are documented.
- Technical preferences, naming conventions, and measurable performance budgets are documented under the project's current `.agents/` or `docs/` structure.
- Current Unity reference/version-risk documentation exists under `docs/engine-reference/`, including known deprecated APIs and high-risk domains where applicable.
- `design/art/art-bible.md` contains at least its visual-identity foundation.
- `docs/architecture/architecture.md` and `docs/architecture/requirements-traceability.md` exist.
- An architecture-review report covers the current gate scope, targets the Unity version pinned by `ProjectSettings/ProjectVersion.txt`, has a non-FAIL verdict, and reports zero unresolved Foundation blockers or traceability gaps. Reject a stale report when relevant ADRs, Foundation requirements, packages, or the pinned Unity version changed after it was produced; rerun `architecture-review` for current evidence.
- At least three Foundation ADRs cover scene/lifecycle, event or communication architecture, and persistence; every ADR records Unity compatibility/version, addressed GDD requirements, and dependency status.
- The ADR dependency graph is acyclic. Any cycle is a hard FAIL.
- Foundation traceability has zero gaps; no ADR relies on a known deprecated API; all ADRs agree on the Unity version.
- Unity test infrastructure is demonstrably functional: at least one test assembly and example EditMode or PlayMode test exists, available test evidence is passing, and a CI test workflow (or documented equivalent) exists.
- `design/accessibility-requirements.md` defines a tier, `design/ux/interaction-patterns.md` exists, and at least one key-screen UX spec has started.

## Pre-Production to Production

Required:

- First sprint plan exists in `production/sprints/`; MVP GDDs are complete.
- Art bible is complete and records sign-off; key-screen UX specs (main menu, gameplay HUD when applicable, pause) exist and have accepted reviews.
- Master architecture exists; at least three Foundation ADRs exist; every Foundation/Core ADR is `Accepted`, version-stamped, and declares dependencies.
- `docs/architecture/control-manifest.md` exists.
- Foundation and Core epics exist under `production/epics/`; sprint items reference real story files with GDD and ADR traceability.
- Foundation/Core architecture has no unresolved blocking question.

Recommended, producing CONCERNS when absent: entity inventory, a playable vertical slice, and at least one documented playtest report.

When a vertical slice exists, it becomes blocking evidence: it must demonstrate a complete start-to-challenge-to-resolution loop, be playable by a human without developer guidance, communicate its objective within two minutes, contain no critical fun-blocker, and have evidence that the core fantasy/mechanic works. A built but broken or demonstrably unfun slice is FAIL; an intentionally skipped slice is CONCERNS.

## Production to Polish

Required:

- Runtime code and assets are organized under `Assets/` with appropriate assembly/module boundaries; every core GDD mechanic is implemented and the main path is playable end to end.
- EditMode tests cover logic and PlayMode tests cover integrations in the project's actual Unity test assemblies; required tests pass.
- Unity compiles with zero errors and current smoke-check evidence is PASS or PASS WITH WARNINGS.
- A current QA plan and QA sign-off exist; no blocker/critical bug remains.
- At least three distinct playtests cover new-player experience, mid-game systems, and difficulty curve; critical fun/confusion issues are addressed.
- Measured Unity performance meets documented budgets on representative target hardware.
- Implemented screens have UX specs; interaction patterns and committed accessibility tier are reflected in implementation.

An absent QA plan may be treated as CONCERNS only when all equivalent acceptance coverage is evidenced elsewhere. Failed compilation, failed required tests, an unplayable main path, or blocker bugs are always FAIL.

## Polish to Release

Required:

- Milestone features and planned content are complete; no critical, high, or medium known bug remains.
- Unity compilation, full EditMode/PlayMode suites, regression checks, and release-candidate smoke check pass.
- A player-build report proves clean packaging for every target platform; scenes, scripting backend, architecture, stripping, signing, permissions, and platform settings are release-ready.
- Performance budgets are met on all target classes, and a soak or stability result exists where the project requires it.
- QA plan/sign-off and required story evidence exist; balance review and release/launch checklist are complete.
- Player-facing strings are externalized and every target language is verified.
- Accessibility commitments, store metadata, patch notes/changelog, privacy/legal obligations, ratings, and platform certification requirements are complete where applicable.

Any compile, required-test, packaging, certification, legal/privacy, or release-candidate blocker is FAIL.
