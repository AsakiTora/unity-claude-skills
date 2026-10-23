EDITS = {
    "template/.claude/rules/singleton-instance-cache.md": [
        ("- Count usages **per singleton type** inside the class (including methods, lambdas, nested local functions).",
         "- Count usages **per singleton type** inside the class (including methods, lambdas, nested local functions).\n- The cached field is still null during the first `RegisterEvent` (it runs in `OnEnable`, before `InitInstance`). Do not use it there — see `aa-base-classes.md`."),
    ],
    "template/.claude/docs/unity-dev-guide.md": [
        ("  * Override lifecycle methods only when logic exists: `Awake()`, `LoadComponents()` (via `Reset()`), `InitInstance()` (via `Start()`), `RegisterEvent()` (via `OnEnable()`), `UnregisterEvent()` (via `OnDisable`/`OnDestroy`), `PostEvent()` (via `Start()`).",
         "  * Override lifecycle methods only when logic exists: `Awake()`, `LoadComponents()` (via `Reset()`, Editor only), `RegisterEvent()` (via `OnEnable()`), `InitInstance()` then `PostEvent()` (via `Start()`), `UnregisterEvent()` (via `OnDisable()`). Call order, pitfalls and singleton rules: `.claude/rules/aa-base-classes.md`."),
    ],
}
