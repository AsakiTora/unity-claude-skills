---
paths:
  - "**/*.cs"
---

# Unity Low-Level Dependency Boundaries

- A low-level module must not read state from, invoke, or locate a higher-level controller through `Singleton.Instance`, `Find*`, service locators, or hidden static access.
- Higher-level code owns orchestration: a coordinator/controller may consume a low-level module, but the low-level module must not depend back on it.
- Keep a value in the module that owns its meaning. Put module-specific settings in that module or an injected config; keep domain state outside low-level input and infrastructure modules.
- Communicate upward through return values, immutable state snapshots, commands, or events. Inject a narrow interface only when the lower-level module genuinely requires a capability.
- Never expose a `[SerializeField]` merely so another module can reach into the component. Prefer private serialized configuration plus a deliberate read-only API, config asset, or view/state model.
- Treat direct singleton access as an application-boundary convenience, not the default dependency mechanism. Existing singleton caching rules apply only after direct access is architecturally justified.
- `GameManager` is the single entry point for global lifecycle and game intent. It must not reference concrete gameplay or UI controllers.
- `GameController` coordinates gameplay controllers in one scene. `UIController` coordinates panels, popups, and UI flow.
- `AudioManager`, `ResourceManager`, `DataManager`, and `GestureManager` are independent managers; do not route them through `GameManager`.
- For standalone systems outside the `AA` lifecycle, unsubscribe events explicitly and protect shared static state when background-thread access is possible.

## Generic Example

```csharp
// Correct: higher-level code consumes a lower-level module.
ModuleState state = _module.Read();
if (_domainState.CanExecute) Execute(state.Value);

// Incorrect: the lower-level module reaches upward.
bool canExecute = FeatureController.Instance.CanExecute;
```
