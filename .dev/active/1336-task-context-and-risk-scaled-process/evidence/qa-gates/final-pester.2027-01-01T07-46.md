Timestamp: 2027-01-01T07-46
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (with the worktree `.venv/bin` folder appended to PATH)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: the previous gate had 2 failed tests; the final QA loop was restarted on the tree that includes the merge of `origin/main` (`49c91879d`)
Trigger files: none
Duration seconds: 580
Output Summary:
- 36452 passed, 0 failed, 19 skipped; 36471 test cases in the merged JUnit report.
- One earlier attempt ended with exit 75, a launcher queue timeout. No test ran in it.
- The two `RE-SAMPLE` cases of `Get-ReviewFindingReport.Tests.ps1` that failed in the previous gate pass; `f0f705813` from `origin/main` corrects them.
- The process-reduction ledger suites pass: `ProcessReductionLedger` (69), its `Index` (15) and `Replay` (4) suites, `ProcessReductionChain` (56), and `ProcessReductionChain.Ledger` (5).
- The figures below are from the merged coverage report of this run. Pester does not measure branch coverage.
- Repository: line 97.16% (53495/55060).
- `.claude/hooks/enforce-batch-budget-route.ps1` and its `.codex` copy: line 96.00% (48/50) each.
- `.claude/hooks/enforce-powershell-batch-budget.ps1` and `enforce-python-batch-budget.ps1`: line 94.08% (143/152) each.
- `.codex/hooks/enforce-powershell-batch-budget.ps1` and `enforce-python-batch-budget.ps1`: line 95.80% (114/119) each.
- `.claude/hooks/validate-executor-output.ps1`: line 100% (180/180).
- `.claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1`: line 100% (108/108).
- `.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1`: line 100% (48/48).
