# Phase 0 baseline: Pester (issue #1386)

Timestamp: 2027-01-02T13-11
Command: `run-test-suite.sh pester` (launcher, no argument; the `.venv/bin` folder of the worktree appended to PATH)
EXIT_CODE: 0
Output Summary: 1105 test files, 45501 tests: 45488 passed, 0 failed, 13 skipped. Repo-wide line coverage 59216/60833 (97.34%). No failing test, so no cause has to be recorded.
Duration seconds: 436
Head: e43f5c881 (only evidence and plan files differ from the scope base)

Lanes: integration and performance files are excluded by the launcher configuration.

Two earlier starts of this run ended with launcher exit 75 (queue timeout: another run on the same machine held the suite lock). They are queue timeouts, not failures. The run was repeated after the holder ended.

| File | Lines covered | Line coverage |
| --- | --- | --- |
| `.codex/hooks/record-subagent-routing-attestation.ps1` | 201/216 | 93.06% |
| `.claude/hooks/ux-write-boundary-policy.ps1` | 171/171 | 100.00% |
| `.codex/hooks/ux-write-boundary-policy.ps1` | 171/171 | 100.00% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 139/145 | 95.86% |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 141/150 | 94.00% |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 102/102 | 100.00% |

Skipped tests by file: `BlastRadius.Regression452` 1, `BlastRadiusSpeedFirst` 1, `new-claude-worktree-session` 2 (Windows rows), `test-execution-policy.Registration` 2, `PoshQC.Comprehensive` 7 (`Install-PoshQCTool`). None belongs to this item.
