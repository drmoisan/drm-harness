# ac-status (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-54
Command: read of the gate record phase-gate.P2 and of the line PLAIN_FORM_DIFFERENCES in the greatest plain-form-bash-parse file; checkbox count of spec.md and user-story.md; git diff of the two files
EXIT_CODE: 0
Output Summary: Both conditions of P3-T2 hold, so AC-35 of spec.md and the covered-tools criterion of user-story.md are checked with no text change. spec.md: 86 criteria, 82 checked, 4 unchecked (AC-59 to AC-62, pending integration CI). user-story.md: 23 criteria, 22 checked, 1 unchecked (pending integration CI). CD-1, CD-2, and DEV-1 to DEV-3 are listed for the owner as not approved.

## Conditions

| Condition | Artifact | Holds |
| --- | --- | --- |
| The P2-T7 run has no failing case of R-004 to R-011 | `evidence/qa-gates/phase-gate.P2.2027-01-02T05-53.md`: 21067 Pester tests, 0 failures, 0 errors | yes |
| The greatest `plain-form-bash-parse.*.md` holds `PLAIN_FORM_DIFFERENCES: 0` | `evidence/other/plain-form-bash-parse.2027-01-02T05-33.md` (58 texts, Bash 5.2.37, no item removed) | yes |

Both conditions hold, so both boxes are checked. The diff of the task commit changes, in `spec.md` and `user-story.md`, only the checkbox state of the two criteria below.

## Check-offs

| Criterion | File | Inventory rows | Passing cases in the P2-T7 run |
| --- | --- | --- | --- |
| AC-35 | `spec.md` | R-004, R-005, R-006, R-007, R-011 | `ux-write-boundary-command.PlainForms.Tests.ps1`, 310 cases on both copies: `has no differing row among the plain rows` (2592 rows) and `among the excluded rows` (2721 rows), the row cases, `refuses <Form>` for the texts of F16 to F20, the fail-closed and record-order cases; the `AC-35` tables of both targets suites; `gives no output during a run for cat of a production path after <Fragment>` and `for <Form> behind a variable as the command word` |
| "Claude `Write`, `Edit`, and `NotebookEdit`, Codex `apply_patch`, ..." | `user-story.md` | R-009, R-010, R-011 | both `enforce-ux-write-boundary.Targets.Tests.ps1` suites, 561 cases: `AC-36 denies <Kind>`, `denies rm on a production path after <Fragment> during a run`, `gives no output with no run for rm on a production path after <Fragment>`, `denies rm of the fixture store after <Fragment> <StateCase>`, `AC-38 denies <Tool> under the fixture store <StateCase>` |

R-008 (the help block statements) passes in `ux-write-boundary-command-structure.Tests.ps1` (321 cases on both copies) and in `ux-approve-skill-contract.Tests.ps1`.

## Reading of AC-35 that the check-off rests on

As `## Open Questions / Notes` of the plan states: AC-35 is asserted for the plain forms of the Bash reader. A text outside them falls under AC-36 and under the covered-tools clause "a target that cannot be derived on a modelled write command is denied while a run is active". The AC-35 clause "the same command on an ungoverned path is not denied" therefore holds for plain forms only; one existing row moved from no output to a denial during a run (`touch in a quoted substitution` on an other path, in both targets suites). The read-only clause holds for every text: a text in which the quote-blind read finds no modelled write word and no output operator is not denied. No criterion text was changed. The reviewer and the owner are asked to confirm this reading; it is not approved here.

## AC Status Summary

| File | Total | Checked | Unchecked |
| --- | --- | --- | --- |
| `spec.md` (`## Acceptance Criteria`) | 86 | 82 | 4 |
| `user-story.md` | 23 | 22 | 1 |

## Unchecked and pending integration CI

- AC-59, AC-60, AC-61, and AC-62 of `spec.md`.
- The `user-story.md` criterion that begins "The new hook suites pass in the Linux hook-suite job and the Windows PowerShell shard jobs".

This fast-mode child has no CI run on its head. These criteria stay unchecked and are not counted as passing.

## For the owner, not approved

- CD-1 and CD-2 (coordinator decisions of `spec.md`): not approved.
- DEV-1, DEV-2, and DEV-3 (`evidence/other/orchestrator-deviations.2027-01-01T20-59.md` and the deviation files under `evidence/other/`): not approved.
- `plain-form-deviation` files: none exists; no plain form was removed.
