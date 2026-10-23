P = "packs/"
EDITS = {
    P + "core/smoke-check/SKILL.md": [
        ("""Attempt to run the test suite via Bash. Select the command based on the engine
detected in Phase 1:

**Godot 4:**
```bash
godot --headless --script tests/gdunit4_runner.gd 2>&1
```
If the GDUnit4 runner script does not exist at that path, try:
```bash
godot --headless -s addons/gdunit4/GdUnitRunner.gd 2>&1
```
If neither path exists, note: "GDUnit4 runner not found — confirm the runner
path for your test framework."

**Unity:**
Unity tests require the editor and cannot be run headlessly via shell in most
environments. Check for recent test result artifacts:
```bash
# List most recent test results (bash) — on Windows PowerShell use the fallback below
ls -t test-results/ 2>/dev/null | head -5 \\
  || powershell -Command "Get-ChildItem test-results/ -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 5 -ExpandProperty Name"
```
If test result files exist (XML or JSON), read the most recent one and parse
PASS/FAIL counts. If no artifacts exist: "Unity tests must be run from the
editor or CI pipeline. Please confirm test status manually before proceeding."

**Unreal Engine:**
```bash
# List most recent Unreal automation logs (bash) — on Windows PowerShell use the fallback below
ls -t Saved/Logs/ 2>/dev/null | grep -i "test\\|automation" | head -5 \\
  || powershell -Command "Get-ChildItem Saved/Logs/ -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'test|automation' } | Sort-Object LastWriteTime -Descending | Select-Object -First 5 -ExpandProperty Name"
```
If no matching log found: "UE automation tests must be run via the Session
Frontend or CI pipeline. Please confirm test status manually."
""",
         """Attempt to run the Unity test suite.

**Editor closed** — run EditMode tests in batchmode (the `-runTests` command in
`CLAUDE.md`; it exits by itself, do not add `-quit`):
```bash
"<Unity.exe>" -batchmode -projectPath . -runTests -testPlatform EditMode -testResults TestResults.xml -logFile -
```
Parse PASS/FAIL counts from `TestResults.xml` (NUnit XML: `<test-run result=... passed=... failed=...>`).
Repeat with `-testPlatform PlayMode` when the story set includes PlayMode tests.

**Editor open** — batchmode cannot open a project that is already open. Run the
tests through the Unity MCP tools if available, otherwise ask the user to run
Window → General → Test Runner and report the result.

If neither is possible, read the most recent result file under `test-results/`
or `TestResults.xml` and note its timestamp.
"""),
    ],
    P + "core/test-flakiness/SKILL.md": [
        ("""For Godot projects: GdUnit4 outputs XML results compatible with JUnit format.
Check `test-results/` for `.xml` files.

For Unity projects: game-ci test runner outputs NUnit XML to `test-results/`
by default.

For Unreal projects: automation logs go to `Saved/Logs/`. Grep for
`Result: Success` and `Result: Fail` patterns.
""",
         """The game-ci test runner writes NUnit XML to `test-results/` by default; a
local batchmode run writes it to the `-testResults` path (e.g. `TestResults.xml`).
"""),
        ("**JUnit XML format** (GdUnit4 / Unity):", "**NUnit XML format** (Unity Test Framework):"),
        ("""- Grep for `<testcase name=` to get test names
- Grep for `<failure` or `<error` to identify failures
- Parse `classname` and `name` attributes for full test identifiers""",
         """- Grep for `<test-case ` to get test cases
- Read the `result` attribute (`Passed` / `Failed` / `Skipped`) and `<failure>` children
- Use the `fullname` attribute as the test identifier"""),
        ("""  - Godot: `PASSED` / `FAILED` adjacent to test names
  - Unreal: `Result: Success` / `Result: Fail`
  - Unity: `Test passed` / `Test failed`""",
         """  - Unity: `Test passed` / `Test failed`"""),
        ("| Fails after awaiting signals or timers; pass rate correlates with system load | Add explicit await/synchronisation; avoid time-based delays |",
         "| Fails after `yield return` / `await` on frames or timers; pass rate correlates with system load | Wait on explicit conditions (`WaitUntil`), not fixed delays |"),
        ("| Pass explicit seed; don't use `randf()` in tests |", "| Pass explicit seed (`Random.InitState`, `new System.Random(seed)`) |"),
        ("| Fix cleanup in teardown; check orphan nodes (Godot) or object disposal (Unity) |",
         "| Destroy spawned GameObjects and assets in `[TearDown]` / `[UnityTearDown]` |"),
        ("(`is_equal_approx`, `Assert.AreApproximately`)", "(`Assert.AreEqual(expected, actual, delta)`, `Mathf.Approximately`)"),
    ],
    P + "core/test-setup/SKILL.md": [
        ("""1. [Engine-specific install step, e.g., "Install GdUnit4 via AssetLib"]
2. Write your first test: create Assets/Tests/EditMode/[first-system]/[system]_test.[ext]""",
         """1. Confirm `com.unity.test-framework` is in `Packages/manifest.json` (included by default)
2. Write your first test: create `Assets/Tests/EditMode/[FirstSystem]/[System]Tests.cs`"""),
    ],
    P + "maintain/localize/SKILL.md": [
        ("- Is RTL layout enabled in the engine? (Godot: `Control.layout_direction`, Unity: `RTL Support` package, Unreal: text direction flags)",
         "- Is RTL text handled? (TextMeshPro has no built-in RTL shaping; check for an RTL plugin or Unity Localization's RTL support)"),
    ],
    P + "maintain/soak-test/SKILL.md": [
        ("""**Godot 4:**
- Open Debugger → Monitors tab; track `Memory → Static Memory` and
  `Object Count → Objects` across checkpoints
- Record: Static Memory (KB), Object Count, Orphan Nodes count
- Alert threshold: Memory growth > 20% from T+0 after the first 15 minutes
  (some growth on load is expected; sustained growth indicates a leak)
- Note: `Performance.get_monitor(Performance.MEMORY_STATIC)` returns bytes
  in Godot 4.6

**Unity:**
- Open Memory Profiler (Window → Analysis → Memory Profiler)
- Record: Total Reserved Memory (MB), GC Allocated (MB), Object Count at each checkpoint
- Alert threshold: GC Allocated growing monotonically across 3+ checkpoints

**Unreal Engine:**
- Use `stat memory` console command at each checkpoint
- Record: Physical Memory Used (MB), Physical Memory Available
- Alert threshold: Physical Memory Used growth > 50MB over the full soak
""",
         """**Unity:**
- Open Memory Profiler (Window → Analysis → Memory Profiler); on device use a
  development build with the Profiler attached
- Record: Total Reserved Memory (MB), GC Allocated (MB), Object Count at each checkpoint
- Alert threshold: GC Allocated growing monotonically across 3+ checkpoints, or
  total memory growth > 20% from T+0 after the first 15 minutes
"""),
        ("""  - **Godot**: Debugger → Monitors tab → Memory section visible
  - **Unity**: Memory Profiler window open
  - **Unreal**: `stat memory` ready in console""",
         """  - Unity Profiler / Memory Profiler open and attached to the build"""),
    ],
    P + "core/setup-engine/references/versioning-and-upgrade.md": [
        ("Historical approximate May 2025 coverage: Godot ~4.3, Unity ~2023.x/early 6000.x, Unreal ~5.3/early 5.4.",
         "Historical approximate May 2025 coverage: Unity ~2023.x/early 6000.x."),
    ],
    P + "preprod/game-concept/SKILL.md": [
        ("""  Record the answer — it directly shapes the engine recommendation and will be passed to `/setup-engine`.
  Note platform implications if relevant (e.g., mobile means Unity is strongly preferred; console means Godot has limitations; web means Godot exports cleanly).

- **Engine experience**: Use `AskUserQuestion` — "Do you already have an engine you work in?"
  Options: `Godot` / `Unity` / `Unreal Engine 5` / `No preference — help me decide`
  - If they pick an engine → record it as their preference and move on. Do NOT second-guess it.
  - If "No preference" → tell them: "Run `/setup-engine` after this session — it will walk you through the full decision based on your concept and platform target." Do not make a recommendation here.
""",
         """  Record the answer — it shapes Unity build targets and will be passed to `/setup-engine`.
  The engine is Unity; note platform implications for Unity if relevant (e.g. WebGL size limits, console SDK access).
"""),
    ],
    P + "preprod/create-architecture/SKILL.md": [
        ("""⚠️  [ClassName.method()] — Godot 4.6 (post-cutoff, HIGH risk)
    Verified against: docs/engine-reference/godot/modules/[domain].md""",
         """⚠️  [ClassName.Method()] — Unity 6000.x (post-cutoff, HIGH risk)
    Verified against: docs/engine-reference/unity/modules/[domain].md"""),
        ("""If any interface uses engine-specific types (e.g.
`Node`, `Resource`, `Signal` in Godot), flag""",
         """If any interface uses engine-specific types (e.g.
`MonoBehaviour`, `ScriptableObject`, `UnityEvent`), flag"""),
    ],
    P + "preprod/architecture-decision/SKILL.md": [
        ("| **Engine** | [e.g. Godot 4.6] |", "| **Engine** | [e.g. Unity 6000.0.x] |"),
        ("e.g. `docs/engine-reference/godot/modules/physics.md`", "e.g. `docs/engine-reference/unity/modules/physics.md`"),
    ],
    P + "preprod/prototype/references/paths.md": [
        ("If the project engine (Godot, Unity, Unreal)\nfeels too heavy", "If a Unity project\nfeels too heavy"),
        ("exports directly to Unity and Godot", "exports directly to Unity"),
        ("integrates natively with Unity and Godot", "integrates natively with Unity"),
    ],
    P + "team/team-audio/SKILL.md": [
        ("(e.g., Godot's built-in AudioStreamPlayer vs FMOD, Unity's Audio Mixer vs Wwise, Unreal's MetaSounds vs FMOD)",
         "(e.g., Unity's Audio Mixer vs FMOD or Wwise)"),
    ],
    P + "team/team-combat/SKILL.md": [
        ("(e.g., Godot node hierarchy, Unity MonoBehaviour vs DOTS, Unreal Actor/Component design)",
         "(e.g., MonoBehaviour vs DOTS, component split across prefabs)"),
    ],
    P + "team/team-ui/SKILL.md": [
        ("(e.g., UI Toolkit vs UGUI in Unity, Control nodes vs CanvasLayer in Godot, UMG vs CommonUI in Unreal)",
         "(UI Toolkit vs uGUI)"),
    ],
    "template/.claude/docs/coding-standards.md": [
        ("- **Naming**: `[system]_[feature]_test.[ext]` for files; `test_[scenario]_[expected]` for functions",
         "- **Naming**: `[System]Tests.cs` for files; `[Method]_[Scenario]_[ExpectedResult]` for test methods"),
    ],
}
