---
paths:
  - "Assets/**/*.cs"
---

# Null Policy: SerializeField vs Runtime

## `[SerializeField]` / Inspector refs (required wiring)

Wire the reference in the Inspector. Do NOT paper over a missing assignment with `if (x != null)`, `Find*`, or `Camera.main` fallbacks.

**Incorrect**

```csharp
[SerializeField] private Camera _camera;

if (_camera == null) _camera = Camera.main;
if (_camera == null) return;
```

**Correct**

```csharp
[SerializeField] private Camera _camera;
// Inspector assigns _camera. Use it directly.
_camera.fieldOfView = fov;
```

## Runtime-created / optional state

If a field is assigned only at runtime (cache, tween handle, pending target, optional listener), design the flow so `null` is a valid state and does not break gameplay — skip that branch, keep the rest of the loop running.

**Correct**

```csharp
private Coroutine _moveRoutine; // set only while moving

private void KillMove()
{
    if (_moveRoutine == null) return; // no active move — fine, continue
    StopCoroutine(_moveRoutine);
    _moveRoutine = null;
}
```

Do not use this pattern for required scene refs that should have been serialized.

Same-hierarchy wiring rules (SerializeField vs Find* vs GetComponent): see `unity-component-wiring.md`.
