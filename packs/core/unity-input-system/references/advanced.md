# Touch recipes, rebinding and local multiplayer

Depth for `unity-input-system`. Touch recipes first (what these mobile games need); rebinding
and local multiplayer at the end (rarely needed on mobile). APIs: `com.unity.inputsystem` 1.x
on Unity 6.0, uGUI EventSystem. Thresholds go in `[SerializeField]` fields; components inherit
`AAMonoBehaviour` and pair every subscription in `RegisterEvent` / `UnregisterEvent`.

## Drag a world object with pointer handlers (grab offset)

Needs an EventSystem, a `Physics2DRaycaster`/`PhysicsRaycaster` on the camera and a collider
on the object. UI on top blocks it automatically. The press camera comes from the event, so a
pooled prefab needs no camera wiring.

```csharp
using UnityEngine;
using UnityEngine.EventSystems;

public class DraggablePiece : AAMonoBehaviour, IBeginDragHandler, IDragHandler, IEndDragHandler
{
    [SerializeField] private Rigidbody2D _body;   // move through physics if the piece has one

    private Vector3 _grabOffset;
    private int? _dragPointerId;                  // null = not dragging; ignores a second finger

    public void OnBeginDrag(PointerEventData e)
    {
        if (_dragPointerId.HasValue) return;
        _dragPointerId = e.pointerId;
        _grabOffset = transform.position - ToWorld(e);
    }

    public void OnDrag(PointerEventData e)
    {
        if (e.pointerId != _dragPointerId) return;
        _body.MovePosition(ToWorld(e) + _grabOffset);
    }

    public void OnEndDrag(PointerEventData e)
    {
        if (e.pointerId == _dragPointerId) _dragPointerId = null;
    }

    private Vector3 ToWorld(PointerEventData e)
    {
        Camera cam = e.pressEventCamera;
        Vector3 screen = e.position;
        screen.z = transform.position.z - cam.transform.position.z;  // depth of the piece (camera looks down +Z)
        return cam.ScreenToWorldPoint(screen);
    }

    protected override void UnregisterEvent()
    {
        base.UnregisterEvent();
        _dragPointerId = null;   // disabled mid-drag: OnEndDrag never comes
    }
}
```

- Drag starts after the EventSystem *Drag Threshold* (pixels). `IPointerClickHandler` still
  fires after a short drag on the same object; check `e.dragging` or `e.IsPointerMoving()` if a
  drag must not count as a click.
- For a tap that should feel instant use `IPointerDownHandler`; `Click` waits for the release.
- Without a Rigidbody, set `transform.position` instead of `MovePosition`.

## Pinch zoom and two-finger pan (orthographic camera, EnhancedTouch)

Zooms around the pinch midpoint and pans with the fingers in one step: the world point that
was under the previous midpoint is moved back under the current midpoint.

```csharp
using UnityEngine;
using UnityEngine.InputSystem.EnhancedTouch;
using Touch = UnityEngine.InputSystem.EnhancedTouch.Touch;

public class PinchZoomCamera : AAMonoBehaviour
{
    [SerializeField] private Camera _camera;
    [SerializeField, Min(0.01f)] private float _minSize = 3f;
    [SerializeField, Min(0.01f)] private float _maxSize = 12f;
    [SerializeField, Min(1f)] private float _minFingerDistancePx = 20f;

    protected override void RegisterEvent()
    {
        base.RegisterEvent();
        EnhancedTouchSupport.Enable();
    }

    protected override void UnregisterEvent()
    {
        base.UnregisterEvent();
        EnhancedTouchSupport.Disable();
    }

    private void LateUpdate()
    {
        var touches = Touch.activeTouches;
        if (touches.Count != 2) return;
        Touch a = touches[0];
        Touch b = touches[1];
        Vector2 aPrev = a.screenPosition - a.delta;
        Vector2 bPrev = b.screenPosition - b.delta;
        float prevDistance = Vector2.Distance(aPrev, bPrev);
        if (prevDistance < _minFingerDistancePx) return;

        Vector3 anchorBefore = _camera.ScreenToWorldPoint((aPrev + bPrev) * 0.5f);
        float ratio = prevDistance / Vector2.Distance(a.screenPosition, b.screenPosition);
        _camera.orthographicSize = Mathf.Clamp(_camera.orthographicSize * ratio, _minSize, _maxSize);
        Vector3 anchorAfter = _camera.ScreenToWorldPoint((a.screenPosition + b.screenPosition) * 0.5f);
        _camera.transform.position += anchorBefore - anchorAfter;
    }
}
```

