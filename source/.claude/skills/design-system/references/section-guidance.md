# GDD Section Guidance

Load only the current section's guidance. The canonical headings and table shapes
come from the template selected in `SKILL.md` section 3: prefer the primary
`.agents` template and use the `.claude` template only as its documented
compatibility fallback.

## Summary and Overview

State what the system does, how the player experiences it, why it exists, layer,
priority, and key dependencies. Keep behavior separate from implementation. Cite
an ADR only as an implementation constraint.

## Player Fantasy

Choose direct, indirect, or mixed experience based on the system layer. Define the
target emotion and a concrete player moment; align it with a game pillar. In full
review, use a creative-design specialist before finalizing.

## Detailed Design

Specify numbered rules, states and transitions, event ordering, ownership, inputs,
outputs, and failure behavior. Infrastructure systems need the same behavioral
precision as player-facing systems. Define contracts with other systems without
choosing Unity implementation patterns.

## Formulas

For every formula include the equation, variable table, type/range/source,
expected output range, clamp behavior, and a worked example. Use a systems or
economy specialist for nontrivial values. Do not leave numeric design as prose.

## Edge Cases

Write each case as an exact condition and resolution. Cover zero, maximum,
out-of-range input, simultaneous events, ordering, dependency absence, save/load,
scene transitions, repeated input, and degenerate strategies where applicable.

## Dependencies and Cross-References

Record direction, hard versus soft dependency, data/event contract, and owner.
Check bidirectional consistency with related GDDs. Every specific external rule,
state, or value used by this GDD belongs in Cross-References.

## Tuning Knobs

List current value, safe range, effect at both extremes, interacting knobs, and
source of truth. Do not duplicate a knob owned by another system.

## Visual/Audio and Game Feel

Required for combat, UI, animation, VFX, character, dialogue, and level/world
systems. Map important events to feedback. Define responsiveness, frame/timing
targets, weight, snap, impact moments, reference and anti-reference, and testable
feel criteria. Use art/audio expertise when direction affects production scope.

## UI Requirements

Define information, location, update trigger/frequency, state source, intent, and
accessibility needs. Preserve the Unity UI/gameplay boundary. If substantial UI is
required, flag `/ux-design` before epics are written.

## Acceptance Criteria

Use Given-When-Then. Include at least one criterion per core rule and formula plus
cross-system, persistence, error-feedback, and measured performance criteria where
relevant. A tester must be able to verify each criterion without interpreting the
rest of the GDD.

## Open Questions

Capture only unresolved decisions. Assign an owner and target date; provisional
dependency assumptions must remain visible until resolved.
