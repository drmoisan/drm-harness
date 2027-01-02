# Final full run: pester, remediation cycle 1 (issue #1381)

Timestamp: 2027-01-02T08-39
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full run, integration and golden lanes excluded; .venv/bin of the worktree appended to PATH)
EXIT_CODE: 0
Output Summary: 44096 tests, 44083 passed, 0 failed, 13 skipped (existing skips). Repo-wide line coverage 58646 of 60265, 97.31 percent. STRUCT 202 of 202 and CMD 236 of 236, 100.00 percent, in .claude/hooks and in .codex/hooks.
Head: 04877683ca928cbe44c90585ee30a9d4107f5ec8
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 431

- 24 shards, 4 workers, each shard exit code 0. Failing tests: none. Queue timeouts: 0.
- git status --porcelain is empty after the run.

## Comparison with the Phase 0 baseline

Baseline: evidence/baseline/pester.2027-01-02T07-22.md.

| Measure | Baseline | Post-change | Result |
| --- | --- | --- | --- |
| Repo-wide line coverage | 58586 / 60205, 97.311% | 58646 / 60265, 97.314% | no drop |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .claude/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| Tests | 43838, 0 failed, 13 skipped | 44096, 0 failed, 13 skipped | no new failure; 258 cases added, 0 removed, same skips |

- This cycle added 56 cases: 44040 in the final run of the original plan, 44096 now.
- Changed-line coverage: 100 percent. No line of the four measured files is missed, so both executable lines that P1-T3 changed are covered in both trees. STRUCT is not changed by this cycle.
- Threshold: 85 percent line coverage. PowerShell has no branch gate. The bundle copies are resources with the same hash and are not measured.
