---
paths:
  - "Assets/**/*.cs"
---

# Singleton Access — Cache via InitInstance

When a class uses a singleton’s `.Instance` **two or more times**, do not keep writing `SomeSingleton.Instance` at every call site.

1. Declare a private field for that singleton type.
2. Assign it once in `InitInstance` (the `AAMonoBehaviour` hook that runs from `Start`).
3. Use the field everywhere else in that class.

One-off use of `.Instance` in a single place is allowed. Crossing two uses of the **same** singleton type in that class triggers this rule.

---

## Incorrect

```csharp
public class FeatureController : AAMonoBehaviour
{
    private void EnterModeA()
    {
        FeatureManager.Instance.SetFeatureActive(false);
        // ...
    }

    private void EnterModeB(Action onArrived)
    {
        FeatureManager.Instance.SetFeatureActive(false); // 2nd+ use — cache it
        // ...
    }

    private void FinishEnterModeB(Action onArrived)
    {
        FeatureManager.Instance.SetFeatureActive(true); // still raw Instance
        // ...
    }
}
```

---

## Correct

```csharp
public class FeatureController : AAMonoBehaviour
{
    private FeatureManager _featureManager;

    protected override void InitInstance()
    {
        base.InitInstance();
        _featureManager = FeatureManager.Instance;
    }

    private void EnterModeA()
    {
        _featureManager.SetFeatureActive(false);
        // ...
    }

    private void FinishEnterModeB(Action onArrived)
    {
        _featureManager.SetFeatureActive(true);
        // ...
    }
}
```

---

## Rules of thumb

- Count usages **per singleton type** inside the class (including methods, lambdas, nested local functions).
- The cached field is still null during the first `RegisterEvent` (it runs in `OnEnable`, before `InitInstance`). Do not use it there — see `aa-base-classes.md`.
- Field naming: `_camelCase` of the type or role (`_featureManager`, `_gameManager`, `_uiManager`).
- Always call `base.InitInstance()` first when overriding.
- Do **not** re-fetch via `.Instance` later as a fallback (`_x ??= Type.Instance`) unless there is a documented lifecycle reason — prefer assigning once in `InitInstance`.
- Non-`AAMonoBehaviour` callers: use an equivalent one-time init method (`Awake`/`Start`) and the same field pattern; prefer migrating to `AAMonoBehaviour` when in project gameplay/UI code.
- This does **not** make the field a SerializeField — singletons are resolved at runtime, not dragged in the Inspector.

---

## One-sentence summary

**2+ `.Instance` hits on the same singleton in one class → private field + assign in `InitInstance`, then use the field.**
