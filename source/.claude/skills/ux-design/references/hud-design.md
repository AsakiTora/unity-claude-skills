# Unity HUD Design

Use this reference only for persistent gameplay overlays. It is the primary compact template. The legacy `.claude/docs/templates/hud-design.md` may be consulted as a compatibility document when an existing HUD spec uses its extended schema; preserve additional project-specific sections during retrofit.

## Authoring Order

1. **HUD Philosophy** — define whether the experience is minimal, contextual, information-dense, or adaptive. Use it to challenge later additions.
2. **Full Information Inventory** — collect all HUD needs from every GDD UI Requirements section.
3. **Categorization** — classify each item as Must Show, Contextual, On Demand, or Hidden/world-communicated. Resolve conflict between philosophy and density before layout.
4. **Layout Zones** — design from attention, combat readability, aspect ratios, safe areas, obstruction, and configured platforms.
5. **HUD Elements** — content, visual form, update trigger/rate, context trigger, critical thresholds, feedback, and pattern reuse.
6. **Dynamic Behaviors** — combat/exploration density, damage and low-resource response, occlusion, interruption, pause, spectator/cutscene, and reconnect/resume behavior.
7. **Platform & Input Variants** — Canvas scaling, safe-area anchors, gamepad glyph changes, touch targets, ultrawide/narrow behavior, local multiplayer ownership.
8. **Accessibility & Open Questions** — non-color signals, configurable scale/opacity, reduced motion, flash limits, text alternatives, unresolved budgets/contracts.

Favor event-driven updates. A continuous value may update per frame only when the presentation truly needs it; document smoothing, allocation expectations, and the authoritative model value. HUD views render prepared state and emit intent—never read gameplay controller internals or mutate gameplay state.

## Fresh-File Skeleton

```markdown
# HUD Design

> **Status**: In Design
> **Last Updated**: [date]
> **Platform Target**: [platforms]
> **Related GDDs / ADRs**: [links]
> **Accessibility Tier**: [tier or unresolved]

## HUD Philosophy
[To be designed]

## Information Architecture
### Full Information Inventory
[To be designed]
### Categorization
[To be designed]

## Layout Zones
[To be designed]

## HUD Elements
[To be designed]

## Dynamic Behaviors
[To be designed]

## Platform & Input Variants
[To be designed]

## Unity Lifecycle & Data Contract
[To be designed]

## Accessibility
[To be designed]

## Acceptance Criteria
[To be designed]

## Open Questions
[To be designed]
```

## Unity Verification Prompts

- Which owner publishes the HUD snapshot/event, and when does the HUD subscribe/unsubscribe?
- What survives scene loads and what is scene-owned? Avoid duplicate subscriptions when persistent UI is reused.
- How are input-device glyphs refreshed when the active control scheme changes?
- How are safe area, Canvas Scaler, dynamic resolution, ultrawide, split-screen, and local-player viewport handled?
- What is the update frequency and allocation budget for health, cooldowns, counters, markers, minimaps, and damage numbers?
- What happens when the data source disappears, gameplay pauses, time scale is zero, or an async icon/addressable load is cancelled?
