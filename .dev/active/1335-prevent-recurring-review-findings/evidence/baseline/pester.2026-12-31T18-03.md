Timestamp: 2026-12-31T17-53
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Full suite, one Invoke-PoshQCParallelTest run, 4 workers, 528.8 s, before any change of this branch to production or test files. 13 launcher starts before it ended with exit 75 (queue timeout) and ran no test.
- Tests: 34452 total, 34433 passed, 1 failed, 18 skipped (read from the four shard JUnit files).
- Pre-existing failure: enforce-parallel-drift-gate-helpers.Tests.ps1, "binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation". Message: "Expected a value, because the cross-runtime binding needs a Python interpreter, but got $null or empty." The test looks for a command named `python` or `py`; this machine has only `python3` on PATH. The cause is the environment, not this branch.
- Repo-wide line coverage: 97.06% (52013 of 53586 lines). A failed run writes no merged artifact, so artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml do not exist for this run. The figure was merged from the four shard coverage files with Merge-PoshQCCoverageReport and Get-PoshQCCoverageLineSummary.
- scripts/dev-tools/ReviewFinding.psm1 and scripts/dev-tools/Get-ReviewFindingReport.ps1 do not exist yet and have no pre-change figure.
