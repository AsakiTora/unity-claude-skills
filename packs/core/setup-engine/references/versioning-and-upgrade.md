# Version references, refresh, and upgrade

Historical approximate May 2025 coverage: Godot ~4.3, Unity ~2023.x/early 6000.x, Unreal ~5.3/early 5.4. Treat this only as a risk signal; use current official sources for facts.

- Within coverage: LOW; propose only `VERSION.md` unless more is requested. Include Engine Version, Project Pinned date, LLM Knowledge Cutoff, Risk Level, and a note that full references are optional and `/setup-engine refresh` can add them later. Show the exact content and obtain a fresh approval dedicated only to creating or updating `VERSION.md`, immediately before writing it. LOW risk never bypasses this approval.
- Near edge: MEDIUM; current references recommended.
- Beyond coverage: HIGH; current references required for reliable API work.

For medium/high risk, search official migration guides, breaking changes, changelogs, and deprecated APIs for the exact transition. Extract per-version changes, replacements, and new practices. If results conflict or are ambiguous, show them and let the user decide. Obtain a fresh approval dedicated only to the exact `VERSION.md` content or diff immediately before writing that file, and separate approval for the other proposed files under `docs/engine-reference/<engine>/`. If the proposed `VERSION.md` change is revised, show it again and re-approve it. Add module files only for meaningfully changed subsystems. Record sources and `Last verified: [date]`.

## Refresh

Read existing `VERSION.md`; check official releases, migration guidance, and deprecations since verification; prepare exact updates. Immediately before modifying `VERSION.md`, show the exact diff and obtain a fresh approval dedicated only to that write, regardless of risk. Obtain separate approval for updates to other reference documents, then report changes. A newer release does not authorize an upgrade.

## Upgrade

Accepted forms are exactly `upgrade <new>` and `upgrade <old> <new>`. Count version tokens after the literal `upgrade` keyword: one token is always the new version and requires reading the old version from pinned `VERSION.md`; two tokens are always old then new. Do not shift, infer, or reinterpret positions. Reject zero tokens, more than two tokens, or an otherwise ambiguous version expression.
2. Extract renamed/removed APIs, changed defaults, behavior changes, and mandatory steps from official migration/release docs.
3. Audit actual source roots (`Assets/` and packages for Unity; engine-appropriate roots otherwise). Use `Pre-Upgrade Audit: [engine] [old] → [new]`, a `File | Deprecated API Found | Effort` table, breaking changes, and dependency-sorted migration order. If no matches exist, state that none were found in scanned roots without calling the upgrade risk-free.
4. Show the exact proposed `VERSION.md` diff, then immediately ask: "Pre-upgrade audit complete. Found [N] files using deprecated APIs. Approve this exact VERSION.md update to [new-version]? This updates the pinned version and migration notes; it does not change source files or the installed engine." This approval is only for that `VERSION.md` write. If the diff changes, show it again and obtain fresh approval.
5. After approval, update `Engine Version`, `Project Pinned`, `Last Docs Verified`, risk level, `Post-Cutoff Version Timeline`, and source URLs. Add `Migration Notes — [old] → [new]` with guide URL, key changes, project matches, and migration order; append to existing breaking/deprecation docs.
6. Recommend source migration as separate work, refresh after the real editor upgrade, `/architecture-review`, and `/propagate-design-change` only for invalidated ADRs.

Finding no deprecated API usages means only that the audit found none; never call the upgrade risk-free. Do not edit source code in this mode. Finish with the exact transition, matched-file count, source-migration reminder, refresh after the installed-engine upgrade, `/architecture-review`, and `/propagate-design-change` only when ADRs are invalidated.
