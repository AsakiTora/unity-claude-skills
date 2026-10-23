# Cross-GDD Review Rubrics

Use only the sections required by the selected review mode. Findings must cite exact files and sections and explain the practical consequence.

## Consistency

### Dependency graph

- Verify each `depends on` edge has a compatible reciprocal dependent entry.
- Compare GDD dependency sections with `systems-index.md`; flag missing, stale, circular, or layer-invalid edges.
- Verify the referenced system and contract actually exist.

### Rules and acceptance criteria

Compare rules describing the same event or quantity, especially floors and ceilings, resource gain/loss, death and respawn, timing, stacking, save/load, and victory/defeat. Flag mutually exclusive acceptance criteria as blockers. Do not call alternative contexts contradictory unless their preconditions overlap.

### References and terminology

Trace named mechanics, formulas, events, states, entities, and outputs to their definitions. Flag renamed or removed concepts, changed semantics, and consumers that expect outputs the owner no longer provides.

### Ownership

Identify the authoritative owner of domain state, tuning knobs, formulas, persistence, and event emission. Flag duplicate writers, double application, ownership split across GDDs, and registry entries that disagree with their source. A consumer may transform an input without owning its source value; make that distinction explicit.

### Formula compatibility

Trace upstream output ranges into downstream input ranges. Compare units, clamps, rounding, time bases, scaling curves, reset rules, and extreme values. Treat an unexplained mismatch as a warning unless it makes acceptance criteria impossible.

## Design Holism

### Progression and strategy

- Identify the dominant progression loop and whether supporting loops feed it.
- Flag multiple systems claiming the same primary role or currency without clear hierarchy.
- Test for options that dominate across reward, risk, time, and opportunity cost.

### Attention and feedback

Map active decisions during representative moments. Flag overload based on the actual cadence, platform, input method, and ability to pause—not a universal numeric threshold. Check that simultaneous systems provide coherent visual, audio, and UI feedback.

### Economy

For every resource, map sources, sinks, caps, resets, conversion paths, and catch-up mechanisms. Look for no-source/no-sink states, persistent surplus or scarcity, circular conversion exploits, unbounded positive feedback, reward duplication, and unrecoverable deficits.

### Difficulty and pacing

Compare what scales, by which function, and at which milestone. Check enemy durability/damage, player power, costs, encounter density, recovery, and progression gates together. Quantify mismatches when the GDDs provide numbers; otherwise label the conclusion as inference.

### Pillars and fantasy

Map each system's player fantasy and outcomes to a pillar. Flag systems serving no pillar and direct anti-pillar violations. Distinguish complementary roles from genuinely incompatible player identities.

## Cross-System Scenarios

Choose 3–5 high-risk moments. For each record:

1. Trigger and preconditions.
2. System activation and event order.
3. Data read/write ownership and value flow.
4. State transitions, cancellation, retry, and failure paths.
5. Player-visible feedback.
6. Result and unresolved behavior.

Look for races, re-entrancy, double rewards, uncapped feedback loops, stale assumptions, contradictory feedback, compounded difficulty, and undefined combined states.

## Unity Feasibility

Translate each scenario into plausible Unity boundaries without designing the full implementation:

- Which layer owns state and which coordinator receives intent?
- Does behavior depend on nondeterministic `Update`, physics, animation, or event ordering?
- What happens across disable/destroy, scene unload/reload, domain reload, pause, and application quit?
- Are ScriptableObjects being mistaken for runtime state or persistent save data?
- Are subscriptions symmetric and static caches safe across play sessions?
- Does async/background work touch Unity APIs or shared static state unsafely?
- Can UI remain a rendering/intent boundary rather than a gameplay owner?

Classify these as implementation risks unless the GDD contract itself requires an impossible or contradictory behavior.
