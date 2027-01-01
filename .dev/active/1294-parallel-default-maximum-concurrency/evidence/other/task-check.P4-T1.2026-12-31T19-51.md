# Task check: P4-T1

Timestamp: 2026-12-31T19-51
Command: see the command list below
EXIT_CODE: 0
Output Summary: static checks clean; pytest selection 30 passed, 0 failed; Pester selection 12 passed, 0 failed.

## Changed files

- `tests/fixtures/blast_radius/historical-runs/harness-learnings-2026-11-09.json` (new)
- `tests/scripts/dev_tools/test_blast_radius_historical_runs.py`
- `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1`
- `.dev/active/1294-parallel-default-maximum-concurrency/evidence/other/replay-harness-learnings-2026-11-09.2026-12-31T19-30.md` (new, replay evidence)

## Selection and rule

The task changes test files and a fixture only. The selection is the two changed test files, which are the tests that read the new fixture (the existing historical-run cases enumerate their three runs by name, so they read the unchanged fixtures).

## Commands

| Step | Command | EXIT_CODE | Findings |
|---|---|---|---|
| Black check | `poetry run black --check tests/scripts/dev_tools/test_blast_radius_historical_runs.py` | 0 | 0 (1 file would be left unchanged) |
| Ruff | `poetry run ruff check` on the same file | 0 | 0 |
| Pyright | `poetry run pyright` on the same file | 0 | 0 errors |
| Invoke-Formatter check | PoshQC settings `pssa.settings.psd1` on `BlastRadius.HistoricalRuns.Tests.ps1` | 0 | no change |
| PSScriptAnalyzer | same settings, same file | 0 | 0 |
| pytest selection | launcher `pytest` suite, `tests/scripts/dev_tools/test_blast_radius_historical_runs.py` | 0 | 30 passed, 0 failed |
| Pester selection | launcher `pester` suite, `-TestPath tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 0 | 12 passed, 0 failed (JUnit) |

## Acceptance

- Both files pass, and the replay evidence records both sections: `safety_first` 28 edges, 0 tolerated, 8 cohorts; `speed_first` 0 edges, 28 tolerated, 1 cohort (AC-20).
- Tests were run under owner directive OD-5 (memory wait script, at most three suites at once, `XDG_STATE_HOME` under the worktree `artifacts/test-state`).
