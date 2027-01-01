# Pester Phase 0 baseline (P0-T2)

Timestamp: 2026-12-31T21-24
Command: env PATH="$PATH:<W>/.venv/bin" XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (<W> is the item worktree root)
EXIT_CODE: 0

Output Summary:
- Run started 2026-12-31T21-10 UTC, duration 777 seconds; 4 shards, all exit 0; merged JUnit and coverage written.
- Counts from `artifacts/pester/pester-junit.xml`: 34488 tests, 0 failures, 0 errors, 22 disabled (skipped or not run), 34466 passed.
- Repo-wide line coverage (`artifacts/pester/powershell-coverage.xml`): 97.07% (52059 of 53629 lines).
- Line coverage of `.claude/hooks/enforce-model-routing-receipt-records.ps1`: 100.00% (36 of 36 lines).

## Earlier attempt (environment failure, not used as the baseline)

- A first run without the `PATH` addition started 2026-12-31T20-45 UTC and exited 1 after 799 seconds: one failing test, `enforce-parallel-drift-gate-helpers.ps1.cross-runtime binding of the unresolved-drift derivation.binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`, with the message "the cross-runtime binding needs a Python interpreter". No merged artifact was written.
- Cause: the test resolves `python` or `py` on PATH, and this host provides only `python3`. Appending the worktree `.venv/bin` to PATH supplies `python`. No file changed between the two runs.

## Lock state directory

`XDG_STATE_HOME` gives this worktree its own machine test-suite lock, per owner directive OD-1; the shared memory wait script was run first.
