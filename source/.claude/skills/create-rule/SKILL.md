---
name: create-rule
description: >-
  Create or update Cursor project rules in `.cursor/rules/*.mdc`. Use when the
  user asks to create a rule, add coding standards, set project conventions,
  configure file-specific AI guidance, or mentions `.cursor/rules/` / RULE.mdc.
  Always use generic illustrative examples — never paste real project class,
  file, or type names into rule examples.
---

# Create Cursor Rule

Create persistent AI guidance as `.mdc` files under `.cursor/rules/`.

## Gather requirements

Before writing:

1. **Purpose** — what must the rule enforce or teach?
2. **Scope** — always apply, or only for matching files?
3. **Globs** — if file-specific, which patterns (e.g. `**/*.cs`)?

Infer from conversation when clear. If scope or globs are missing, ask once.

## File format

```markdown
---
description: Brief description of what this rule does
globs: **/*.cs
alwaysApply: false
---

# Rule Title

Rule body...
```

| Field | Notes |
|---|---|
| `description` | Shown in rule picker; keep specific |
| `globs` | Required when `alwaysApply: false` and the rule is file-scoped |
| `alwaysApply` | `true` only for standards that must load every turn |

Place the file at `.cursor/rules/<kebab-name>.mdc`.

## Best practices

- One concern per rule; prefer under ~80 lines
- Actionable: checklists, CORRECT/WRONG pairs, one-sentence summary
- Prefer positive guidance over long bans

## Hard rule: generic examples only

Rules must stay reusable and not bake conversation context into permanent guidance.

**Use generic placeholders** for every diagram, table row, and code snippet:

| Prefer | Avoid |
|---|---|
| `RootController`, `FeatureController`, `SubControllerA` | Real controllers from this feature |
| `SomeMover`, `SomePanel`, `LeafComponent` | Real MonoBehaviour / type names |
| `_child`, `_partner`, `DoWork()` | Real fields, methods, scene object names |
| `Assets/.../SomeFeature.cs` style only if path pattern matters | Concrete project paths or prefab names |

**Do not** copy names from the open editor, git status, or the chat that motivated the rule (e.g. a table animator, a trader side, a tutorial controller). Distill the *pattern*; rename every identifier to a neutral stand-in.

**Exception:** A rule may name another **rule file** or **shared framework type** that is itself a project-wide convention (e.g. `AAMonoBehaviour`, `unity-component-wiring.mdc`) when the cross-reference is the point. That is not an “example from this ticket.”

### Self-check before saving

1. Search the draft for any identifier that appears in the motivating conversation’s files.
2. If found → replace with a generic name.
3. Confirm a reader who never saw that feature can still understand the rule.

```csharp
// CORRECT — generic
public void ResetFeature() => _subControllerA.Reset();

// WRONG in a rule — project-specific leftover from the chat
_playerTrader.Side.ClearPlacedToys();
```

## Workflow

1. Draft frontmatter + body (with generic examples).
2. Show the draft or a short summary; ask before writing if the collaborative protocol requires approval.
3. Write `.cursor/rules/<name>.mdc` (source of truth).
4. Mirror the **body** to:
   - `.agents/rules/<name>.md` (body only; no Cursor frontmatter)
   - `.claude/rules/<name>.md` and `.gemini/rules/<name>.md` (body only if always-apply; else `paths:` from `globs`)
5. Update `.claude/docs/rules-reference.md` when adding a new rule.
6. Confirm path + `alwaysApply` / `globs` with the user.

## Checklist

- [ ] `.mdc` under `.cursor/rules/`
- [ ] Mirrored to `.agents/rules/`, `.claude/rules/`, `.gemini/rules/`
- [ ] `rules-reference.md` updated if new
- [ ] Frontmatter complete and accurate
- [ ] One clear concern
- [ ] Includes CORRECT/WRONG or equivalent concrete guidance
- [ ] **All examples use generic names — no project-specific leftovers**
