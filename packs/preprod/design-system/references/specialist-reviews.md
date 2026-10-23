# Specialist Reviews and CD-GDD-ALIGN

Read this reference before drafting formulas, edge cases, or acceptance criteria,
and again before finalizing a full-review GDD.

## Category routing

Use the narrowest relevant specialists. Give them the system name, concept and
pillar summary, relevant dependency excerpts, current section, and one focused
question. They return advice only; the main session presents conflicts to the user
and remains the sole writer.

| System category | Primary | Supporting when relevant |
|---|---|---|
| Foundation, events, save/load, scenes, core services | `systems-designer` | `gameplay-programmer`, `engine-programmer` |
| Combat, damage, health | `game-designer` | `systems-designer`, `ai-programmer`, `art-director` |
| Economy, loot, crafting | `economy-designer` | `systems-designer`, `game-designer` |
| Progression, XP, skills, character stats | `game-designer` | `systems-designer`, `economy-designer`, `narrative-director` |
| Dialogue, quests, lore | `game-designer` | `narrative-director`, `writer`, `art-director` |
| UI, HUD, menus | `game-designer` | `ux-designer`, `ui-programmer`, `art-director`, `technical-artist` |
| Audio | `game-designer` | `audio-director`, `sound-designer` |
| AI, pathfinding, behavior | `game-designer` | `ai-programmer`, `systems-designer` |
| Level and world | `game-designer` | `level-designer`, `world-builder` |
| Camera, input, controls | `game-designer` | `ux-designer`, `gameplay-programmer` |
| Animation and movement | `game-designer` | `art-director`, `technical-artist`, `gameplay-programmer` |
| VFX, particles, shaders | `game-designer` | `art-director`, `technical-artist`, `systems-designer` |

## Mandatory checkpoints

- **Formulas:** except in `solo`, consult `systems-designer` before proposing
  formulas or balance values; also consult `economy-designer` for costs, rewards,
  currencies, progression curves, or sinks. Present reasoning and ranges to the
  user. Do not invent numeric values without this review.
- **Edge cases:** except in `solo`, have `systems-designer` challenge the completed
  rules and formulas before finalizing resolutions. Add `narrative-director` when
  branching narrative state is involved.
- **Acceptance criteria:** except in `solo`, have `qa-lead` verify independent
  testability and coverage of rules, formulas, failure behavior, persistence, and
  cross-system contracts.

In `solo`, skip all specialist calls and record the resulting manual-review risk.
In `lean`, the three checkpoints above are still required; other category reviews
are optional and risk-based. In `full`, run the checkpoints, applicable category
reviews, and the Creative Director gate below.

## CD-GDD-ALIGN

- `solo`: skip and report `CD-GDD-ALIGN skipped — Solo mode.`
- `lean`: skip and report `CD-GDD-ALIGN skipped — Lean mode.`
- `full`: read the `CD-GDD-ALIGN` gate definition from
  `.agents/docs/director-gates.md` when present, otherwise from the compatibility
  document `.claude/docs/director-gates.md`. Ask `creative-director` to review the
  completed GDD path, game pillars, and MDA aesthetics target. Follow that
  document's standard verdict-resolution rules; do not silently accept concerns.

After the full-mode verdict is resolved, add exactly one of these lines to the GDD
Status header, using the current date:

```markdown
> **Creative Director Review (CD-GDD-ALIGN)**: APPROVED YYYY-MM-DD
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) YYYY-MM-DD
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED YYYY-MM-DD
```

Use only the line matching the resolved verdict. If the review is blocked or its
concerns remain unresolved, do not mark the GDD final.
