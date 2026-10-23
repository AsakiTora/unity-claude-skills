# Path-Specific Rules

Rules in `.claude/rules/` are automatically enforced when editing files in matching paths.
Always-apply rules (no `paths:` frontmatter) load in every session; keep them few and short.


## Always apply

| Rule File | Enforces |
| ---- | ---- |
| `ponytail.md` | Prefer the smallest viable implementation |

## Path-specific

| Rule File | Path Pattern | Enforces |
| ---- | ---- | ---- |
| `no-hardcoding.md` | `Assets/**/*.cs` | Tunable values in Inspector/SO; constants in static holders |
| `no-static-mono-methods.md` | `Assets/**/*.cs` | No static methods on MonoBehaviour types |
| `no-defensive-null-checks.md` | `Assets/**/*.cs` | Wire SerializeFields; no Find/Camera.main fallbacks |
| `unity-component-wiring.md` | `Assets/**/*.cs` | Same-hierarchy refs via SerializeField; no Find* |
| `singleton-instance-cache.md` | `Assets/**/*.cs` | Cache singleton `.Instance` in `InitInstance` when used 2+ times |
| `aa-base-classes.md` | `Assets/**/*.cs` | `AAMonoBehaviour` call order and hook pitfalls; `AAMonoSingleton<T>` access and duplicates; `AAPanel`/`AAPopup` structure and `UIManager` show/open flow; static reset |
| `controller-tree-hierarchy.md` | `**/*.cs` | Parent knows only direct children; no upward deps |
| `unity-low-level-dependencies.md` | `**/*.cs` | Dependency direction between modules/controllers |
| `unity-ui-gameplay-boundaries.md` | `**/*.cs` | UI decoupled from gameplay controllers/state |
| `gameplay-code.md` | `Assets/**/Gameplay/**`, related globs | Data-driven values, delta time, no UI refs |
| `engine-code.md` | `Assets/**/Core/**`, related globs | Hot-path discipline, API stability |
| `ai-code.md` | `Assets/**/AI/**`, related globs | AI budgets, debuggability, data-driven params |
| `network-code.md` | `Assets/**/Net/**`, related globs | Server-authoritative, versioned messages |
| `ui-code.md` | `Assets/**/UI/**`, related globs | No game state ownership, localization, a11y |
| `design-docs.md` | `design/**/*.md`, `docs/design/**/*.md` | GDD structure and formula format |
| `narrative.md` | `design/narrative/**`, related globs | Lore consistency, character voice |
| `data-files.md` | `Assets/**/*.json`, related globs | Data/SO serialization standards |
| `test-standards.md` | `Assets/**/Tests/**`, related globs | Naming, coverage, fixtures |
| `prototype-code.md` | `Assets/**/Prototypes/**`, related globs | Relaxed standards, documented hypothesis |
| `shader-code.md` | `Assets/**/*.shader`, related globs | Naming, performance, cross-platform |
