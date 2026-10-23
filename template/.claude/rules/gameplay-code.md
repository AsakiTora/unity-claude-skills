---
paths:
  - "Assets/**/*Gameplay*.cs"
  - "Assets/**/Gameplay/**"
  - "Assets/**/*Character*.cs"
  - "Assets/**/*Combat*.cs"
---

# Gameplay Code Rules

- ALL gameplay values MUST come from external config/data files, NEVER hardcoded
- Use delta time for ALL time-dependent calculations (frame-rate independence)
- NO direct references to UI code — use events (C# events, ScriptableObject event channels) for cross-system communication
- Every gameplay system must implement a clear interface
- State machines must have explicit transition tables with documented states
- Write unit tests for all gameplay logic — separate logic from presentation
- Document which design doc each feature implements in code comments
- No static singletons for game state — use dependency injection

## Examples

**Correct** (data-driven):

```csharp
[SerializeField] private CombatConfig _config; // ScriptableObject

private void Update()
{
    float damage = _config.BaseDamage;
    float step = _stats.MovementSpeed * Time.deltaTime;
}
```

**Incorrect** (hardcoded):

```csharp
private void Update()
{
    float damage = 25f; // VIOLATION: hardcoded gameplay value
    float step = 5f;    // VIOLATION: not from config, not using Time.deltaTime
}
```
