# Unity Interaction Pattern Library

Use this reference only when creating or extending `design/ux/interaction-patterns.md`. It is the primary compact template. The legacy `.claude/docs/templates/interaction-pattern-library.md` may be consulted as a compatibility document for an existing extended catalog; do not load every legacy example by default.

Pattern-library work is additive and catalog-driven rather than a linear screen-spec workflow.

## Workflow

1. Scan Component Inventory and Interaction Map sections in existing `design/ux/*.md`, excluding the library. Extract pattern names and usage sites.
2. Compare them with the current catalog. Ask for known planned patterns missing from existing specs.
3. Draft patterns in small batches or one by one, according to the user's preference. Obtain approval before each write.
4. Identify duplicate or inconsistent patterns and present consolidation options; do not rewrite consumers without approval.
5. Record planned gaps, ownership, and affected screens.

## Pattern Contract

Each pattern should state:

```markdown
### [Pattern Name]

**Category**: Navigation / Input / Feedback / Data Display / Modal / Overlay / Game-Specific
**Status**: Draft / Approved / Deprecated
**Used In**: [screens/HUD]

**Purpose**: [player need and appropriate context]
**Behavior and States**: [default, focus/hover, press, disabled, loading/error where applicable]
**Input Mapping**: [keyboard/mouse, gamepad, touch for configured platforms]
**Feedback**: [visual, audio, haptic]
**Focus and Cancel Contract**: [initial/return focus, trap rules, back behavior]
**Accessibility**: [non-color cues, reduced motion, semantics, timing]
**Unity Integration Contract**: [intent emitted, view data consumed, lifecycle/cancellation]
**When to Use**: [conditions]
**When Not to Use**: [alternative]
**Reference**: [approved image, spec, or ASCII example]
```

## Fresh-File Skeleton

```markdown
# Interaction Pattern Library

> **Status**: In Design
> **Last Updated**: [date]
> **Platform Target**: [platforms]

## Principles
[To be designed]

## Pattern Catalog
[To be designed]

## Patterns
[Individual approved patterns are added here]

## Navigation, Focus & Cancel Standards
[To be designed]

## Feedback, Loading & Error Standards
[To be designed]

## Animation & Reduced-Motion Standards
[To be designed]

## Sound & Haptic Standards
[To be designed]

## Unity Lifecycle & Input-System Standards
[To be designed]

## Gaps & Patterns Needed
[To be designed]

## Open Questions
[To be designed]
```

## Unity Consistency Checks

- Patterns emit intent and receive view data; they never reach upward through controller singletons or scene searches.
- Event subscriptions are symmetric, Input System callbacks are removed, and async/tween work is cancelled when disabled or destroyed.
- Input glyphs and focus behavior update correctly when control schemes change.
- Navigation never strands focus; modal focus is trapped and restored; cancel/back is consistent.
- Motion, audio, haptic, and color are complementary rather than exclusive communication channels.
- Generic UI components remain reusable; gameplay-specific meaning enters through data, commands, or minimal interfaces.
