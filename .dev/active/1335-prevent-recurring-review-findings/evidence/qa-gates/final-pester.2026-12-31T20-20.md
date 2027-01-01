Timestamp: 2026-12-31T19-10
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
ExpectedExitCode: 1
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 900
Output Summary:
- This record repeats final-pester.2026-12-31T19-25.md and adds the five evidence fields that the test cadence requires. The run was not repeated. It ran on the tree before the merge of origin/main.
- Full suite, one Invoke-PoshQCParallelTest run, 4 workers, 900.32 s, coverage on. The machine ran other suites at the same time.
- Baseline: 34452 total, 34433 passed, 1 failed, 18 skipped. Final: 34725 total, 34706 passed, 1 failed, 18 skipped (read from the four shard JUnit files). The 273 added tests are the three new test files.
- New failing tests: none. The one failure is the baseline failure: enforce-parallel-drift-gate-helpers.Tests.ps1, "binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation", which needs a command named `python` or `py`; this machine has only `python3`.
- Repo-wide line coverage: baseline 97.06% (53586 lines), final 97.09% (53974 lines). No drop. A failed run writes no merged artifact, so both figures were merged from the four shard coverage files in the same way.
- New files: scripts/dev-tools/ReviewFinding.psm1 100% (369 of 369 lines); scripts/dev-tools/Get-ReviewFindingReport.ps1 100% (19 of 19 lines). Threshold: 85%.
- An earlier start at 2026-12-31T19-05 was stopped by the executor after about 4 minutes, because the machine was low on memory. It gave no result and is neither a pass nor a failure.
