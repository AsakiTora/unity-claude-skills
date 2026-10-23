---
name: game-ui-ux
description: "Builds Unity uGUI HUDs, menus and overlays that survive every screen and input: CanvasScaler reference resolution and match policy, anchors and layout groups instead of pixel positions, a Screen.safeArea fitter for notches, gamepad/keyboard focus with EventSystem selection, screen flow on the UIManager panel/popup stacks (AAPanel, AAPopup), and HUDs driven by events through Render methods instead of polling. Use when the user builds or fixes a HUD, health bar, main/pause/settings menu, inventory or shop screen, UI that breaks at another resolution or aspect ratio, UI hidden under a notch, menus a controller cannot reach, or UI wired to game state every frame. Not for widget APIs (unity:ui-ugui, unity:ui-uitk), visual design critique (game-ui-design) or button juice (game-feel)."
argument-hint: "[screen or problem, e.g. 'pause menu' or 'HUD clipped on iPhone']"
user-invocable: true
---

# Game UI/UX (Unity)

Build HUDs and menus that stay correct on a phone, a tablet, an ultrawide monitor and a TV,
with touch, mouse and gamepad. This skill owns the UI **architecture**: scaling, layout,
safe area, focus navigation, screen flow and how UI receives game state. Code follows this
library's conventions: `AAMonoBehaviour` hooks, `AAPanel`/`AAPopup` through `UIManager`
(`aa-base-classes.md`), panels that render data and emit intent
(`unity-ui-gameplay-boundaries.md`, `ui-code.md`), values in the Inspector (`no-hardcoding.md`).

- Use for: new HUD or menu screens, resolution/aspect/notch bugs, controller navigation,
  "back" behaviour, HUD wiring, screen-flow refactors away from boolean flags.
- Not for: concrete widget setup and UI Toolkit (`unity:ui-ugui`, `unity:ui-uitk`), what the
  screen should look like and why (`game-ui-design`), pops and transitions (`game-feel`),
  string tables and CJK fonts (`unity:localization`), touch gestures (`unity-input-system`).

## Workflow

1. **Read what exists.** Find the project's `UIManager`, `AAPanel`, `AAPopup`, Canvas prefabs
   and `CanvasScaler` settings before adding anything. Match their variant; do not add a
   second UI manager or screen stack.
2. **Set one scaling policy** for every Canvas (section 1). Mismatched `CanvasScaler`
   settings between panels are the most common "looks different on device" cause.
3. **Lay out with anchors and layout groups**, never `anchoredPosition` sized to one screen.
4. **Fit critical UI to the safe area** with one `SafeAreaFitter` per Canvas (section 2).
5. **Give every screen an initial selection and explicit navigation** (section 3).
6. **Route screen flow through `UIManager`** (section 4). "Back" pops the stack.
7. **Drive HUD from events** into `Render`/`Refresh` methods (section 5).
8. **Verify** in the Game view with several resolutions (16:9, 19.5:9 portrait and landscape,
   4:3, 21:9) and the Device Simulator for notches; navigate every screen with a gamepad or
   keyboard only. Report the resolutions and devices you actually checked.

## 1. Scaling: one `CanvasScaler` policy

| Setting | Value | Notes |
|---|---|---|
| UI Scale Mode | Scale With Screen Size | Never Constant Pixel Size for game UI |
| Reference Resolution | the art's design size, e.g. 1080×1920 portrait / 1920×1080 landscape | Same on every Canvas |
| Screen Match Mode | Match Width Or Height | |
| Match | portrait: `0` (width) or `0.5`; landscape: `0.5`–`1` (height) | Match the axis that must never clip |
| Reference Pixels Per Unit | 100 (or the sprites' PPU) | Keeps 9-slice borders consistent |

Extra space on wider or taller screens goes to the edges: anchor HUD clusters to corners so
they move outward, and stretch backgrounds with Stretch-Stretch anchors.

## 2. Safe area

`Screen.safeArea` excludes notches, rounded corners and camera cut-outs (in pixels). Inset
only **critical** UI; backgrounds may bleed to the edge. Put the fitter on a full-stretch
child of the Canvas and parent HUD/buttons under it.

```csharp
[RequireComponent(typeof(RectTransform))]
public class SafeAreaFitter : AAMonoBehaviour
{
    [SerializeField] private RectTransform _rect;

    private Rect _appliedSafeArea;
    private Vector2Int _appliedScreen;

    protected override void LoadComponents()
    {
        base.LoadComponents();
        _rect = GetComponent<RectTransform>();
    }

    private void Update()
    {
        Rect safe = Screen.safeArea;
        var screen = new Vector2Int(Screen.width, Screen.height);
        if (safe == _appliedSafeArea && screen == _appliedScreen) return; // nothing changed
        _appliedSafeArea = safe;
        _appliedScreen = screen;

        Vector2 min = safe.position;
        Vector2 max = safe.position + safe.size;
        min.x /= screen.x; min.y /= screen.y;
        max.x /= screen.x; max.y /= screen.y;
        _rect.anchorMin = min;
        _rect.anchorMax = max;
        _rect.offsetMin = Vector2.zero;
        _rect.offsetMax = Vector2.zero;
    }
}
```

It re-applies on rotation and window resize. For TV builds also offer a safe-zone slider in
settings (overscan is not reported by `Screen.safeArea`).

## 3. Focus navigation (gamepad and keyboard)

A screen opened with nothing selected is unusable on a controller.

- **Initial selection:** a `[SerializeField] Selectable _firstSelected` per panel/popup; call
  `EventSystem.current.SetSelectedGameObject(_firstSelected.gameObject)` once the screen is
  visible (end of show, or one frame after `OnPrepareShow` when `_panel` is still inactive).
- **Navigation:** `Automatic` for simple vertical/horizontal lists; `Explicit` (set
  up/down/left/right in the Inspector) for grids and mixed layouts. Check with the Scene
  view's *Visualize* button on any Selectable.
- **Focus style:** set the Selectable's *Selected* state (color tint, sprite swap or an
  outline object) distinct from *Highlighted* (hover). Do not rely on color alone.
