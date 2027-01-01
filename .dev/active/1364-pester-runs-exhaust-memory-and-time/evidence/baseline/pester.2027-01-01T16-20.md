# Full Pester baseline (issue #1364)

Timestamp: 2027-01-01T16-20
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` on the unchanged tree, started 2027-01-01T16:01Z
EXIT_CODE: 1
Output Summary: 36,880 tests: 36,856 passed, 1 failed, 19 skipped, 4 not run. Line coverage 97.16 percent (53,578 of 55,145). The one failure comes from this host.

- Source: local run. `Invoke-TestCadence.ps1 baseline` reported `local-fallback`, reason `CI_BASELINE_UNAVAILABLE`, detail `BASELINE_NO_GREEN_RUN`. Two queue timeouts (exit 75) came first.
- Failed test: `tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1`, "binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation". It needs a command named `python` or `py`; this host has only `python3`. Items #1288, #1294, and #1335 recorded the same failure. With the worktree's `.venv/bin` first on PATH, as in #1294, the file passes on the unchanged tree (exit 0). Every later run uses that PATH.
- The runner writes no merged files after a failure. The merged reports were therefore built from the outputs of the four shards with the same module functions (`Merge-PoshQCJunitReport`, `Merge-PoshQCCoverageReport`). The shard completeness check passed. Copies are in SCRATCH.

## Time and memory (before figure, same worktree)

| Figure | Value |
|---|---|
| Wall time without queue wait | 569.8 s (runner: 569.1 s) |
| Workers | 4; test times 483.3, 408.9, 416.6, 357.4 s |
| Peak of the workers (sum of RSS) | 11,584 MB |
| Peak of workers plus runner | 11,727 MB |
| Peak of the process tree | 11,891 MB |
| Least available memory | 6,752 MB |
| Load average | start 4.5, mean 6.2, maximum 14.4 |

## Line coverage of the PoshQC files

| File | Covered / measured | Percent |
|---|---|---|
| `PoshQC.Parallel.psm1` (to be changed) | 173 / 177 | 97.74 |
| `PoshQC.Testing.psm1` (to be changed) | 215 / 228 | 94.30 |
| `PoshQC.psm1` (to be changed) | 54 / 61 | 88.52 |
| `PoshQC.ParallelSchedule.psm1`, `PoshQC.ParallelCoverage.psm1` | not present | new files |
| `PoshQC.Shard.psm1` | 138 / 138 | 100.00 |
| `PoshQC.CoverageMerge.psm1` | 72 / 72 | 100.00 |
