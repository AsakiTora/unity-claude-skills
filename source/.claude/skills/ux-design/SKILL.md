---
name: ux-design
description: "Author or retrofit Unity game UX specifications for screens, flows, HUDs, and interaction patterns. Use when translating player journeys and GDD UI requirements into implementation-ready design/ux documents; use ux-review for validation-only requests."
---

# Unity UX Design

Create approved, implementation-ready UX documentation without making the view own gameplay state. Work incrementally so an interrupted session can resume from the output file.

## Route the Request

| Argument | Mode | Output | Read after shared context |
|---|---|---|---|
| `hud` | Persistent gameplay HUD | `design/ux/hud.md` | [references/hud-design.md](references/hud-design.md) |
| `patterns` | Interaction pattern library | `design/ux/interaction-patterns.md` | [references/interaction-patterns.md](references/interaction-patterns.md) |
| Screen or flow name | Discrete screen/flow spec | `design/ux/<kebab-name>.md` | [references/screen-flow.md](references/screen-flow.md) |

If the argument is absent or ambiguous, ask which deliverable is needed. Normalize screen and flow filenames to kebab-case. Do not load references for modes that were not selected.

## Establish Context First

Read relevant sources before asking design questions:

1. `design/gdd/game-concept.md`. If missing, identify the gap and offer to continue with explicit assumptions.
2. `design/player-journey.md`, extracting journey phase, arrival state, player need, and critical moments. If absent, record the missing source and its design impact in the context summary and output Open Questions. Continue only with user-provided facts or clearly labeled assumptions; do not invent a journey phase, emotional state, or player need.
3. `design/gdd/*.md`: read UI Requirements that mention the target or its category. For HUD work, collect every GDD UI Requirements section.
4. Related `design/ux/*.md` navigation and flow sections.
5. The catalog only from `design/ux/interaction-patterns.md`, when present.
6. Visual direction from `design/art/art-bible.md` and the committed tier from `design/accessibility-requirements.md`, when present.
7. Input methods, primary input, gamepad/touch support, and target platforms from project guidance under `AGENTS.md` or `.agents/` when configured. The legacy `.claude/docs/technical-preferences.md` may be read as a compatibility source. Ask once if no source configures these values; reuse that answer throughout the session.

Present a compact context summary: target and mode, journey phase, source requirements, related specs, known patterns, accessibility tier, input methods, and assumptions. Ask whether another source should be considered before authoring.

## Preserve Existing Work

Check the target output before creating it.

- If it exists, read it fully and classify each expected section as complete, empty, or placeholder. Present the status and edit only incomplete sections unless the user explicitly approves revising existing content.
- If it does not exist, show the relevant skeleton from the selected reference and ask permission to create it.
- Never silently overwrite an approved decision, contradict a related spec, omit a GDD requirement, or create/edit cross-linked files outside the selected output.

After creating the skeleton, record the task, file, and current section in `production/session-state/active.md` when that session-state file or convention exists.

## Author Incrementally

For each incomplete section:

1. Explain its purpose and surface relevant constraints from the gathered sources.
2. Ask only the questions needed for that section. When a genuine design choice exists, provide two to four approaches with concrete tradeoffs.
3. Record the user's decision and draft the section in conversation, marking assumptions.
4. Ask the user to approve or revise the draft.
5. Ask permission to write the approved section to the named file, then replace only its placeholder.
6. Update session state when used by the project.

Do not generate and write a complete spec without review. The user owns aesthetic and product decisions. Surface requirement/layout conflicts and let the user choose the resolution.

## Unity Architecture Constraints

Treat the specification as a contract between the view and orchestration layer:

- Views/panels render prepared view data and emit user intent; they do not own or mutate gameplay/domain state.
- UI actions flow to `UIController`; gameplay intent crosses an explicit contract to `GameManager`, then `GameController` coordinates gameplay controllers.
- Do not prescribe controller singletons, `Find*`, service locators, hidden static state, or direct view-to-gameplay-controller references.
- Identify data owner and read/write intent, but leave delivery mechanics to architecture unless an approved ADR already defines them.
- Prefer event-driven refresh. Require polling or per-frame UI updates only for genuinely continuous presentation data and document the reason.
- Require symmetric lifecycle subscription/unsubscription, normally `OnEnable`/`OnDisable`, and cancellation of outstanding async work when a view closes.
- For persistent-state, economy, save, or progression actions, flag the architecture/data contract and failure behavior explicitly.

When implementation feasibility is uncertain, consult the existing UI architecture/ADR or request focused input from a UI programmer. If delegating, provide only the target, relevant context, and specific question; this skill remains the sole writer and the user approves the decision.

## Required Unity UX Coverage

Every applicable deliverable must address:

- keyboard/mouse, gamepad, and touch behavior for the configured platforms;
- deterministic initial focus, directional navigation, cancel/back behavior, and focus restoration;
- safe areas, aspect ratios, Canvas scaling, text expansion/localization, and readable target sizes;
- loading, empty, error, disabled, reconnect/resume, and progression variants;
- visual, audio, and haptic feedback without relying on color alone;
- reduced motion and the committed accessibility tier;
- Unity lifecycle behavior when scenes change, panels disable, input maps switch, or async results arrive after close;
- testable acceptance criteria, including performance, navigation, state/error, accessibility, and core-purpose coverage.

## Verify Before Handoff

Run and report these checks:

1. Every applicable GDD UI requirement maps to a component, behavior, or explicit open question.
2. Every interaction maps configured inputs to feedback and outcome; navigation targets agree with related specs.
3. New interaction patterns are named and either added with approval or recorded as gaps.
4. Every data-dependent element has loading/empty/error behavior as applicable.
5. Accessibility, localization, safe-area/aspect-ratio, focus, and reduced-motion requirements are covered.
6. Data ownership and Unity lifecycle contracts respect the workspace UI/gameplay boundaries.
7. Acceptance criteria are independently testable without consulting another design document.

Present a concise coverage summary and unresolved items. When all sections are approved, mark session state Complete or In Review and recommend `/ux-review <filename>` before implementation or the pre-production gate. Name related specs that may need cross-links, but do not edit them without approval.

## Resume

On interruption, read `production/session-state/active.md` when available and the target document. Treat substantive sections as complete, placeholders as pending, and continue at the next incomplete section without re-litigating approved decisions.

Completion means the selected document is written section by section with user approval, verification results are reported, and remaining assumptions or dependencies are explicit.