- **Popups trap focus:** remember the selection before opening and restore it on close.

```csharp
var previous = EventSystem.current.currentSelectedGameObject;
var popup = _UIManager.OpenPopup<ConfirmPopup>();
popup.Setup(data);
popup.OnClosed += () => EventSystem.current.SetSelectedGameObject(previous);
```

- **Mouse and gamepad coexist:** do not clear the selection when the pointer moves; when the
  player presses a direction with nothing selected, reselect `_firstSelected`.
- The EventSystem needs `InputSystemUIInputModule` when Active Input Handling is the new
  Input System (`unity-input-system`).

## 4. Screen flow on the `UIManager` stacks

Model screens as a stack, not as `isPaused`/`inSettings` flags. `UIManager` already has one:

| Need | Call |
|---|---|
| Open a full screen, remember the previous one | `UIManager.Instance.ShowPanel<SettingsPanel>(p => p.Setup(data))` |
| Back from that screen | `HidePanel<SettingsPanel>(rollback: true)`, or `Close<T>()` inside the panel |
| Dialog over a screen | `OpenPopup<ConfirmPopup>()`; `rollback: true` to reopen the previous popup after it |
| Close a dialog | `popup.Close()`, never `SetActive(false)` |

- **One back action** (Android back / Escape / gamepad East) handled in one place, usually
  `UIController`: close the top popup if one is open, otherwise hide the top panel with
  rollback. Use the project's `UIManager` method for this if it has one; otherwise add it
  there, not per panel.
- **Pause:** the pause panel sets `Time.timeScale = 0` through the game flow (intent to
  `UIController` → `GameManager`), not inside the view. `AAPanel`/`AAPopup` fades use
  unscaled time, so menus still animate.
- Pass data in the `ShowPanel` init callback; refresh in `OnPrepareShow()`, not `OnEnable`.

## 5. Event-driven HUD

The HUD renders data it is given; it never reads controllers every frame.

```csharp
public class HealthHudView : AAMonoBehaviour
{
    [SerializeField] private Image _fill;
    [SerializeField] private TMP_Text _label;

    public void Render(int current, int max)
    {
        _fill.fillAmount = max > 0 ? (float)current / max : 0f;
        _label.SetText("{0}/{1}", current, max);   // no string allocation
    }
}

public class HudPresenter : AAMonoBehaviour
{
    [SerializeField] private HealthChangedEventChannel _healthChanged;  // ScriptableObject channel
    [SerializeField] private HealthHudView _healthView;

    protected override void RegisterEvent()
    {
        base.RegisterEvent();
        _healthChanged.OnRaised += _healthView.Render;
    }

    protected override void UnregisterEvent()
    {
        base.UnregisterEvent();
        _healthChanged.OnRaised -= _healthView.Render;
    }
}
```

Use the project's existing event-channel type; the channel name above is illustrative. Push
the initial value when the HUD opens (gameplay raises it in `PostEvent`, or the presenter
reads a read-only state interface once).

## Performance notes

- Split frequently changing HUD elements (timers, counters) into their own Canvas; any
  change rebuilds every graphic in the same Canvas.
- Turn off `Raycast Target` on images and text that are not clickable.
- Hide with `CanvasGroup` (alpha, interactable, blocksRaycasts) rather than toggling large
  hierarchies; pool list items.

## Pitfalls

- **Pixel positions for one resolution** (`anchoredPosition = new Vector2(640, 360)`).
- **Different `CanvasScaler` settings per prefab**, so screens scale inconsistently.
- **HUD under the notch** or the home indicator; no `SafeAreaFitter`.
- **Nothing selected on open**, or navigation that dead-ends; the gamepad does nothing.
- **Boolean flag menus** instead of the `UIManager` stacks; "back" breaks after two levels.
- **`SetActive(false)` on an `AAPanel` root or an `AAPopup`**: breaks registration and the stack.
- **Polling in `Update`** (`_fill.fillAmount = player.Hp / player.MaxHp`) and string
  interpolation per frame.
- **Fixed-width buttons sized to English**; translations clip. Use `ContentSizeFitter` /
  layout groups and TMP auto-size with sensible min/max.
- **Tiny fonts and touch targets**: keep touch targets ≥ ~9 mm (about 100 px at 1080 width).

## References

- `references/layout-and-flow.md`: scaling per orientation, safe-area math, full focus and
  stack rules, world-space and diegetic UI, accessibility, localization-ready layout.
- Related: `game-ui-design` (what to show and how it reads), `unity:ui-ugui`, `unity:ui-uitk`,
  `unity:localization`, `unity:optimize-text-mesh-pro`, `unity-input-system`, `game-feel`.

## Source

Adapted from `skills/disciplines/game-ui-ux` in
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
Apache License 2.0; see `LICENSE` and `NOTICE` in this folder. Changes: Unity uGUI only,
screen stack mapped to `UIManager`/`AAPanel`/`AAPopup`, code rewritten for `AAMonoBehaviour`,
Godot and other-engine material removed.
