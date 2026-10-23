# Gate report and routing

## Report shape

Use a compact evidence table. Do not report an item as passing from file existence alone.

```markdown
# Gate Check: [Current] → [Target]

Date: [date]
Review mode: [solo|lean|full]

## Required artifacts
| Status | Requirement | Evidence |
|---|---|---|
| PASS/FAIL/? | [requirement] | [path, command/result, or manual-check reason] |

## Quality and Unity readiness
| Status | Check | Evidence |
|---|---|---|
| PASS/FAIL/? | Compilation/tests/build/performance/traceability | [specific result] |

## Blockers
1. [blocking fact and smallest remediation]

## Concerns
- [non-blocking risk]

## Verdict: PASS / CONCERNS / FAIL
[One evidence-based rationale.]

Chain-of-Verification: 5 questions checked — verdict [unchanged|revised from X to Y]
```

If director reviews are available and review mode is not `solo`, add a compact panel with Creative, Technical, Production, and Art readiness. Do not invent unavailable roles or assessments.

## Challenge prompts

Choose five questions suited to the draft verdict, including at least two concrete rechecks:

- Which result was inferred rather than observed?
- Did any empty/template artifact receive credit? Re-read the least convincing file.
- Is any `MANUAL CHECK NEEDED` item capable of changing the verdict? Re-scan the evidence table.
- Did accumulated concerns become a practical blocker?
- Was a recommendation incorrectly treated as required, or a hard requirement softened?
- Is Unity compilation evidence current for the checked revision?
- Are test/build results from the correct Unity version and target platform?
- What is the shortest evidence-backed path to PASS?

## Follow-up routing

Recommend only relevant next actions:

- concept or pillars: `brainstorm`
- systems index: `map-systems`
- GDD or cross-GDD gaps: `design-system`, `design-review`, or `review-all-gdds`
- architecture blueprint/ADR/review/control manifest: `create-architecture`, `architecture-decision`, `architecture-review`, `create-control-manifest`
- Unity configuration: `setup-engine`
- test framework or coverage: `test-setup`, `test-helpers`, `regression-suite`
- UX/accessibility: `ux-design`, `ux-review`, or `team-ui`
- vertical slice or playtest evidence: `vertical-slice`, `playtest-report`
- epics/stories/sprint: `create-epics`, `create-stories`, `story-readiness`, `sprint-plan`
- QA/smoke/performance/localization/balance: `qa-plan`, `team-qa`, `smoke-check`, `perf-profile`, `localize`, `balance-check`
- release readiness: `release-checklist` or `launch-checklist`

After Technical Setup passes, the usual dependency order is control manifest → vertical slice and playtest → UX coverage → epics/stories → sprint plan. Explain deviations when project evidence calls for a different order.
