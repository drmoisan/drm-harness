# Preflight fixes, remediation cycle 1 (Issue #1381)

Timestamp: 2027-01-02T08-07
Plan: .dev/active/1381-ux-boundary-heredoc-operand/remediation-plan.2027-01-02T08-02.md

## Fixes

- P1-T1 | literal formatting, missing `Context:` block | A block with one `Edit`, one `Match`, and one `Test` row was added. The validator reported the absence.
- P1-T2 | literal formatting, missing `Context:` block | A block with two `Edit` and two `Test` rows was added.
- P1-T3 | literal formatting, missing `Context:` block | A block with two `Edit`, one `Match`, and one `Test` row was added.

## Checks made in this pass

- The branch-current plan validator exits 1 before the fixes, for the three absent blocks only, and exits 0 after them.
- No task was added, removed, or reordered, and no assertion changed.
- The correction was read against the code: a text whose command word was read always returns the blind result with at least one record, and a command word with an ordinary variable keeps its result.
- The predictions of the rows are measured by the fail-before runs of [P1-T1] and [P1-T2].
- No substantive defect remains.
