# Unity Feasibility and Boundaries

Read this reference while preparing the feasibility brief and final verification.

## Context routing

Map the system to a Unity concern: combat/collision to Physics; HUD and menus to
UI; AI to Navigation/Scripting; animation to Animation; multiplayer to
Networking; input to Input; save/load to Core; rendering and VFX to Rendering;
audio to Audio. Read only the matching engine module reference, relevant breaking
changes, and applicable ADRs. Mark unavailable or version-uncertain capabilities
as knowledge gaps rather than assumptions.

## Architecture boundaries

- `GameManager` owns overall lifecycle and intent dispatch, not concrete gameplay
  or UI controllers.
- `GameController` coordinates scene gameplay controllers; `UIController`
  coordinates panels, popups, and UI flow.
- Audio, resource, data, and gesture managers remain independent peers.
- High-level orchestration may consume low-level modules. Low-level modules must
  not reach upward through singletons, object searches, service locators, hidden
  static state, or another component's serialized fields.
- Module configuration belongs to the module or an injected config. Domain state
  belongs to an explicit model, state object, controller, or service.
- Communicate through minimal interfaces, commands, events, immutable snapshots,
  or return values. Record implementation choices as ADR candidates.

## UI boundary

Views render prepared data and emit user intent. They do not own gameplay state,
call gameplay-controller singletons, or poll controllers each frame without
profiling evidence. Route UI intent through `UIController`; route game intent to
the application/gameplay boundary. Require symmetric event subscription lifecycle.

## Standalone systems

Libraries outside the AA framework must remain decoupled from `AAMonoBehaviour`,
`AAMonoSingleton<T>`, and `AAPanel`. Require explicit unsubscribe/disposal and
synchronize shared static data when worker threads or asynchronous work may access
it.

The GDD should specify these ownership and communication contracts without choosing
concrete classes unless an approved ADR already owns that decision.
