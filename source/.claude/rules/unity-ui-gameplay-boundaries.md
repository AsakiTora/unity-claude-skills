---
paths:
  - "**/*.cs"
---

# Unity UI and Gameplay Boundaries

- Panels and views render supplied data and emit user intent; they must not own or directly mutate gameplay state.
- UI must not access controller singletons, locate gameplay objects, or read controller `[SerializeField]` values.
- Route UI actions through a coordinator, presenter, command interface, or event. The coordinator may invoke an appropriate controller or gameplay service.
- Views emit intent to `UIController`. UI game intent continues through `GameManager`, then `GameController` coordinates the relevant gameplay controller.
- `UIController` may use independent managers directly for UI concerns; those calls must not be routed through `GameManager`.
- Supply display data through immutable view data, a read-only state interface, or explicit `Render`/`Refresh` methods. Do not poll controllers every frame unless profiling establishes a real requirement.
- Keep persistent domain data in a dedicated model or service, not in a panel and not automatically in a controller.
- Subscribe in `OnEnable` and unsubscribe the same handlers in `OnDisable`, or use another explicitly paired lifecycle boundary.
- A direct panel-to-controller reference is permitted only for a documented, short-lived prototype. Production code must introduce the boundary before the feature is extended.

## Generic Example

```csharp
// Correct: the panel expresses intent and receives view data.
public event Action ActionRequested;
public void Render(ViewData data) => _valueText.text = data.Value.ToString();

// Incorrect: the panel performs gameplay directly.
FeatureController.Instance.Execute();
```
