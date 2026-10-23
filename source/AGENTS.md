# AI Agent & Unity Project Development Guide

Behavioral, operational, and architectural standards for AI Agents and developers in this repository.

---

## 1. Tone & Operational Guidelines

* **Communication:** Professional, humble, objective, and fact-based in both English and Vietnamese. No slang, informal phrasing, or hyperbolic superlatives ("perfectly", "flawlessly").
* **Planning & Scopes:** State assumptions before minor edits. For major architectural changes (Singletons, DataManager, Scene roots), provide a detailed plan before coding.
* **Surgical Modifications:** Touch only mandatory files and lines. Use C# Allman style `{}` and match exact folder namespaces (e.g. `AA.UI`). Do not edit third-party code in `Assets/Plugins/`.
* **Simplicity & Zero Speculation:** Implement the minimum code required. Adhere strictly to **"No abstractions for single-use code"** (do not extract helpers/classes unless reused 2–3 times).
* **Native MCP Execution:** Call workspace MCP tools directly via native execution. Do NOT use `unity-mcp-cli`.
* **Self-Healing Loop:** If compilation fails on asset refresh, proactively inspect logs (`console-get-logs`, `dotnet build`, or `Editor.log`), surgically fix the exact compile errors, and verify down to 0 errors.
* **Verification Workflow:**
  1. Check console logs for 0 errors/warnings.
  2. Run automated tests via MCP if applicable.
  3. Enter Play Mode (`editor-application-set-state`), simulate gameplay flow, catch runtime exceptions, then stop Play Mode.
  4. Capture screenshots for UI/visual changes.

---

## 2. Core Architecture (`AA` Framework & Clean Architecture)

### 2.1. `AA` Framework Conventions
* **`AAMonoBehaviour`:** Inherit from `AAMonoBehaviour` for custom components.
  * Override lifecycle methods only when logic exists: `Awake()`, `LoadComponents()` (via `Reset()`), `InitInstance()` (via `Start()`), `RegisterEvent()` (via `OnEnable()`), `UnregisterEvent()` (via `OnDisable`/`OnDestroy`), `PostEvent()` (via `Start()`).
  * **No Empty Overrides:** Never leave empty lifecycle methods in code.
* **`AAMonoSingleton<T>`:** Use for shared managers/controllers. Toggle `_isPersistent` for `DontDestroyOnLoad`.
* **`AAPanel`:** Base class for UI screens. Handles show/hide states and DOTween fade transitions (`DOFade`).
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
* **`[SerializeField]`:** Must be assigned in Inspector. Do NOT write defensive fallback runtime lookups (e.g., `if (x == null) x = GetComponent<T>();`).
* **Singletons:** Cache instance references into a private field in `Awake()` or `InitInstance()`. Do not call `.Instance` continuously in hot loops.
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