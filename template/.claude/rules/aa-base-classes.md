---
paths:
  - "Assets/**/*.cs"
---

# AA Base Classes — `AAMonoBehaviour` and `AAMonoSingleton<T>`

Facts below come from the base class source. Before relying on a detail, open the
project's own copy (`Assets/**/AAMonoBehaviour.cs`, `Assets/**/AAMonoSingleton.cs`):
`AAMonoSingleton` exists in more than one variant across projects.

## 1. `AAMonoBehaviour` call order

| Unity message | AA hook it calls | Put here |
|---|---|---|
| `Reset` (Editor only: add component / Reset menu) | `LoadComponents()`, `ResetValue()` | Auto-fill `[SerializeField]` refs on this GameObject at edit time |
| `Awake` | — (virtual, empty) | Own state only; never touch other objects or singletons |
| `OnEnable` | `RegisterEvent()` | Subscriptions |
| `Start` | `InitInstance()`, then `PostEvent()` | Cache singletons and cross-object refs; then raise initial events |
| `OnDisable` | `UnregisterEvent()` | Mirror of every `RegisterEvent` subscription |
| `OnDestroy` | `DOTween.Kill(this)` | Release what `OnDisable` did not |
| manual `Initialize()` / `Dispose()` | `RegisterEvent()` / `UnregisterEvent()` | Objects whose subscriptions are driven by an owner, not by enable state |

Rules:

- **Override the hooks, not the Unity messages.** If you must override `Awake`, `OnEnable`,
  `Start`, `OnDisable`, `OnDestroy` or `Reset`, call `base.X()` — without it the hooks
  above silently stop running (e.g. `OnEnable` without base → `RegisterEvent` never runs).
- **No empty overrides.** Override a hook only when it has logic.
- **The first `RegisterEvent` runs before `InitInstance`.** Fields cached in `InitInstance`
  are still null on the first `OnEnable`. In `RegisterEvent` use serialized refs,
  ScriptableObject event channels, or `X.Instance` directly — never an `InitInstance` cache.
  `X.Instance` is only safe there when the singleton is created earlier (persistent from the
  bootstrap scene, or an earlier `[DefaultExecutionOrder]`); see section 2.
- **`UnregisterEvent` may run after a singleton is gone** (scene unload, app quit). Guard
  singleton unsubscription with `X.RequestInstance`; this is a legitimate null state.
- **Do not call `Initialize()` on an enabled object** — `OnEnable` already registered, so it
  subscribes twice. Pair every `Initialize()` with `Dispose()`.
- **`LoadComponents()` never runs at runtime** and does not re-run on components already in a
  scene. After adding a ref there, re-run Reset from the component menu or assign it in the
  Inspector.
- **`DOTween.Kill(this)` only kills tweens whose target is this component.**
  `transform.DOMove(...)` targets the Transform and survives destroy — add
  `.SetLink(gameObject)` (or `.SetTarget(this)`), and kill stored tween handles in
  `OnDisable` when the object can be disabled mid-tween.

## 2. `AAMonoSingleton<T>`

- `Instance` is assigned in the singleton's own `Awake`. Before that, after it is destroyed,
  or when it is not in the scene, `Instance` is null in the strict variant. Another variant
  (some projects) falls back to `FindFirstObjectByType` and then creates a "Temp Instance"
  GameObject. Never rely on either: place every singleton explicitly in a scene, normally
  the bootstrap/first scene with `_isPersistent` on.
- Other objects may run `Awake`/`OnEnable` before the singleton's `Awake`. Access singletons
  from `InitInstance` (Start), or give the manager an earlier `[DefaultExecutionOrder]`.
- **Subclass `Awake`:** `base.Awake()` destroys a duplicate with `DestroyImmediate` and
  returns, but the subclass code after it still runs. Write:

  ```csharp
  protected override void Awake()
  {
      base.Awake();
      if (_instance != this) return; // duplicate was destroyed
      // init
  }
  ```

- **Subclass `OnDestroy` must call `base.OnDestroy()`** — it clears `_instance`. The
  singleton's `OnDestroy` does not call `AAMonoBehaviour.OnDestroy`, so `DOTween.Kill(this)`
  does not run for singletons: kill their tweens explicitly.
- **Do not declare `OnApplicationQuit` in a subclass.** The base handler is private; a
  subclass method of the same name replaces it and `_instance` / `_shuttingDown` are never
  set. Use `OnDestroy` or `Application.quitting` instead.
- `_isPersistent` calls `DontDestroyOnLoad`, which only works on a root GameObject — keep
  persistent singletons at the scene root.
- Singletons are for managers and services, not for game state (see `gameplay-code.md`).

## 3. Enter Play Mode without domain reload

These projects enable Enter Play Mode Options with domain reload disabled, so static fields
keep their values between Play sessions in the Editor. `_shuttingDown` stays `true` after
the first exit in variants that never reset it. Reset your own statics with:

```csharp
[RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
private static void ResetStatics() { _cache = null; }
```