- Skip the gesture when either finger started over UI (record it on `Touch.onFingerDown`, see
  SKILL.md section 3).
- Perspective camera: change distance or FOV by the same ratio and pan by intersecting both
  midpoints with a ground `Plane` instead of `ScreenToWorldPoint`.
- Clamp the camera position to the level bounds after panning.
- One-finger drag and pinch on the same screen: when the second finger lands, cancel the
  one-finger drag (do not let it jump when a finger lifts).

## Swipe

On finger up, `delta = touch.screenPosition - touch.startScreenPosition` and
`duration = touch.time - touch.startTime`. It is a swipe when
`delta.magnitude >= _swipeMinInches * dpi` and `duration <= _swipeMaxDuration` (both
`[SerializeField]`, dpi with the same `Screen.dpi` fallback as the tap example). Direction =
the larger axis of `delta` (or `Vector2.SignedAngle` for 8 directions). Raise one event per
swipe; do not fire from `Update` while the finger is still moving unless the design asks for it.

## Legacy multi-touch (existing code only)

Under Old or Both: `Input.touchCount`, `Input.GetTouch(i)` with `fingerId`, `phase`,
`deltaPosition`. `Input.GetMouseButton(0)` on a phone follows only the first finger
(`Input.simulateMouseWithTouches`). Patch legacy files in their own style; write new
multi-touch code with EnhancedTouch.

## Lean Touch (only where the project already uses it)

- A `LeanTouch` component must exist in the scene; it raises static events such as
  `LeanTouch.OnFingerDown`, `OnFingerUp`, `OnFingerTap` with a `LeanFinger`. Subscribe in
  `RegisterEvent`, unsubscribe in `UnregisterEvent`.
- Filter UI with `finger.StartedOverGui` / `finger.IsOverGui`, or use the project's existing
  `LeanFingerFilter` settings (*Ignore Started Over Gui*).
- Gestures: `LeanGesture` helpers (pinch scale, screen delta, twist) over a finger list.
- Open the project's copy before relying on a signature; versions differ. Never add Lean Touch
  to a project that lacks it.

## Rebinding (keyboard/gamepad builds only)

`PerformInteractiveRebinding` listens for the next control and stores it as a **binding
override**; the asset on disk is unchanged.

```csharp
private InputActionRebindingExtensions.RebindingOperation _rebind;

public void StartRebind(InputAction action, int bindingIndex)
{
    action.Disable();                                         // rebinding an enabled action throws
    _rebind = action.PerformInteractiveRebinding(bindingIndex)
        .WithControlsExcluding("<Pointer>/position")         // ignore noisy controls
        .WithCancelingThrough("<Keyboard>/escape")
        .OnMatchWaitForAnother(0.1f)
        .OnComplete(op => FinishRebind(action))
        .OnCancel(op => FinishRebind(action))
        .Start();
}

private void FinishRebind(InputAction action)
{
    _rebind.Dispose();                                        // always dispose, or it keeps listening
    _rebind = null;
    action.Enable();
    PlayerPrefs.SetString(InputKeys.Rebinds, action.actionMap.asset.SaveBindingOverridesAsJson());
}
```

- Load at startup: `asset.LoadBindingOverridesFromJson(PlayerPrefs.GetString(InputKeys.Rebinds))`
  when the key exists. Keep the key in a static constants class (`no-hardcoding.md`).
- Display text: `action.GetBindingDisplayString(bindingIndex)`. Reset:
  `action.RemoveBindingOverride(bindingIndex)` or `asset.RemoveAllBindingOverrides()`.
- Composite bindings (WASD) have one index per part; rebind the parts, not the composite root.
- Dispose a running operation in `UnregisterEvent` if the screen can close mid-rebind.

## Local multiplayer (rare on mobile)

Add a `PlayerInputManager` and a player prefab with a `PlayerInput`; the manager spawns one
player per joining device (*Join Behavior*: on button press, on action, or manual `JoinPlayer`).
`PlayerInputManager.instance` is set in the manager's `Awake`, so subscribe to
`onPlayerJoined` / `onPlayerLeft` in `RegisterEvent` only when the manager is created earlier
(see `aa-base-classes.md`), and guard the unsubscribe in `UnregisterEvent` for scene unload.
Each `PlayerInput` owns its paired devices (`player.playerIndex`, `player.devices`). Per-player
UI needs a `MultiplayerEventSystem` per player. Shared-screen touch games do not need any of
this: track fingers with EnhancedTouch instead.
