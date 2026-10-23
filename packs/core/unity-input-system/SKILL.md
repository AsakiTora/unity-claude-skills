---
name: unity-input-system
description: "Wires touch and pointer input for Unity 6 mobile games: picks the right API (EventSystem pointer handlers on UI and world objects, EnhancedTouch for multi-touch and gestures, Input Actions or PlayerInput, legacy Input), checks Active Input Handling, blocks world input over UI, and sets tap, hold, drag and pinch thresholds in the Inspector on AAMonoBehaviour. Use when adding taps, drags, swipes, pinch zoom, a .inputactions asset, PlayerInput or controller support, or fixing input that fires through UI. Not for UI layout, use unity:ui-ugui."
argument-hint: "[interaction, e.g. 'drag pieces' or 'pinch zoom']"
user-invocable: true
---

# Unity Input (touch first, Input System package)

Mobile touch games: almost every interaction is a pointer going down, moving and coming up.
Pick **one** API per interaction, keep UI from leaking taps into the world, put thresholds in
the Inspector (`no-hardcoding.md`), subscribe in `RegisterEvent`/unsubscribe in `UnregisterEvent`.

## When to use / when not

- Use for: tap, hold, drag, swipe, pinch, tap-on-object, input bleeding through UI, action
  assets, `PlayerInput`, keyboard/gamepad, `InvalidOperationException` from `UnityEngine.Input`.
- Not for: UI layout (`unity:ui-ugui`), what the object does with the input, tap juice (`game-feel`).

## 1. Check Active Input Handling first

Project Settings → Player → Other Settings → *Active Input Handling*; on disk it is
`activeInputHandler` in `ProjectSettings/ProjectSettings.asset` (0 = Old, 1 = New, 2 = Both).
Changing it prompts an Editor restart.

| Setting | Works | Breaks |
|---|---|---|
| Input Manager (Old) | `Input.*`, `StandaloneInputModule`, Lean Touch | Everything in `UnityEngine.InputSystem`: no devices, `Pointer.current`/`Touchscreen.current` are null, `PlayerInput` and `InputSystemUIInputModule` get nothing |
| Input System Package (New) | Input System, EnhancedTouch, `InputSystemUIInputModule`, recent Lean Touch | Any `Input.GetMouseButton`/`GetTouch`/`GetAxis` throws `InvalidOperationException`; so does `StandaloneInputModule` (use *Replace with InputSystemUIInputModule* on the EventSystem); old third-party plugins |
| Both | Everything | Nothing crashes, but two code paths can both react to one tap; the EventSystem still uses one module |

Most of the user's projects are on **Both**. Do not switch a project to New without first
grepping `Input\.(Get|touch|mouse)` (≈130 legacy uses exist) and checking every EventSystem.
Guard code shared across projects with `#if ENABLE_INPUT_SYSTEM` / `ENABLE_LEGACY_INPUT_MANAGER`.

## 2. Which API, when

| Need | Use | Why / notes |
|---|---|---|
| Tap/drag a **UI** element | `IPointerDownHandler`, `IPointerUpHandler`, `IPointerClickHandler`, `IBeginDragHandler`/`IDragHandler`/`IEndDragHandler` | Works under every setting; UI blocking is automatic |
| Tap/drag a **world object** (one finger per object) | Same interfaces + `Physics2DRaycaster` (2D) or `PhysicsRaycaster` (3D) on the camera + a collider on the object | The EventSystem sorts UI above world, so taps on UI never reach the object. Usually the simplest correct choice |
| Multi-touch, gestures, input anywhere on screen (camera pan, pinch zoom, draw) | **EnhancedTouch** (`Touch.onFingerDown/Move/Up`, `Touch.activeTouches`) | Finger identity, start position/time, per-finger history. Needs New or Both. Check UI blocking yourself (section 3) |
| Same action from touch + mouse + keyboard/gamepad | Input Actions with `<Pointer>/position`, `<Pointer>/press`, `<Touchscreen>/primaryTouch/...` bindings, read in code or via `PlayerInput` | Rebindable, device-agnostic. Pointer bindings only see the primary touch |
| Quick single-touch check in existing code | Legacy `Input.GetMouseButton/Down/Up`, `Input.mousePosition` | Old or Both only. On mobile it is touch **emulation of the first finger**; useless for multi-touch. Do not add new uses; follow the file's style when patching |
| Project already has Lean Touch | `LeanTouch.OnFingerDown/OnFingerTap`, `LeanFinger`, `LeanGesture` | Third-party; use it where the project does, filter fingers that started over GUI. **Never add it** to a project that lacks it |

