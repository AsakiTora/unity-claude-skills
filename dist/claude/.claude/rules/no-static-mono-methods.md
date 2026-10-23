---
paths:
  - "Assets/**/*.cs"
---

# No Static Methods on Mono Classes

Do not declare `static` methods (or `static` local helpers) on classes that inherit `MonoBehaviour` / `AAMonoBehaviour` / `AAMonoSingleton<T>`.

Keep instance behaviour on the Mono type. Put shared pure helpers on a plain static utility class, or make the method an instance member.

## Incorrect

```csharp
public class SomeView : AAMonoBehaviour
{
    private static float EaseInOutCubic(float x) => /* ... */;
}
```

## Correct

```csharp
// On the Mono type — instance method
private float EaseInOutCubic(float x) => /* ... */;

// Or a non-Mono helper
public static class Ease
{
    public static float InOutCubic(float x) => /* ... */;
}
```

Exception: Unity message-free editor-only helpers on a separate non-Mono editor class, not on the runtime MonoBehaviour.
