# Phase 0 baseline: pester (issue #1381)

Timestamp: 2027-01-02T07-22
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full run, integration and golden lanes excluded; .venv/bin of the worktree appended to PATH)
EXIT_CODE: 0
Output Summary: 43838 tests, 43825 passed, 0 failed, 13 skipped (existing skips). Repo-wide line coverage 58586 of 60205, 97.31 percent. STRUCT 175 of 175 and CMD 233 of 233, 100.00 percent, in .claude/hooks and in .codex/hooks.
Duration seconds: 453
Head: 5613186bb03aa7ed35b9bd80383ad8da30b9914e

- Local run, because this item is a fast-mode epic child without the S9 comparison.
- 24 shards, 4 workers, each shard exit code 0. Failing tests: none. Queue timeouts: 0.
- git status --porcelain is empty after the run.

| File | Covered / total | Line coverage |
| --- | --- | --- |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175 | 100.00% |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175 | 100.00% |
| .claude/hooks/ux-write-boundary-command.ps1 | 233 / 233 | 100.00% |
| .codex/hooks/ux-write-boundary-command.ps1 | 233 / 233 | 100.00% |
