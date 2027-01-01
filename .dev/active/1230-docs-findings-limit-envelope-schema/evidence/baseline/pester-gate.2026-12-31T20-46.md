# Phase 0 baseline Pester gate (P0-T3)

Timestamp: 2026-12-31T20-25
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
ExpectedExitCode: 1
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 1097
Output Summary: 34465 passed, 1 failed, 18 skipped (4 shards; no queue timeout). Repo-wide line coverage 97.07% (52057 of 53629 lines). `.claude/lib/docs/DocsFinding.psm1` line coverage 100.00% (88 of 88 lines).

## Failing test (pre-existing)

- `tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1`: `enforce-parallel-drift-gate-helpers.ps1.cross-runtime binding of the unresolved-drift derivation.binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`. Message: `Expected a value, because the cross-runtime binding needs a Python interpreter, but got $null or empty.` The test looks for a command named `python` or `py`; the host PATH holds only `python3`. The cause is the host environment, not a file of this item.

## Source of the figures

`Invoke-PoshQCParallelTest` writes no merged `artifacts/pester/pester-junit.xml` or `artifacts/pester/powershell-coverage.xml` when a shard fails. The counts and coverage above were therefore read from the merge of the four shard outputs under `artifacts/pester/parallel/shard-<i>/`, made in SCRATCH with the gate's own functions `Test-PoshQCShardCompleteness`, `Merge-PoshQCJunitReport`, and `Merge-PoshQCCoverageReport`.