Rule of thumb: object-level interaction → pointer handlers; screen-level or multi-finger →
EnhancedTouch; controller/keyboard support → Input Actions.

## 3. Block world input when the pointer is over UI (the common bug)

Pointer handlers on world objects need nothing. Everything else (EnhancedTouch, Input Actions,
`Input.GetMouseButtonDown`, Lean Touch) sees taps that land on buttons and must check:

- **Input System module:** `EventSystem.current.IsPointerOverGameObject(touch.touchId)` for
  an EnhancedTouch touch; no argument (= last pointer) for mouse. The module answers with
  **last frame's** UI state when called inside an input callback (`Touch.onFingerDown`,
  `action.performed`) and logs a warning. Inside callbacks, raycast UI yourself (below) or
  defer the check to `Update`.
- **Legacy module:** `IsPointerOverGameObject(Input.GetTouch(i).fingerId)` for touches,
  no argument for the mouse. `IsPointerOverGameObject()` with no id is false for touches.
- **Lean Touch:** `LeanFinger.StartedOverGui` / `IsOverGui`.

Robust in any context: raycast the UI at the finger's start position with a reused list.

```csharp
[SerializeField] private EventSystem _eventSystem;
private readonly List<RaycastResult> _uiHits = new();   // System.Collections.Generic
private PointerEventData _pointerData;

private bool IsOverUI(Vector2 screenPosition)
{
    _pointerData ??= new PointerEventData(_eventSystem);
    _pointerData.position = screenPosition;
    _uiHits.Clear();
    _eventSystem.RaycastAll(_pointerData, _uiHits);
    foreach (RaycastResult hit in _uiHits)
        if (hit.module is GraphicRaycaster) return true;  // skip Physics(2D)Raycaster hits on world objects
    return false;
}
```

Decide once, **on finger down**, per finger; re-checking on move stops drags that slide under UI.

## 4. EnhancedTouch with tap / hold / drag thresholds

`EnhancedTouchSupport.Enable()` is reference-counted: pair every `Enable` with one `Disable`.

```csharp
using System;
using UnityEngine;
using UnityEngine.InputSystem.EnhancedTouch;
using Touch = UnityEngine.InputSystem.EnhancedTouch.Touch;

public class TouchGestures : AAMonoBehaviour
{
    // + _eventSystem, _uiHits, _pointerData and IsOverUI from section 3
    [SerializeField, Min(0f)] private float _tapMaxDuration = 0.25f;     // seconds
    [SerializeField, Min(0f)] private float _holdDuration = 0.5f;        // seconds
    [SerializeField, Min(0f)] private float _dragThresholdInches = 0.08f; // ~ 0.2 cm
    [SerializeField, Min(1f)] private float _fallbackDpi = 326f;          // Screen.dpi can be 0

    public event Action<Vector2> Tapped, HoldStarted, DragStarted, Dragging, Released;

    private Finger _active;          // one-finger gestures only; pinch lives in references/advanced.md
    private bool _isDragging, _isHolding;
    private float _dragThresholdPx;

    protected override void RegisterEvent()
    {
        base.RegisterEvent();
        float dpi = Screen.dpi > 0f ? Screen.dpi : _fallbackDpi;
        _dragThresholdPx = _dragThresholdInches * dpi;
        EnhancedTouchSupport.Enable();
        Touch.onFingerDown += HandleDown;
        Touch.onFingerUp += HandleUp;
    }

    protected override void UnregisterEvent()
    {
        base.UnregisterEvent();
        Touch.onFingerDown -= HandleDown;
        Touch.onFingerUp -= HandleUp;
        EnhancedTouchSupport.Disable();
        _active = null;
    }

    private void HandleDown(Finger finger)
    {
        if (_active != null || IsOverUI(finger.screenPosition)) return;  // IsOverUI: section 3
        _active = finger;
        _isDragging = _isHolding = false;
    }

    private void Update()
    {
        if (_active == null) return;
        Touch touch = _active.currentTouch;
        if (!_isDragging && (touch.screenPosition - touch.startScreenPosition).magnitude > _dragThresholdPx)
        {
            _isDragging = true;
            DragStarted?.Invoke(touch.startScreenPosition);
        }
        if (_isDragging) { Dragging?.Invoke(touch.screenPosition); return; }
        if (!_isHolding && Time.realtimeSinceStartupAsDouble - touch.startTime >= _holdDuration)
        {
            _isHolding = true;
            HoldStarted?.Invoke(touch.screenPosition);
        }
    }

    private void HandleUp(Finger finger)
    {
        if (finger != _active) return;
        Touch touch = finger.lastTouch;     // the Ended touch
        if (!_isDragging && !_isHolding && touch.time - touch.startTime <= _tapMaxDuration)
            Tapped?.Invoke(touch.screenPosition);
        Released?.Invoke(touch.screenPosition);
        _active = null;
    }
}
```

