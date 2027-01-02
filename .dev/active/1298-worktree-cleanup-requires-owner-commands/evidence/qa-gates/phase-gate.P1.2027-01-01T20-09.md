Timestamp: 2027-01-01T20-09
Command: static stages over `.claude/hooks`, `.claude/lib`, and the Claude test folders; `run-test-suite.sh pester -TestPath <the four P1 gate suites>`; `run-test-suite.sh bats`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Format: 1057 PowerShell files, 0 rewritten; shfmt exit 0; black 1086 files unchanged.
- Lint: PSScriptAnalyzer 0 findings; shellcheck exit 0; ruff exit 0.
- Types: pyright 0 errors.
- Architecture: leak scan 1046 files, 0 failures; quality tiers OK (41 entries, 41 projects).
- Unit union, pester: 38 passed, 6 failed. Unit union, bats: 816 passed, 3 failed.
- Contract: harness generation reports no drift.
- Accepted failures, and the only failures: R-090 `allows a recorded named parallel planning worktree`, R-091 `allows a recorded detached parallel planning worktree`, and R-170 `allows a merged standalone worktree that satisfies S1 to S7`, each in the parallel and in the epic gate suite; R-250 `remove_worktree_safe passes core.longpaths`, R-251 `cleanup_consolidation_on_abort passes core.longpaths`, and R-252 `remove_detached_worktree passes core.longpaths`.
- The gate passes under the plan's expected-failure list. It ran inline, because a concurrent gate cannot accept expected failures. The stages ran on a tree equal to the [P1-T1] commit, before any edit of Phase 2.
