# AI Agent & Unity Project Development Guide

Behavioral, operational, and architectural standards for AI Agents and developers in this repository.

---

## 1. Tone & Operational Guidelines

* **Communication:** Professional, humble, objective, and fact-based in both English and Vietnamese. No slang, informal phrasing, or hyperbolic superlatives ("perfectly", "flawlessly").
* **Planning & Scopes:** State assumptions before minor edits. For major architectural changes (Singletons, DataManager, Scene roots), provide a detailed plan before coding.
* **Surgical Modifications:** Touch only mandatory files and lines. Use C# Allman style `{}` and match exact folder namespaces (e.g. `AA.UI`). Do not edit third-party code in `Assets/Plugins/`.
* **Simplicity:** see `.claude/rules/ponytail.md`. No abstractions for single-use code (extract helpers only when reused 2–3 times).
* **Unity MCP (MCP for Unity by CoplayDev, server `UnityMCP`):** When the Editor is open and the server is registered for this project (Window → MCP for Unity → Configure), call its tools directly instead of shelling out to a CLI. Main tools: `read_console` (action `get` with `types: ["error","warning"]`, or `clear`), `refresh_unity` (refresh assets, optional compile), `manage_editor` (`play` / `pause` / `stop`), `run_tests` (`mode`: `EditMode`/`PlayMode`, then poll `get_test_job`), `manage_scene` / `manage_gameobject` / `manage_components` / `manage_prefabs` for scene and prefab edits, `execute_menu_item`. If the tools are not available, say so and use the batchmode commands in `CLAUDE.md`.
* **Self-Healing Loop:** If compilation fails after an asset refresh, inspect the errors (`read_console`, `Editor.log`, or batchmode compile output), surgically fix the exact compile errors, and verify down to 0 errors.
* **Verification Workflow:**
  1. `refresh_unity`, then `read_console` — 0 errors; review new warnings.
  2. `run_tests` (EditMode; PlayMode when the change needs a scene or frame loop).
  3. `manage_editor` `play`, exercise the gameplay flow, `read_console` for runtime exceptions, then `manage_editor` `stop`.
  4. Screenshot UI/visual changes (`manage_scene` or `manage_camera`, action `screenshot`).

---

## 2. Core Architecture (`AA` Framework & Clean Architecture)

### 2.1. `AA` Framework Conventions
* **`AAMonoBehaviour`:** Inherit from `AAMonoBehaviour` for custom components.
  * Override lifecycle methods only when logic exists: `Awake()`, `LoadComponents()` (via `Reset()`, Editor only), `RegisterEvent()` (via `OnEnable()`), `InitInstance()` then `PostEvent()` (via `Start()`), `UnregisterEvent()` (via `OnDisable()`). Call order, pitfalls and singleton rules: `.claude/rules/aa-base-classes.md`.
  * **No Empty Overrides:** Never leave empty lifecycle methods in code.
* **`AAMonoSingleton<T>`:** Use for shared managers/controllers. Toggle `_isPersistent` for `DontDestroyOnLoad`.
* **`AAPanel` / `AAPopup`:** Base classes for UI screens and dialogs, shown through `UIManager`. Structure and show/open flow: `.claude/rules/aa-base-classes.md`.
* **Event Channels (ScriptableObjects):** Use for cross-system communication (e.g., Gameplay <-> UI). For local parent-child or intra-prefab messaging, use direct references or local C# Actions/UnityEvents instead of creating extra SO assets.

