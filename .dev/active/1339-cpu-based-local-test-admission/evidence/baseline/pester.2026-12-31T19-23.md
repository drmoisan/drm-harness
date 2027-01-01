# Pester baseline (P0-T2)

Timestamp: 2026-12-31T19-23
Command: env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
Output Summary: 34432 passed, 2 failed, 18 skipped, 4 not run (excluded lanes), 4 workers, 1388.5 s. Both failures are outside the files of this feature and pass when their file is run alone (see below). Repo-wide line coverage is 97.06 percent.

Sampler: exactly one `SCRATCH/issue-1339-sampler.py` was running before the start. `SCRATCH/samples.jsonl` has 248 rows of this run.

## Counts per shard

| Shard | Exit code | Passed | Failed | Skipped | Not run |
|---|---|---|---|---|---|
| 1 | 1 | 8645 | 1 | 0 | 0 |
| 2 | 1 | 9262 | 1 | 10 | 2 |
| 3 | 0 | 8689 | 0 | 0 | 2 |
| 4 | 0 | 7836 | 0 | 8 | 0 |

## Failing tests and re-runs alone

| File and test | First result | Re-run alone |
|---|---|---|
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1`: names the drifted source path in the rejection message | IndexOutOfRangeException after 16.6 s, while other suites used the machine | Exit 0, 26 passed, 0 failed. Classified as an effect of the overlapping load. |
| `tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1`: binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation | No `python` command on PATH of this session | Exit 1 with the same PATH. Exit 0, no failure, with `PATH=<worktree>/.venv/bin:$PATH` before the launcher. Classified as a missing prerequisite of the session. |

Later full Pester runs of this plan put `<worktree>/.venv/bin` first on PATH, so that the interpreter that the test requires is present.

## Line coverage

The launcher writes no merged report when a shard fails. The values are the union of the four shard reports (`powershell-coverage.xml`, JaCoCo line counters): 520 files, 53586 lines, 52013 covered.

| File | Lines | Covered | Percent |
|---|---|---|---|
| `.claude/hooks/test-execution-policy.ps1` | 173 | 173 | 100.0 |
| `.claude/hooks/test-execution-lock-decision.ps1` | 44 | 44 | 100.0 |
| `.claude/hooks/test-execution-lock.ps1` | 46 | 42 | 91.3 |
| `.claude/hooks/enforce-test-execution-policy.ps1` | 132 | 121 | 91.67 |
| `.codex/hooks/test-execution-policy.ps1` | 173 | 173 | 100.0 |
| `.codex/hooks/test-execution-lock-decision.ps1` | 44 | 44 | 100.0 |
| `.codex/hooks/test-execution-lock.ps1` | 46 | 44 | 95.65 |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 137 | 135 | 98.54 |
| `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` | 131 | 123 | 93.89 |
