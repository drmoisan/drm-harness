# Pester Phase 0 baseline (P0-T2)

Timestamp: 2026-12-31T16-13
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full Invoke-PoshQCParallelTest run with coverage; started 2026-12-31T16-02, ended 2026-12-31T16-12)
EXIT_CODE: 1
Output Summary:
- Invoke-PoshQCParallelTest: workers=4, wall-clock 551.85 s, exit code 1 (shard 2 exited 1; shards 1, 3, 4 exited 0). No merged artifact was written because one shard failed, so the counts and coverage below are read from the four shard files under artifacts/pester/parallel/shard-<i>/ and the shard coverage reports were merged with Merge-PoshQCCoverageReport (scripts/powershell/PoshQC/PoshQC.CoverageMerge.psm1) through SCRATCH/issue-1288-covstats.sh.
- JUnit totals (sum of shard pester-junit.xml): tests 34456, failures 1, errors 0, disabled 22; passed 34433.
- Pre-existing failure (1): enforce-parallel-drift-gate-helpers.ps1.cross-runtime binding of the unresolved-drift derivation.binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation (tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1; the test found no Python interpreter in this environment; unrelated to this change).
- Repo-wide line coverage (merged shard reports): 52014 of 53586 lines, 97.07%.
- .claude/lib/blast-radius/BlastRadiusAccess.psm1 line coverage: 66 of 66 lines, 100.00%.
