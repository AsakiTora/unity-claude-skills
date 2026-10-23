# Screen and Flow UX Specification

Use this reference only for a discrete Unity screen or multi-screen flow. It is the primary compact template. The legacy `.claude/docs/templates/ux-spec.md` may be consulted as a compatibility document when an existing spec uses its extended schema; preserve extra project-specific sections during retrofit.

## Authoring Order

1. **Purpose & Player Need** — player goal, game goal, arrival context, emotional target.
2. **Navigation Position** — hierarchy, modality, pause behavior, every entry and exit, data carried across boundaries.
3. **Layout Specification** — information hierarchy first, then zones, component inventory, and an optional reviewed ASCII wireframe.
4. **States & Variants** — default, loading, empty, error, disabled/locked, tutorial/progression, platform, and reconnect/resume states where applicable.
5. **Interaction Map** — configured inputs, immediate visual/audio/haptic feedback, outcome, focus movement, cancel/back behavior.
6. **Events Fired** — domain intent or analytics event and payload; use `none` deliberately where no event is needed.
7. **Transitions & Animations** — enter, exit, state transitions, interruption behavior, and reduced-motion alternative.
8. **Data Requirements** — displayed data, owner/source, read/write intent, latency/freshness, failure behavior. UI must not become the gameplay data owner.
9. **Accessibility & Localization** — focus order, non-color cues, readable sizing/contrast, screen-reader semantics where supported, text expansion, locale formats.
10. **Acceptance Criteria & Open Questions** — observable pass/fail conditions, owners, dependencies, and unresolved decisions.

## Unity-Specific Questions

- Is the deliverable a `UIScreen`, popup, overlay, or flow coordinated by `UIController`?
- Does opening it pause gameplay, switch an Input System action map, capture focus, or change cursor state? Define restoration on close.
- Which immutable/read-only view data is rendered, and which user intents are emitted?
- What happens if the GameObject disables, the scene unloads, or an async result returns after closure?
- Which layout uses anchors, safe-area adaptation, Canvas Scaler reference resolution, and content-size behavior rather than fixed screen coordinates?

## Fresh-File Skeleton

```markdown
# UX Spec: [Screen/Flow Name]

> **Status**: In Design
> **Last Updated**: [date]
> **Journey Phase(s)**: [phase or unknown]
> **Platform Target**: [platforms]
> **Related GDDs / UX Specs / ADRs**: [links]
> **Accessibility Tier**: [tier or unresolved]

## Purpose & Player Need
[To be designed]

## Player Context on Arrival
[To be designed]

## Navigation Position
[To be designed]

## Entry & Exit Points
[To be designed]

## Layout Specification
### Information Hierarchy
[To be designed]
### Layout Zones
[To be designed]
### Component Inventory
[To be designed]
### ASCII Wireframe
[To be designed]

## States & Variants
[To be designed]

## Interaction Map
[To be designed]

## Events Fired
[To be designed]

## Transitions & Animations
[To be designed]

## Data Requirements
[To be designed]

## Unity Lifecycle & Integration Contract
[To be designed]

## Accessibility
[To be designed]

## Localization Considerations
[To be designed]

## Acceptance Criteria
[To be designed]

## Open Questions
[To be designed]
```

Acceptance criteria must include at least one item each for performance, navigation, failure/empty state, accessibility, and the screen's primary player goal.
