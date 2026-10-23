---
name: game-ui-design
description: "Designs and reviews what a game's HUD and menus show and how they read: information hierarchy, contextual HUD visibility, diegetic vs screen UI, readability over moving backgrounds, damage numbers, cooldowns, minimaps, radial menus, button prompts, notification queues, safe zones, touch targets, colorblind and motion accessibility. Use when the user asks to design, critique or review a HUD, menu, inventory or game screen, asks why UI feels cluttered or hard to read, or wants a game UI checklist before shipping. Produces a design or review with concrete Unity uGUI/TextMeshPro settings. Not for building the screen (game-ui-ux, unity:ui-ugui) or for juice (game-feel)."
argument-hint: "[screen or HUD to design or review, e.g. 'combat HUD' or 'shop screen']"
user-invocable: true
---

# Game UI Design

Game UI is the bridge between player intent and game response. It must be readable at a
glance during intense play, guide new players without patronizing veterans, and adapt from
a phone in portrait to a TV across the room. This skill decides **what** to show, **when**
and **how it reads**; `game-ui-ux` builds it.

## Principles

1. If players notice the UI, something is wrong; every element must earn its screen space.
2. Clarity in chaos: critical information is readable at any intensity, within a second.
3. Immersion is fragile: hide what is not needed now; prefer contextual over permanent.
4. Animation communicates state; it is not decoration. Excess motion hides information.
5. Navigation must work on every input the game supports (touch, mouse, gamepad).
6. Safe zones and notches exist; critical UI stays inside them.
7. Accessibility options (text size, colorblind, reduce motion) are features.
8. Judge on the worst target device, not the dev monitor.

## Workflow

1. **List the information** the player needs on this screen and rank it: critical (must
   read mid-action), important (glanceable), contextual (only on demand).
2. **Decide visibility** per item: always, on change (peek then fade), on demand (hold or
   open a panel), or never on this screen. Use `references/patterns.md` (Contextual HUD
   Visibility, Progressive Information Disclosure).
3. **Place by priority:** critical near the player's focus or a consistent corner; nothing
   critical in the outer safe margin; leave the play area center clear.
4. **Make it readable:** size, contrast against moving backgrounds, outline/underlay, no
   color-only state.
5. **Check against the sharp edges** in `references/sharp_edges.md` and the checklist below.
6. **Hand off** a short spec (elements, states, anchors, sizes, TMP settings, timings) to
   `game-ui-ux` / `unity:ui-ugui` for implementation, or list review findings by severity.

## Unity mapping

| Design need | Unity setting |
|---|---|
| Text readable over gameplay | TMP material: Outline Width ~0.15–0.25 black, or Underlay (offset, softness) for shadow; or a 20–40% black panel behind |
| Fade-in/out of contextual HUD | `CanvasGroup.alpha` with DOTween, ~150 ms in, ~500 ms out, ~2 s hold; respect reduce-motion |
| Safe zone | `SafeAreaFitter` container (`game-ui-ux`); a 0–10% safe-zone option for TV |
| Consistent scale across devices | One `CanvasScaler` policy (`game-ui-ux` section 1) |
| Device-matched button prompts | Swap prompt sprites (TMP sprite asset) on control-scheme change |
| Colorblind-safe states | Icon or shape per state plus color; palette option stored in settings |
| Text size option | Scale factor applied to TMP font sizes / auto-size max |
| Damage and number pops | Pooled TMP objects; motion and tiers from `game-feel` |

## Review checklist

Report each failed item with severity (error, warning, info), where it happens, and the fix.

- [ ] **Hierarchy:** the one most important value on screen is obvious within 1 second.
- [ ] **Clutter:** nothing permanent that could be contextual; play area center is clear.
- [ ] **Safe zone:** no critical UI in the outer ~5% or under a notch/home indicator.
- [ ] **Text size:** body text readable on the smallest target screen (about 28–32 px at
      1080 width on mobile; larger for TV distance); a text-size option exists.
- [ ] **Contrast:** all HUD text has outline, underlay or a backing panel.
- [ ] **Color independence:** no state shown by color alone (rarity, team, health state).
- [ ] **Touch targets:** at least ~9 mm (about 100 px at 1080 width) with spacing.
- [ ] **Navigation:** every interactive element reachable by gamepad/keyboard; something is
      selected when a screen opens; no dead ends.
- [ ] **Prompts:** button icons match the active device.
- [ ] **Blocking:** UI never blocks input the player needs (popups do not appear mid-combat
      unless critical; notifications queue).
- [ ] **Motion:** no flashing above 3 Hz; shake/flash/parallax respect reduce-motion.
- [ ] **Consistency:** the same button means the same thing on every screen (confirm, back).
- [ ] **Localization:** layouts survive ~30% longer strings and CJK fonts.

## References

- `references/patterns.md`: patterns with when/when-not (diegetic UI, contextual HUD, safe
  zones, controller-first navigation, readability under motion, progressive disclosure,
  damage numbers, radial menus, cooldowns, minimaps, button prompts, notification queues)
  and anti-patterns.
- `references/sharp_edges.md`: common failures with why they happen, fixes and symptoms.
- Related: `game-ui-ux` (implementation architecture), `game-feel`, `unity:ui-ugui`,
  `unity:localization`, `unity:optimize-text-mesh-pro`.

## Source

Adapted from `skills/game-ui-design` in
[skills-for-antigravity](https://github.com/omer-metin/skills-for-antigravity) by Ömer Metin,
Apache License 2.0; see `LICENSE` and `NOTICE` in this folder. Changes: SKILL.md rewritten
(principles, workflow, Unity mapping, review checklist); `references/validations.md` (web
CSS/JSX regex checks) dropped; web-only regex detection patterns and a CSS snippet removed
from `references/sharp_edges.md`; `references/patterns.md` kept as is.
