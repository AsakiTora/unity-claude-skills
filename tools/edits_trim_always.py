T = "template/.claude/docs/"
EDITS = {
    T + "unity-dev-guide.md": [
        ("* **Simplicity & Zero Speculation:** Implement the minimum code required. Adhere strictly to **\"No abstractions for single-use code\"** (do not extract helpers/classes unless reused 2–3 times).\n",
         "* **Simplicity:** see `.claude/rules/ponytail.md`. No abstractions for single-use code (extract helpers only when reused 2–3 times).\n"),
        ("* **`[SerializeField]`:** Must be assigned in Inspector. Do NOT write defensive fallback runtime lookups (e.g., `if (x == null) x = GetComponent<T>();`).\n* **Singletons:** Cache instance references into a private field in `Awake()` or `InitInstance()`. Do not call `.Instance` continuously in hot loops.\n",
         "* **`[SerializeField]` and singletons:** see `.claude/rules/no-defensive-null-checks.md`, `unity-component-wiring.md` and `singleton-instance-cache.md` (loaded when editing `Assets/**/*.cs`).\n"),
    ],
    T + "coding-standards.md": [
        ("""# Design Document Standards

- All design docs use Markdown
- Each mechanic has a dedicated document in `design/gdd/`
- Documents must include these 8 required sections:
  1. **Overview** -- one-paragraph summary
  2. **Player Fantasy** -- intended feeling and experience
  3. **Detailed Rules** -- unambiguous mechanics
  4. **Formulas** -- all math defined with variables
  5. **Edge Cases** -- unusual situations handled
  6. **Dependencies** -- other systems listed
  7. **Tuning Knobs** -- configurable values identified
  8. **Acceptance Criteria** -- testable success conditions
- Balance values must link to their source formula or rationale

""", """# Design Document Standards

One document per mechanic in `design/gdd/`; required sections and rules are in
`.claude/rules/design-docs.md` (loaded when editing `design/**/*.md`).

"""),
    ],
}
