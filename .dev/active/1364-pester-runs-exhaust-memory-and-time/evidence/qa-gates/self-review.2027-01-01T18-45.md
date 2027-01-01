# Self-review: the whole change after the first review (issue #1364)

Timestamp: 2027-01-01T18-45
Command: review of `git diff origin/main` against `self-review.2027-01-01T18-16.md`, `code-review.2027-01-01T18-25.md`, and the results of `static-powershell` and `sync-check`
EXIT_CODE: 0
Output Summary: no FAIL row. The earlier self-review stays valid for every item that is not listed here. This item now adds 137 Pester cases. AC-27 waits for CI.

| Item | Status | Evidence |
|---|---|---|
| Code-review finding "memory check" | PASS | each running batch that started less than 30 s ago counts as 1 GB; SR04, SR06, SR07, SR08; D7 and `README.md` updated |
| Code-review finding "duration limit" | PASS | the stop message names `-DurationLimitMinutes` or `-ProgressLimitMinutes`; SL05, PL05; `README.md` and the parameter help state that fewer workers may need a higher limit |
| Overlong help line | PASS | wrapped in the help of `Invoke-PoshQCParallelTest` |
| Merge of `origin/main` (#1337) | PASS | no conflict with the runner; each of the 9 added test files ran once |
| Fail-before | PASS | `fail-before-post-review` |
| Coverage of the changed modules | PASS | 88.52 to 100 percent, none lower than before |
| Limits, no process left, no report after a failed run | PASS | all earlier cases remain and pass |
| AC-18 | PASS | with less than 2 GB available no further batch starts; the new rule can only delay a start |
| AC-24, AC-25 | PASS | the full run was not repeated, as the task list states. With about 13 GB or more available, as in that run, four new batches reduce the value by 4 GB at most and no start is delayed |
| Bundle copies, generated files | PASS | `static-powershell`, parity tests |
| Superseded statements | PASS | CHANGELOG, "a further batch only with 2 GB of memory available": still correct. AC-15, AC-18, and the error-handling section of `spec.md`: still correct |
| File size | PASS | 633 and 214 lines; test files 358 and 247 lines |
| AC-28, `.claude/settings.json` | PASS | no difference from `origin/main` |
| AC-27 | N/A | open until CI on the pull request head is green |

## Added Pester cases

137: 132 in the earlier self-review plus 5 (SR04 has three cases in place of one; SR06, SR07, and SR08 are new). By file: `PoshQC.ParallelSchedule` 43, `scoped-coverage-wording` 22, `PoshQC.ParallelLimits` 20, `PoshQC.ParallelCoverage` 19, `PoshQC.ParallelCoverageReport` 16, `PoshQC.ParallelCoverageSwitch` 12, `PoshQC.TestingDisableCoverage` 5.

## Changed assertions in this step

All three cases were added by this item and do not exist on main.

| Case | Change | Reason |
|---|---|---|
| SL05 | the complete expected message contains the parameter name | new message; still an exact comparison |
| PL05 | the pattern contains the parameter name | new message; stricter than before |
| SR04 | "exactly 2 GB" is now the amount left after new batches; the case one byte below and the case without a new batch are added | a constant 2 GB no longer allows a second start within 30 s |

## Not changed

The third minor finding, a detached child process that survives the stop, is not in the task list.
