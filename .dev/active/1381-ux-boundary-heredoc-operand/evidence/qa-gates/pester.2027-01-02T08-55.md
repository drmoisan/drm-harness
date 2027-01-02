# Final full run: pester, after the integration sync (issue #1381)

Timestamp: 2027-01-02T08-55
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full run, integration and golden lanes excluded; .venv/bin of the worktree appended to PATH)
EXIT_CODE: 0
Output Summary: 44595 tests, 44582 passed, 0 failed, 13 skipped (existing skips). Repo-wide line coverage 58730 of 60349, 97.32 percent. STRUCT 202 of 202 and CMD 236 of 236, 100.00 percent, in .claude/hooks and in .codex/hooks.
Head: ad1feb3a49588e11f8c9cbf1c772a73e3a32e799
Pass type: full
Tier: CURRENT
Restart reason: none (new run, because the integration branch moved and was merged)
Trigger files: the 164 files of the merge, listed by group in integration-sync.R1 under evidence/other/
Duration seconds: 451

- 24 shards, 4 workers, each shard exit code 0. Failing tests: none. Queue timeouts: 0.
- git status --porcelain is empty after the run.

## Comparison with the Phase 0 baseline

Baseline: evidence/baseline/pester.2027-01-02T07-22.md.

| Measure | Baseline | Post-change | Result |
| --- | --- | --- | --- |
| Repo-wide line coverage | 58586 / 60205, 97.311% | 58730 / 60349, 97.317% | no drop |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 175 / 175, 100.00% | 202 / 202, 100.00% | no drop |
| .claude/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| .codex/hooks/ux-write-boundary-command.ps1 | 233 / 233, 100.00% | 236 / 236, 100.00% | no drop |
| Tests | 43838, 0 failed, 13 skipped | 44595, 0 failed, 13 skipped | no new failure; 758 cases added, 1 removed, same skips |

- Changed-line coverage: 100 percent. No line of the four measured files is missed.
- Threshold: 85 percent line coverage. PowerShell has no branch gate.

## Differences by origin

From this issue, 258 cases, the same number as in pester.2027-01-02T08-39.md: ux-write-boundary-command.PlainForms.Tests.ps1 140, ux-write-boundary-command-structure.Tests.ps1 74, and enforce-ux-write-boundary.Tests.ps1 of both runtimes 44. Coverage changes: the four files of the table.

From the merge of issue #1328, 500 cases added and 1 removed:

| Test file | Added | Removed |
| --- | --- | --- |
| ux-skills-and-agents-contract.Tests.ps1 (new) | 385 | 0 |
| enforce-ux-agent-write-scope.Tests.ps1 (new) | 86 | 0 |
| hook-dependency-guard-completeness.Tests.ps1 (one case per hook file) | 12 | 0 |
| Resolve-DelegationModel.Tests.ps1 | 6 | 0 |
| hook-dependency-failure.Claude.Tests.ps1 | 4 | 0 |
| PreToolUsePayload.Contract.Tests.ps1 (cases per registered hook) | 3 | 0 |
| enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 (one case per suite) | 2 | 0 |
| CodexDeployment.Parity.Tests.ps1 | 1 | 0 |
| ux-hooks.Registration.Tests.ps1 | 1 | 1 |

The removed case is `registers enforce-ux-write-boundary last in the Claude group`. Issue #1328 replaced it, because its write-scope hook is now the last entry of that group. The only coverage change of the merge is the new file .claude/hooks/enforce-ux-agent-write-scope.ps1, 84 of 84 lines, 100.00%. No other measured file changed its figures.
