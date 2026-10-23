# Cross-GDD Review Report Schema

Use this structure, omitting empty subsections while retaining evidence and verdict rationale.

```markdown
# Cross-GDD Review Report

Date: YYYY-MM-DD
Mode: full | consistency | design-theory | since-last-review
GDDs reviewed: N
Systems covered: ...
Sources missing or limited: ...

## Executive Summary

- Verdict: PASS | CONCERNS | FAIL
- Blockers: N
- Warnings: N
- Registry/index status: ...
- Architecture readiness: ...

## Consistency Findings

### [ID] [BLOCKER | WARNING | INFO] — Title

- Evidence: `path`, section, quoted or precisely paraphrased rule/value
- Conflicts with: `path`, section, rule/value
- Impact: player, design, data, or implementation consequence
- Required decision: what must be clarified; do not choose an authority

## Design-Holism Findings

Use the same finding fields and identify any inference.

## Cross-System Scenario Issues

### Scenario: Name

- Systems: ...
- Trigger/preconditions: ...
- Sequence and data flow: ...
- Failure point: ...
- Severity and impact: ...
- Required clarification: ...

## Unity Feasibility Risks

Use the same evidence/impact structure and name the lifecycle, ownership,
serialization, threading, scene, or UI/gameplay boundary involved.

## Registry and Systems-Index Reconciliation

- Missing/stale entries: ...
- Dependency/status conflicts: ...
- Ownership/value conflicts: ...

## GDDs Flagged for Revision

| GDD | Finding IDs | Reason | Priority |
| --- | --- | --- | --- |

## Verdict Rationale

Explain why the severity set maps to PASS, CONCERNS, or FAIL.

## Required Actions

List specific documents and decisions required before re-running. For PASS,
state that no blocking action remains.
```

## Quality Rules

- Assign stable IDs within the report, such as `C-01`, `D-01`, `S-01`, and `U-01`.
- Avoid vague findings: every item needs evidence, impact, and an actionable clarification.
- Keep recommendations neutral where more than one design resolution is valid.
- If a source is missing, describe the coverage limitation instead of inferring its contents.

## Session-State Extract

After an approved write, append a concise block to `production/session-state/active.md`:

```markdown
## Session Extract — review-all-gdds YYYY-MM-DD
- Verdict: PASS | CONCERNS | FAIL
- GDDs reviewed: N
- Flagged for revision: list | None
- Blocking issues: N — brief summary | None
- Recommended next: one action
- Report: design/gdd/gdd-cross-review-YYYY-MM-DD.md | not written (permission declined)
```
