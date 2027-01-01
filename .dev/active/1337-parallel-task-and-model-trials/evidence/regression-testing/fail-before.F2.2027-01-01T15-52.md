# Fail-before proof of finding F2 (P1-T2)

Timestamp: 2027-01-01T15-52
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 11 tests passed and 1 failed, before the production edit. The failed test is `returns the next steps for each result`. It stops at the assertion that the second grouped step names the returned model.

A test stops at its first failing assertion. `SCRATCH/issue-1337-f2cases.ps1` therefore evaluated each new assertion separately, also before the production edit.

| New assertion | Before the correction |
|---|---|
| grouped: five steps | pass |
| grouped: routine group with `ended_at` null, committed | pass |
| grouped: routing entries with the returned model | fail |
| grouped: one Trial A delegation, recorded with trial `both` | fail |
| grouped: outcome and `ended_at`, `fallback_code` stays null | fail |
| grouped: `Settle` and the merge decide | fail |
| grouped: no check-off and no completion by the normal executor | fail |
| without a branch: completion by the normal executor | pass |

The five failing rows include the defect itself: the grouped steps contained a check-off and the completion by the normal executor, and did not name `Settle` and the merge as the decision. The first two grouped rows describe parts that the correction keeps. The last row guards the unchanged steps of a task without a branch.
