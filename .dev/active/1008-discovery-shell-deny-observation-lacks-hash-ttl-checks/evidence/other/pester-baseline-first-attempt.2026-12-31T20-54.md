# P0-T2 first Pester baseline attempt (issue #1008)

Timestamp: 2026-12-31T20-29
Command: env XDG_STATE_HOME=artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
Output Summary: 34484 tests, 1 failed, 18 skipped, 34465 passed over 4 shards; 1055.94 s. No merged artifact was written because one shard was not green, so these figures come from `artifacts/pester/parallel/shard-<i>/`. Union line coverage of the shards: repository 52057 of 53629 (97.07%); `DiscoveryCapability.psm1` 193 of 194 (99.48%).

Failing test (pre-existing, environment-related, on the unmodified tree):

- `tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1`: `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`. Message: "Expected a value, because the cross-runtime binding needs a Python interpreter, but got $null or empty."

Cause: the test looks up a command named `python` or `py`. The host PATH holds only `python3`. CI installs `python` on PATH.

Correction: the gate was re-run with the worktree's `.venv/bin`, which holds `python`, appended to the end of PATH for that process only. No repository file, test, or setting was changed. The re-run is the `Phase 0 baseline`, recorded in `evidence/baseline/pester-baseline.*.md`, and the final gate uses the same form.
