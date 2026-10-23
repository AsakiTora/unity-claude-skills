---
name: review-all-gdds
description: Review relationships across Unity game-system GDDs for contradictions, ownership gaps, incompatible formulas, design-holism risks, and cross-system runtime failures. Use after multiple GDDs are approved or revised and before architecture; use design-review for one document's internal completeness.
argument-hint: "[focus: full | consistency | design-theory | since-last-review]"
user-invocable: true
---

# Review All GDDs

Review the system as a whole, not each document in isolation. Produce evidence-backed findings without deciding which conflicting GDD is authoritative.

## Scope

Interpret the optional focus as:

- `full` or blank: consistency, design holism, and cross-system scenarios.
- `consistency`: consistency checks and relevant scenarios only.
- `design-theory`: design-holism checks and relevant scenarios only.
- `since-last-review`: GDDs changed since the latest cross-review, plus their declared dependencies and dependents. Use Git history when available; otherwise state the limitation and review all GDDs.

Require at least two system GDDs. Otherwise report what is missing and stop without writing files.

## Load the Design Set

Treat `AGENTS.md` and `.agents/` as the workspace instruction sources. Inspect, when present:

- `design/gdd/game-concept.md`
- `design/gdd/game-pillars.md`
- `design/gdd/systems-index.md`
- every in-scope system GDD under `design/gdd/`
- `design/registry/entities.yaml`
- Unity version and project settings relevant to feasibility

Start with summaries and the systems index to establish scope, then read every in-scope document completely. Do not treat a summary as evidence for a finding. If the entity registry is absent or empty, say that conflict detection relied on the GDDs and recommend a registry consistency pass.

Report the loaded GDD count, represented systems, pillars, anti-pillars, and any missing expected source.

## Review

Read [references/review-rubrics.md](references/review-rubrics.md) before analysis. Load only the consistency or design sections requested by the selected mode; always load its Unity feasibility and scenario sections when they apply.

Cross-check the systems index and registry against the actual GDD set:

- Every indexed system, dependency, owner, and status must agree with its GDD.
- Every authoritative registry value must agree with its source GDD and consumers.
- Missing registry coverage is a gap, not proof of correctness.
- Every finding must cite exact files and sections, plus the conflicting rule, value, state, or runtime assumption.

For `full`, consistency and design-holism analysis may run independently, then be reconciled before scenarios and verdict. Delegation is optional; if used, provide agents explicit file paths and scope, and independently verify their evidence. Continue locally when delegation is unavailable.

Walk through 3–5 high-risk, player-facing chains spanning multiple systems. Include event order, data ownership, state transitions, failure paths, feedback, and Unity implementation feasibility. Give priority to combat/economy, progression/difficulty, UI/gameplay, save/load, scene lifecycle, and chains involving three or more systems.

## Unity Feasibility Boundaries

Flag GDD interactions that cannot be implemented safely within the workspace architecture:

- `GameManager` owns overall lifecycle/state and dispatches intent without concrete gameplay or UI controller references.
- `GameController` coordinates scene gameplay controllers; `UIController` coordinates panels, popups, and UI flow.
- Views emit intent and render prepared data; they do not mutate gameplay state or call controller singletons.
- Low-level modules do not discover higher-level controllers through singleton, `Find*`, service locator, hidden static state, or another component's serialized fields.
- Independent managers remain outside the `GameManager` tree; standalone systems explicitly release subscriptions and synchronize shared static state when worker-thread access is possible.
- Unity lifecycle, scene reload, ScriptableObject persistence, event ordering, serialization, async work, and main-thread-only APIs must support the specified behavior.

Distinguish a design contradiction from an implementation risk. Do not invent an architecture requirement that the GDDs do not imply.

## Severity and Verdict

- **BLOCKER**: mutually exclusive acceptance criteria or rules, undefined/broken state transition, direct anti-pillar violation, missing authoritative ownership that prevents safe implementation, or a cross-system path that cannot behave coherently.
- **WARNING**: likely imbalance, stale/asymmetric dependency, uncapped feedback, reward overlap, incompatible scaling, Unity lifecycle risk, or ambiguity with a credible player or implementation impact.
- **INFO**: minor ordering, terminology, registry-coverage, or presentation gap with low immediate impact.

Verdict:

- `PASS`: no blockers and no material unresolved warnings.
- `CONCERNS`: no blockers, but warnings should be resolved or explicitly accepted.
- `FAIL`: one or more blockers; architecture must not begin from the affected contracts.

Do not inflate uncertain concerns into blockers. State assumptions and distinguish observed evidence from inference.

## Output and Writes

Read [references/report-schema.md](references/report-schema.md) before composing the report. Present the complete review in conversation before requesting any mutation.

Writing is a separate action:

1. Ask permission before writing `design/gdd/gdd-cross-review-YYYY-MM-DD.md`.
2. If GDDs are flagged, separately ask before changing their entries in `design/gdd/systems-index.md` to the exact status `Needs Revision`.
3. Update `production/session-state/active.md` only after a report write or index update was approved; record what was and was not written.

Never revise design decisions, GDD content, or architecture on the user's behalf during this review. Preserve unrelated workspace changes.

Finish with applicable next actions: review a flagged GDD, design the next `Not Started` system, re-run registry consistency, run the phase gate, or begin architecture only when the verdict allows it. Do not require a particular UI widget or obsolete runtime tool name; use the interaction mechanisms available in the current environment.
