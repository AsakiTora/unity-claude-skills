---
paths:
  - "Assets/**/*.cs"
---

# No Hardcoding — Config in Inspector, Constants in Static Classes

Do not bury magic numbers, magic strings, easing formulas, durations, layer names, or button ids as literals inside `MonoBehaviour` / `AAMonoBehaviour` methods.

Use Unity’s authoring model: if a designer or you might tweak it, it belongs in the **Inspector** (or a ScriptableObject). If it is a true fixed project constant, it belongs in a **dedicated non-Mono static/const holder** — not scattered across Mono classes, and not as `static` helpers on the Mono type itself (see `no-static-mono-methods.md`).

---

## 1. Tunable values → full Inspector / ScriptableObject config

Anything that can change feel, timing, balance, or presentation without a code change must be serialized.

Prefer Unity-native types when they fit:

| Need | Prefer |
|---|---|
| Duration, speed, distance, FOV | `[SerializeField] float` / `Min` / `Range` |
| Ease / interpolation shape | `[SerializeField] AnimationCurve` (not a hand-written cubic in code) |
| Color, gradient | `[SerializeField] Color` / `Gradient` |
| Shared balance across many objects | `ScriptableObject` config asset |
| Scene object links | `[SerializeField]` refs (see `unity-component-wiring.md`) |

Expose a **complete** config surface for that feature — do not leave half the knobs as literals “for later”.

**Incorrect**

```csharp
public class SomeMover : AAMonoBehaviour
{
    private IEnumerator Move(Transform target, Vector3 end)
    {
        float t = 0f;
        while (t < 1f)
        {
            t += Time.deltaTime / 0.6f; // magic duration
            float eased = t < 0.5f ? 4f * t * t * t : 1f - Mathf.Pow(-2f * t + 2f, 3f) / 2f; // magic ease
            target.position = Vector3.LerpUnclamped(start, end, eased);
            yield return null;
        }
    }
}
```

**Correct**

```csharp
public class SomeMover : AAMonoBehaviour
{
    [SerializeField, Min(0.01f)] private float _moveDuration = 0.6f;
    [SerializeField] private AnimationCurve _moveEase = AnimationCurve.EaseInOut(0f, 0f, 1f, 1f);

    private IEnumerator Move(Transform target, Vector3 end)
    {
        float t = 0f;
        while (t < 1f)
        {
            t += Time.deltaTime / _moveDuration;
            float eased = _moveEase.Evaluate(Mathf.Clamp01(t));
            target.position = Vector3.LerpUnclamped(start, end, eased);
            yield return null;
        }
    }
}
```

---

## 2. True fixed constants → dedicated static / const classes

If the value is a **project-wide fixed constant** (never tuned per instance in Inspector), do **not** inline it in gameplay methods and do **not** hang it on a Mono class.

Create (or extend) a plain C# static holder class for that category of constants.

Valid C# forms:

```csharp
public static class UiIds
{
    public const string NameButton = "Abc";
    public const int SlotCount = 1;
}

public static class AnimHashes
{
    public static readonly int IsOpen = Animator.StringToHash("IsOpen");
}
```

Notes:

- Prefer `const` for compile-time literals (`string`, `int`, `float`, …).
- Prefer `static readonly` when the value needs a runtime initializer (e.g. `Animator.StringToHash`).
- Group by domain (`UiIds`, `SceneNames`, `PlayerPrefsKeys`, `LayerNames`, …) — one concern per class.
- Mono scripts **read** these holders; they do not declare their own `public static string` / `const` fields for the same purpose.

**Incorrect**

```csharp
public class SomePanel : AAMonoBehaviour
{
    public static string NameButton = "Abc"; // static data on Mono — forbidden

    void Bind()
    {
        _button.name = "Abc"; // literal scattered in method
    }
}
```

**Correct**

```csharp
public static class UiIds
{
    public const string NameButton = "Abc";
}

public class SomePanel : AAMonoBehaviour
{
    void Bind()
    {
        _button.name = UiIds.NameButton;
    }
}
```

---

## 3. Decision checklist

1. **Will someone tweak this in Play Mode / Inspector / a data asset?**  
   → `[SerializeField]` on the component, or a `ScriptableObject` field. Use Unity types (`AnimationCurve`, `Color`, …) when they replace formulas.
2. **Is it a fixed id / key / compile-time constant shared by many scripts?**  
   → Dedicated `static` / `const` holder class (non-Mono).
3. **Am I about to type `0.6f`, `"Play"`, `4f * x * x * x`, or layer `8` inside a method?**  
   → STOP. Route to (1) or (2).
4. **Am I putting `public static` / `const` fields on a MonoBehaviour?**  
   → FORBIDDEN. Move to a holder class (`no-static-mono-methods.md`).

---

## 4. One-sentence summary

**Tunable → Inspector/ScriptableObject. Fixed → dedicated const/static holder. Never magic literals inside Mono methods.**
