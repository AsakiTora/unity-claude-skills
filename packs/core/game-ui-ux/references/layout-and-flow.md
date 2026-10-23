# Layout, scaling and flow: depth for `game-ui-ux` (Unity uGUI)

Detail the `game-ui-ux` body defers here: scaling per orientation, safe-area math, the full
focus and stack rules, world-space and diegetic UI, accessibility and localization-ready
layout. Targets Unity 6 uGUI with TextMeshPro.

## 1. Scaling per orientation

| Game | Reference resolution | Match | Why |
|---|---|---|---|
| Portrait mobile | 1080×1920 | `0` (width) | Width is the tight axis; taller phones get extra vertical space |
| Portrait, tablet-heavy | 1080×1920 | `0.5` | 4:3 tablets would otherwise shrink UI a lot |
| Landscape mobile/PC | 1920×1080 | `1` (height) or `0.5` | Height is the tight axis; ultrawide gets extra side space |
| Fixed 16:9 design (letterboxed) | 1920×1080 | `0.5` | Pair with a letterbox camera; UI never sees odd ratios |

- Every Canvas uses the same settings. Nested Canvases inherit scale from the root; give
  them no `CanvasScaler` of their own.
- Test the extremes: iPhone (19.5:9), iPad (4:3), 21:9 PC, Steam Deck (16:10).

## 2. Safe-area math

```text
anchorMin = (safe.x / Screen.width,              safe.y / Screen.height)
anchorMax = ((safe.x + safe.width) / Screen.width, (safe.y + safe.height) / Screen.height)
```

- Re-apply when `Screen.safeArea`, `Screen.width/height` or orientation changes; compare
  with the last applied values instead of recomputing blindly (see `SafeAreaFitter`).
- Apply it to a container under the Canvas, not to the Canvas itself.
- Some layouts only need one edge (a bottom bar only needs the bottom inset); split
  fitters per edge when a full inset wastes space.
- The Device Simulator (Window > General > Device Simulator) reports per-device safe areas.
- TVs: `Screen.safeArea` does not include overscan. Add a 0–10% safe-zone setting
  (default about 5% on console) that pads the same container.

## 3. Focus navigation rules

1. **Initial selection** on every panel and popup (`EventSystem.SetSelectedGameObject`).
2. **Navigation mode:** `Automatic` for simple lists, `Explicit` for grids, tabs and
   anything where Automatic picks a wrong neighbor. `None` on decorative Selectables.
3. **Visible focus** through the *Selected* transition state, different from hover, and not
   only a color change (add scale, outline or an arrow).
4. **List ends:** decide wrap or stop on purpose. In a `ScrollRect`, scroll the selected item
   into view when selection changes (listen for selection in `ISelectHandler` on items).
5. **Modal trap:** while a popup is open, only its Selectables are reachable. `AAPopup`
   blocks raycasts with its background; for navigation, set the popup's buttons to
   Explicit among themselves and restore the previous selection on `OnClosed`.
6. **Device switching:** the pointer must not clear the selection. When a navigation input
   arrives with no selection, reselect the screen's first Selectable.
7. **Button prompts** follow the last used device (keyboard, Xbox, PlayStation, touch); read
   it from the Input System (`InputUser.onChange` or `PlayerInput.onControlsChanged`).

## 4. Screen stack rules (`UIManager`)

- Panels: `ShowPanel<T>` hides other panels and pushes `T`; `HidePanel<T>(rollback: true)`
  pops and re-shows the previous one. One panel per class per scene; keep its root active.
- Popups: `OpenPopup<T>(rollback)` closes the current popup and pushes `T`; `Close()` pops.
- A single back handler (Android back, Escape, gamepad East) in `UIController`: top popup
  first, then top panel, then the game's "quit/pause" decision at the root screen.
- Input for gameplay stops while a menu owns the screen: the game flow switches the
  action map (e.g. `Player` → `UI`) when the pause panel opens, not the panel itself.
- Scene loads clear both stacks; the next scene's panels re-register.

## 5. World-space and diegetic UI

- **Non-diegetic** (screen overlay): most HUDs. Cheapest and clearest.
- **World-space Canvas** (floating health bars, name plates): Render Mode World Space,
  assign the event camera, scale the Canvas down (e.g. 0.01) instead of shrinking fonts.
  Face the camera in `LateUpdate`; pool the bars; hide them when off-screen or far away.
- **Off-screen indicators:** project the target with `Camera.WorldToScreenPoint`, clamp to
  the safe area, rotate an arrow toward it.
- **Diegetic** (UI inside the fiction, e.g. ammo on the weapon): use for key elements only
  and keep a non-diegetic fallback for readability and accessibility.

## 6. Accessibility (build it in)

- **Text size** option (scale TMP font sizes or a dedicated text-scale factor); minimum
  readable size at the reference resolution about 28–32 px on mobile portrait.
- **Contrast and color independence:** never encode state by color alone; add icon, shape
  or text. Provide a colorblind palette option.
- **Touch targets** at least ~9 mm (about 100 px at 1080 width), with spacing between them.
- **Reduce motion / reduce flashing** settings that `game-feel` and panel transitions read.
- **Full keyboard and gamepad reachability** (section 3); nothing mouse-only.
- **Hold/timing alternatives** for actions that require fast or held input.

## 7. Localization-ready layout

- No user-facing string literals in code or prefabs: use `LocalizeStringEvent` or the
  project's localization system (`unity:localization`).
- Let containers size to content (`HorizontalLayoutGroup` + `ContentSizeFitter`, TMP
  auto-size with a min size); German and Russian run about 30% longer than English.
- Keep icons separate from text so only strings change; allow RTL mirroring if planned.
- CJK and Thai need TMP font assets with fallbacks; check with `unity:optimize-text-mesh-pro`.
- Format numbers and dates with the current culture, not string concatenation.
