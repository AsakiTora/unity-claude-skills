# Report and Traceability Formats

Use these schemas as content requirements, not rigid wording.

## Review report

Write approved reports to `docs/architecture/architecture-review-<date>.md` with date, pinned Unity version, mode and source counts; traceability summary and matrix; gaps with suggested ADR/domain/layer/risk; conflicts and dependency order; GDD revision flags; Unity compatibility and boundary findings; architecture document coverage; verdict/rationale; and blocking issues plus prioritized ADRs when applicable.

Coverage matrix:

| Requirement ID | GDD | System | Requirement | ADR Evidence | Status |
|---|---|---|---|---|---|

## Traceability index

Write approved output to `docs/architecture/traceability-index.md` with last-updated date, pinned Unity version, coverage totals/percentage, full matrix, known gaps, and superseded or revised requirements.

## Requirements Traceability Matrix

Write approved RTM output to `docs/architecture/requirements-traceability.md` with last-updated date, mode, and full-chain percentage.

| TR-ID | GDD | Requirement | ADR | Story | Test File | Test Status |
|---|---|---|---|---|---|---|

Include counts and percentages for `COVERED`, `MISSING`, `NONE`, `NO STORY`, and `NO ADR`. Separate broken chains into a priority list ordered Foundation, Core, then Feature/Presentation. Preserve prior history rows and append the current run. Clarify that `COVERED` means linked evidence exists; report passing tests only when execution evidence confirms it.

## TR registry

For approved `docs/architecture/tr-registry.yaml` changes: append new stable IDs; revise wording in place with a revision date when intent is unchanged; never renumber or delete IDs; require confirmation before `status: deprecated`; and update top-level date/version fields consistently with the existing schema.

## Conflict log

If `docs/consistency-failures.md` exists, approved writes may append conflicts only. Include date, skill, domain, involved ADRs, conflicting claims, resolution/required decision, and a generalized prevention pattern. Do not log ordinary gaps or create the file.

## Session extract

After approved report writes, append or create `production/session-state/active.md` with review date/verdict, coverage counts, new TR IDs, GDD revision flags, top three ADR gaps, and written report path. Do not record proposed or declined files.
