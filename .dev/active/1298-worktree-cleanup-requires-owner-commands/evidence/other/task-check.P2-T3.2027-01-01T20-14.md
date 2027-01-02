Timestamp: 2027-01-01T20-14
Command: format and analyze the adapter and ADAPT; `run-test-suite.sh pester -TestPath <ADAPT, the existing adapter suite, both PlannerWorktree and both Standalone gate suites, the epic-state discovery guard, and hook-dependency-guard-completeness>`; `run-test-suite.sh pytest <resource contracts and dependency closure>`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Format: 0 rewritten. Analyze: 0 findings after one test helper was renamed and its root argument was named.
- Pester: the only failures are the six accepted gate rows (R-090, R-091, and R-170 in each gate suite), which wait for the command text of [P2-T6]. The observed deny text of R-090 and R-091 now ends with `PLANNER_WORKTREE_COMMAND_NOT_PLAIN`, so the record is found.
- ADAPT: 86 passed, 0 failed after one fixture of `returns NoRecord without git when no candidate exists` was corrected (an empty read list was passed as `$null`).
- `enforce-worktree-removal-gate-planner.Tests.ps1` is unchanged and passes.
- Pytest: 32 passed.
