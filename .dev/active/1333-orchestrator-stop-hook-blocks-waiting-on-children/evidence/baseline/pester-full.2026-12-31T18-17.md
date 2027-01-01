# Phase 0 baseline: full Pester suite with coverage (P0-T2)

Timestamp: 2026-12-31T18-04
Command: env PATH="<worktree>/.venv/bin:$PATH" sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary: 34434 passed, 0 failed, 18 skipped, 4 not run (four shards); repository line coverage 97.07% (52015 of 53586 lines); wall clock 538.71 seconds.

Pass type: full
Tier: CURRENT
Duration seconds: 539

| File | Lines covered | Line coverage | Missed lines |
|---|---|---|---|
| `.claude/hooks/validate-orchestrator-output.ps1` | 147 of 148 | 99.32% | 170 |
| `.claude/hooks/validate-orchestrator-output-routing.ps1` | 27 of 28 | 96.43% | 125 |

`.claude/hooks/subagentstop-running-child.ps1` does not exist at baseline. No branch figure applies, because Pester does not measure branch coverage. The tree was unmodified except for the plan checklist and the P0-T1 evidence file.

## Earlier attempts

1. 2026-12-31T17-43, exit 1: 34433 passed, 1 failed. The failing test was `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation` in `enforce-parallel-drift-gate-helpers.Tests.ps1`. Cause: the test looks up a command named `python`, and the host PATH has only `python3`. This is a host condition, not a repository defect. The repeat, and every later run in this plan, puts the worktree's own `.venv/bin` on PATH, which supplies `python`. No test or source file was changed.
2. Two queue timeouts (exit 75), in the attempts started after 2026-12-31T17-52 and at 2026-12-31T18-02: the machine test-suite lock was held by another worktree's run. These are queue timeouts, not failures.
