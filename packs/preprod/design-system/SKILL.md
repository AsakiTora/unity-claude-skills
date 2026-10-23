---
name: design-system
description: "Pipeline step 3 (systems -> GDDs): authors or retrofits one system GDD at design/gdd/<system>.md section by section with approval, checking the entity registry and Unity feasibility. Use after /map-systems when asked to design, spec or write the GDD for a system (combat, inventory...) or fill gaps in an existing GDD. Not for reviewing a finished GDD (design-review) or cross-GDD checks (consistency-check, review-all-gdds)."
argument-hint: "<system-name | retrofit design/gdd/file.md> [--review full|lean|solo]"
user-invocable: true
---

# Design System

Author one game-system GDD incrementally. Keep design behavior separate from Unity
implementation decisions: the GDD defines player-visible rules, states, data
contracts, feel targets, tuning, and acceptance criteria; implementation patterns
belong in an ADR.

## 1. Resolve the Session

Resolve review mode once: explicit `--review full|lean|solo`, then
`production/review-mode.txt`, otherwise `lean`. Read `CLAUDE.md` before project
documents. Studio templates live under `.claude/docs/templates`.

Require a system name or retrofit path. If omitted, offer the highest-priority
unfinished system from `design/gdd/systems-index.md`; if no index exists, stop and
recommend `/map-systems`.

If the user supplied a system that is absent from the index, warn before design and
ask whether to add it to the index or continue explicitly as an off-index system.
Adding it requires separate approval; off-index work must record the missing layer,
priority, and dependency metadata as provisional.

For retrofit, read the target and list complete versus missing or placeholder
sections. Obtain approval to fill only incomplete sections. Never replace completed
content. Otherwise normalize the system name to kebab-case and target
`design/gdd/<system-name>.md`.

## 2. Load Context Before Questions

Required:

- `design/gdd/game-concept.md`; stop and recommend `/game-concept` if absent.
- `design/gdd/systems-index.md`; stop and recommend `/map-systems` if absent.
- Relevant upstream and downstream GDDs.
- Relevant facts in `design/registry/entities.yaml`, when present.

Load game pillars, related GDDs, `docs/consistency-failures.md`, engine reference
documents, and domain ADRs only when relevant. Treat registry values and approved
dependency decisions as owned facts. Surface conflicts; never silently redefine
them.

For Unity feasibility routing and module-boundary checks, read
[Unity feasibility](references/unity-feasibility.md). Present a compact brief:
system layer and priority, dependencies, locked facts, provisional interfaces,
pillar alignment, and Unity constraints. Ask whether to proceed or add a constraint.

## 3. Create or Resume the GDD

For a new GDD, read
the project GDD template in full and instantiate it; prefer
`.claude/docs/templates/game-design-document.md`. Do not reproduce or invent a second skeleton. Set status, author, dates,
pillar, layer, priority, and dependencies from known context. Ask permission before
creating `design/gdd/<system-name>.md`.

For an existing file, resume at the next incomplete section. After every approved
write, update `production/session-state/active.md` with the target and last
completed section.

## 4. Design Each Section

Process template sections in order with this cycle:

`Context -> Questions -> Options -> Decision -> Draft -> Approval -> Write`

Show dependency constraints before asking questions. Offer 2–4 meaningful options
when a design decision exists. Present the draft and approval request together.
Write only approved content and identify the heading in the edit target so repeated
placeholders cannot select the wrong section.

Read [section guidance](references/section-guidance.md) before authoring the first
section, then use only the subsection relevant to the current section. Required core
coverage is Overview, Player Fantasy, Detailed Design, Formulas, Edge Cases,
Dependencies, Tuning Knobs, and Acceptance Criteria. Complete all additional
template sections that apply to the system category; visual systems may not leave
Visual/Audio or Game Feel as placeholders.

After Detailed Design and Formulas, compare named entities, formulas, and constants
against the registry. Stop on conflicts. Track new facts as registry candidates.

Before specialist-dependent sections, read [specialist reviews and gate
handling](references/specialist-reviews.md). Specialists advise; they do not write
files. The authoring session remains the sole writer and the user owns decisions.

## 5. Verify and Close

Re-read the file as source of truth and verify:

- no required placeholder remains;
- every rule has unambiguous states, ownership, and failure behavior;
- formulas define variables, ranges, clamps, and examples;
- dependency and cross-reference tables identify direction and data ownership;
- tuning knobs have safe ranges;
- acceptance criteria cover every core rule, formula, and cross-system contract;
- Unity-facing requirements respect the project module and UI boundaries.

Apply the review-mode-specific `CD-GDD-ALIGN` handling from the specialist
reference. In full mode, do not finalize until its verdict has been handled and the
exact Creative Director Review field has been recorded in the GDD Status header.

List new registry candidates and matching existing facts. Ask before updating
`design/registry/entities.yaml`; update `referenced_by` for matches, append new
entries, and never change an owned value without resolving the conflict. Ask
separately before updating the systems index.

Report completed sections, provisional assumptions, conflicts, review mode, and
verification result. Direct the user to run
`/design-review design/gdd/<system-name>.md` in a fresh task, then
`/consistency-check`. Never perform the independent review in the authoring task.

## Recovery and Approval Boundaries

Resume from `production/session-state/active.md` plus the GDD on disk. Completed
sections remain authoritative.

Ask before creating the GDD, writing each section, updating the registry, or
updating the systems index. Never generate the entire GDD without section approval,
overwrite completed retrofit content, contradict an owned fact silently, or let a
view/UI layer own gameplay state.
