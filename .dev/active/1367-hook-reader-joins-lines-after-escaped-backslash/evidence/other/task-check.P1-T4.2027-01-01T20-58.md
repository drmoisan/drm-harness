Timestamp: 2027-01-01T20-53
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the 14 files below>
EXIT_CODE: 0
Output Summary:
- Changed files: the four copies of hook-command-payload.ps1 in the plan's Write Set. All four have sha256 717f2591f5eb121d68a947d5557ecaf2fdd74dea8caaad22fab0309e1ac03dde and 498 lines.
- Format and analyzer (sh SCRATCH/issue-1367-files.sh, exit 0): no formatter change, 0 findings.
- Pester selection: 3903 passed, 0 failed, 0 skipped. Every LC-01 to LC-19 and GC-01 to GC-12 row passed (1822 rows), and the three probe rows.
- Pytest selection (launcher pytest suite, the five contract test files of Scope Decisions, 2027-01-01T20-55): exit 0, 45 passed, 0 failed.
- Queue timeouts (exit 75) before the recorded runs: 3 for Pester, 1 for pytest. They ran no test.
- The code of the function equals the measured candidate "heredoc as today"; only the help text differs from it.

Selection rule: the list under "Existing tests that assert joined lines" of the plan.

- tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1
- tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1
- tests/scripts/claude-hooks/hook-command-payload.Tests.ps1
- tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1
- tests/scripts/claude-hooks/enforce-promotion-mcp-only.Issue824.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1
- tests/scripts/claude-hooks/enforce-docs-complete-gate-target.Tests.ps1
- tests/scripts/claude-hooks/enforce-docs-complete-gate-compound.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classification.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1
- tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1
- tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1
