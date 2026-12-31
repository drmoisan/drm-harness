# pester-final

Timestamp: 2026-12-31T17-37
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full Invoke-PoshQCParallelTest run with coverage; started 2026-12-31T17-26, ended 2026-12-31T17-36; run through SCRATCH/issue-1288-pester-full.sh)
EXIT_CODE: 1
Output Summary:
- Pass type: full. Tier: CURRENT. Restart reason: none. Trigger files: none. Duration seconds: 606.
- The exit code is 1 because one test fails. It is the same single failure as in the Phase 0 baseline (pester-baseline.2026-12-31T16-13.md); no new test fails. No expected-exit-code field is declared, so the non-zero exit is not presented as a passing gate.
- Source of the figures: Invoke-PoshQCParallelTest writes the merged JUnit and coverage files only when every shard passes. Shard 2 exited 1 (shards 1, 3, and 4 exited 0), so no merged file was written. As in the baseline, the counts are the sum of the four artifacts/pester/parallel/shard-<i>/pester-junit.xml files, and the coverage comes from the four shard coverage reports merged with Merge-PoshQCCoverageReport (scripts/powershell/PoshQC/PoshQC.CoverageMerge.psm1) through SCRATCH/issue-1288-covstats.sh. All eight shard files are newer than the start of this run.
- JUnit totals: tests 34488, failures 1, errors 0, disabled 22; passed 34465.
- Failing test (pre-existing): enforce-parallel-drift-gate-helpers.ps1.cross-runtime binding of the unresolved-drift derivation.binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation (tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1). Its assertion reports that no Python interpreter was found in this environment. The test was not edited or skipped.
- Repo-wide line coverage: 52057 of 53629 lines, 97.07%.
- .claude/lib/blast-radius/BlastRadiusAccess.psm1 line coverage: 109 of 109 lines, 100.00%.
