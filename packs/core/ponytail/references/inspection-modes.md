# Inspection modes

Use these modes only for complexity and over-engineering. Correctness, security,
and performance findings belong in dedicated review workflows. A minimal smoke
check is not bloat.

## Finding tags

- `delete:` dead code, unused flexibility, or speculative behavior; replacement
  is nothing.
- `stdlib:` hand-written behavior supplied by the C# base class library; name the
  API.
- `native:` code or dependency supplied by Unity or the target platform; name
  the feature.
- `yagni:` abstraction with one implementation, configuration nobody changes,
  or a layer with one caller.
- `shrink:` equivalent behavior with less code; show the shorter form.

For Unity, inspect duplicate MonoBehaviour wrappers, redundant ScriptableObject
indirection, singleton access used instead of an existing injected reference,
custom update loops where a lifecycle callback suffices, unused asmdef
boundaries, speculative pooling, and packages imported for a small API. Never
recommend a shorter alternative that violates project architecture or Unity
lifecycle rules.

## Review

Inspect the requested diff. Report one finding per line:

`<file>:L<line>: <tag> <what to cut>. <replacement>.`

Rank material cuts first. End with `net: -<N> lines possible.` If nothing should
be cut, output `Lean already. Ship.` Do not apply fixes.

## Audit

Scan the relevant repository tree, not only a diff. Exclude `.git`, vendored
code, and generated Unity directories such as `Library`, `Temp`, `Logs`, `obj`,
and build output unless explicitly in scope.

Rank findings by likely maintenance reduction. Use:

`<tag> <what to cut>. <replacement>. [path]`

End with `net: -<N> lines, -<M> deps possible.` If nothing should be cut, output
`Lean already. Ship.` Do not apply fixes.

## Debt

Search source and configuration files only for explicit comment markers. Match
`ponytail:` when it follows a line-comment prefix, for example with the
case-sensitive pattern `^\s*(//|#|;|--)\s*ponytail:`. Extend the prefix set only
when the in-scope language has another real line-comment syntax; do not count
prose, documentation examples, strings, or a bare `ponytail:` occurrence.

Exclude `.git`, `Library`, `Temp`, `Logs`, `obj`/`Obj`, `Build`, `Builds`,
`UserSettings`, `node_modules`, vendored dependencies, generated source, and
other generated/build output unless the user explicitly includes one of those
locations. Group rows by file:

`<file>:<line>, <simplification>. ceiling: <limit>. upgrade: <trigger>.`

Tag a marker `no-trigger` when it lacks a concrete upgrade path or trigger. End
with `<N> markers, <M> with no trigger.` If none exist, output
`No ponytail: debt. Clean ledger.`

Debt mode reads and reports only. Write a ledger file only when the user asks.
Add version-control ownership only when requested.
