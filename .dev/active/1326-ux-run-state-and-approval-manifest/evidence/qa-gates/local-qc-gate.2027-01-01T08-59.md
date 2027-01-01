# Local QC Gate (#1326)

Timestamp: 2027-01-01T08-59
Command: full Pester, pytest, and extension Jest suites through the test-execution launcher (see the table)
EXIT_CODE: 0
Head: 1f2d631d2028487e7b6457df75a2cec689ecba2c

Output Summary: The full local suites passed at `Head`, the commit of the last passing feature review (`policy-audit.2027-01-01T08-41.md`). This file replaces the per-child CI result, because the epic uses `child_ci: integration_only` and fast mode. No CI run exists for this head.

| Gate | Tree | Exit | Result | Coverage |
|---|---|---|---|---|
| Pester, full | `Head` | 0 | 36590 tests, 0 failed, 19 skipped | 97.18% line |
| pytest, full, `-n auto` | `Head` | 0 | 17809 passed, 0 failed, 7 skipped | 96.74% line, 92.88% branch |
| Jest extension, full | `Head` | 0 | 7790 passed, 0 failed, 1 skipped | 97.77% line, 95.38% branch |
| Static stages and contract checks | code of `Head` | 0 | 0 findings (`remediation-gate.F9.2027-01-01T08-35.md`) | not applicable |

- During the suite runs the worktree differed from `Head` only by the three untracked review files of 2027-01-01T08-41.
- Coverage of `UxApprovalRecord.psm1`, the only production module changed after `local-final-qc.2027-01-01T07-09.md`: 79 of 79 lines. Repository-wide figures equal that run.
- Queue timeouts (exit 75, suite not started, same command run again): 2 for pytest and 2 for Jest.

## Pending Integration CI

- `spec.md`: the full toolchain loop on the integration branch, and the integration workflows for the merge commit.
- `user-story.md`: the full toolchain and CI on `epic/ux-gated-workflow-integration`.
