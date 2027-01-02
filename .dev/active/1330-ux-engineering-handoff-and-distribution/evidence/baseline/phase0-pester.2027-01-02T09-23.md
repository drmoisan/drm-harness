# Phase 0 baseline: Pester (issue #1330)

Timestamp: 2027-01-02T09-23
Head: a06f77e71 (no source file differs from the merged tree 71cd4d59a)
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (`Invoke-PoshQCParallelTest` in coverage mode, 4 workers; the worktree `.venv/bin` is appended to PATH)
EXIT_CODE: 0
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`)
Pass type: full
Tier: CURRENT
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause is recorded
Duration seconds: 455

Output Summary: 1084 test files; 44337 tests: 44324 passed, 0 failed, 13 skipped. Repository line coverage 97.31 percent. Pester measures no branch coverage.

## Coverage

| Scope | Lines | Line coverage |
| --- | --- | --- |
| Repository | 58670 / 60289 | 97.31% |
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` | 84 / 84 | 100.00% |
| `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | 148 / 150 | 98.67% |

## Skipped tests

Host conditions: 7 of `Install-PoshQCTool`, 2 Windows-only tests of `new-claude-worktree-session.ps1`, 2 registry tests of `enforce-test-execution-policy`, 1 of the blast-radius regression corpus (#452), and 1 of `BlastRadiusSpeedFirst`. Files that end with `integration.tests.ps1` run in CI only.