### 2.2. Architectural Boundaries & MVP
* **Layer Isolation (asmdef):**
  * **Domain Layer (Pure C#):** POCOs/Structs for business logic. Zero `UnityEngine` dependencies. 100% unit-testable.
  * **Application / Presenter Layer (Pure C#):** Coordinates data flow (View Events -> Domain -> View Updates).
  * **Presentation / View Layer (`MonoBehaviour`):** Strictly renders UI/VFX/Audio and captures raw input. No game/economy logic.
  * **Infrastructure Layer:** Persistence, Network, Analytics, DI container setups.
* **Unidirectional Dependencies:** High-level orchestrates low-level. Low-level modules must never query high-level managers via singletons or covert static state.
* **Manager Roles:** `GameManager` acts as the lifecycle entry point and dispatches events. `GameController` handles in-scene logic; `UIController` coordinates panels. Peer managers (`AudioManager`, `DataManager`, `ResourceManager`) operate independently.

---

## 3. Performance & Memory Guidelines (Zero-GC Hot Paths)

* **Prohibited in `Update()` / `FixedUpdate()` / `LateUpdate()`:**
  * `GetComponent()`, `Find()`, `FindObjectOfType()`, `Camera.main`. Cache references in `Awake()` or `LoadComponents()`.
  * String concatenation / interpolation (`+`, `$"..."`). Use pre-allocated buffers, `StringBuilder`, or `TextMeshPro.SetText()`.
  * LINQ queries (`.Where()`, `.Select()`, etc.), closures capturing local variables, and boxing/unboxing.
  * `new` heap allocations for reference types, arrays, or collections.
* **Physics:** Execute Rigidbody mutations and forces in `FixedUpdate()`. Use `Physics.*NonAlloc()` queries with pre-allocated arrays.
* **Async & Pooling:** Prefer `UnityEngine.Pool` for transient entities (projectiles, popups, VFX). Use `UniTask` with `CancellationToken` instead of legacy Coroutines.
* **GPU Cleanup:** Call `Destroy()` explicitly on dynamically generated textures, meshes, and materials.

---

## 4. Coding Standards & Dependency Lifecycle

### 4.1. Naming & Formatting
* **Private/Protected Fields:** `_camelCase` (e.g., `_myButton`, `_isInitialized`).
* **Public Properties / Methods:** `PascalCase` (e.g., `Instance`, `ExecuteTask()`).
* **Local Variables / Parameters:** `camelCase` (e.g., `itemData`, `isActivated`).
* **Constants:** `UPPER_CASE_WITH_UNDERSCORES` or `PascalCase`.
* **Attributes:** Use `[SerializeField]`, `[FoldoutGroup]`, `[Button]`, `[ReadOnly]`, `[AAPolymorphic]`.

### 4.2. Null-Checking & Lifecycle Rules
* **`[SerializeField]` and singletons:** see `.claude/rules/no-defensive-null-checks.md`, `unity-component-wiring.md` and `singleton-instance-cache.md` (loaded when editing `Assets/**/*.cs`).
* **Injected Dependencies:** Pass via `Initialize(...)`/`Setup(...)` before component behaviors run.
* **Transient Variables:** Explicitly null-check and terminate active `Tween`, `Sequence`, or `Coroutine` instances before resetting (`_activeTween?.Kill()`).
* **Symmetric Subscriptions:** Every event subscribed (`+=`) in `RegisterEvent()` / `OnEnable()` MUST be unsubscribed (`-=`) in `UnregisterEvent()` / `OnDisable()`.

---

## 5. Design Patterns & Architecture Selection

* **Pattern Matrix:**
  * *Prototypes / Jams:* Lightweight Component-Based (UnityEvents).
  * *Hyper-Casual / Puzzle:* ScriptableObject-Driven Architecture (Type Object + GameEvent).
  * *Action / RPG / Complex AI:* State Machine (FSM) + Strategy Pattern.
  * *Production / Live-Ops / Mid-Core:* Clean Architecture + MVP + DI (`VContainer`).
  * *Massive Entity Sim (>10k Units):* DOTS / ECS (Hybrid ECS for rendering).
* **Pattern Synergies:**
  * **DI + MVP:** DI injects Presenters and interfaces cleanly (avoid `MonoBehaviour` on Presenters).
  * **SO + Strategy:** ScriptableObject strategies allow modular Inspector assignment (do not store mutable runtime state inside SO).
  * **Dirty Flag:** Cache expensive calculated stats; recalculate only when marked dirty.