`Touch.startTime`/`time` use the input timeline (`Time.realtimeSinceStartupAsDouble`), not
`Time.time`. In the Editor, a mouse produces no touches: call `TouchSimulation.Enable()` from an
Editor-only debug component, or test on device / Device Simulator.

## 5. Screen to world

Wire the `Camera` in the Inspector. 2D orthographic:
`cam.ScreenToWorldPoint(new Vector3(p.x, p.y, -cam.transform.position.z))`. 3D:
`cam.ScreenPointToRay(p)` + `Physics.Raycast` with a layer mask, or `Plane.Raycast` on a ground
plane. Keep the grab offset on drag. Recipes (drag, pinch, pan): `references/advanced.md`.

## 6. Input Actions and PlayerInput (controller, keyboard, editor)

Keep these for non-touch support or when an action asset already exists (projects ship
`InputSystem_Actions.inputactions` with *Player* and *UI* maps).

- **In code:** `[SerializeField] InputActionReference _tap;` then in `RegisterEvent`:
  `_tap.action.performed += HandleTap; _tap.action.Enable();`, mirrored in `UnregisterEvent`.
  Actions you reference yourself are disabled until you `Enable()` them.
- **`PlayerInput`:** enables its default map; *Send Messages* calls `On<Action>(InputValue)` on
  the same GameObject; *Invoke Unity Events* wires in the Inspector. One per scene in single-player.
- Pointer position: action type *Value*/*Pass Through*, `Vector2`, binding `<Pointer>/position`.
  Press: *Button*, `<Pointer>/press`. `<Touchscreen>/touch1/...` reaches the second finger, but
  EnhancedTouch is simpler for multi-touch.
- Buttons are edges: use `performed` or `WasPressedThisFrame()`, not `ReadValue` per frame.
- Switch maps (Player ↔ UI) instead of `if (paused)` in every handler.

Rebinding and local multiplayer are rare on mobile; see `references/advanced.md`.

## Pitfalls

- **World reacts to taps on buttons** → section 3; or move the interaction to pointer handlers.
- **Pointer handlers never fire on a world object** → no EventSystem, no `Physics(2D)Raycaster`
  on the camera, no collider, or the raycaster's event mask excludes the layer.
- **Drag starts too easily / taps register as drags** → EventSystem *Drag Threshold* is in
  pixels (default 10); on high-DPI phones raise it or scale it by `Screen.dpi`.
- **Handlers fire twice or input dies after a scene reload** → missing `-=`, unbalanced
  `EnhancedTouchSupport.Enable`/`Disable`, or an overridden `OnEnable`/`OnDisable` without
  `base.X()` so `RegisterEvent`/`UnregisterEvent` never run.
- **`InvalidOperationException` from `UnityEngine.Input`** → setting is New; see section 1.
- **One tap handled twice** (setting Both) → a legacy and a new-system handler both react;
  pick one path per interaction. Hot paths: no LINQ or new lists/`PointerEventData` per check.

## References

- `references/advanced.md` — pinch zoom and two-finger pan, swipe direction, drag-an-object
  with grab offset, Lean Touch notes, rebinding with saved overrides, local multiplayer.
- Related: `unity:ui-ugui` (EventSystem, raycast targets), `game-feel` (tap feedback),
  `/perf-profile` (input hot paths).
- Unity docs: Input System manual (`https://docs.unity3d.com/Packages/com.unity.inputsystem@1.11/manual/index.html`),
  EnhancedTouch (`.../manual/Touch.html`).

## Source

Adapted from `skills/unity/unity-input-system` in
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
Apache License 2.0 — see `LICENSE` and `NOTICE` in this folder. Changes: re-centered on
mobile touch/pointer input (API decision table, Active Input Handling, UI blocking,
EnhancedTouch gestures), code rewritten for `AAMonoBehaviour`, values moved to the Inspector,
rebinding and local multiplayer trimmed into `references/advanced.md`, other-engine links removed.
