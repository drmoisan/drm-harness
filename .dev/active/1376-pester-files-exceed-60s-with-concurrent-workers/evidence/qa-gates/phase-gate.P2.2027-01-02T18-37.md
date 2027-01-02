# Phase Gate P2 (Issue #1376)

Timestamp: 2027-01-02T18-37
Command: PoshQC format, PoshQC analyze, and Invoke-PoshQCLeakScan over the repository; then nice sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union below>
EXIT_CODE: 0
Output Summary: every stage passed in one pass. Unit stage: TOTAL tests 2707 failed 0 skipped 0.

Commit under test: fa0dd4a4fb93441cf76b893eed18dda1076d7a58

| Stage | Result |
|---|---|
| 1 Format | exit 0; no file rewritten (the working tree stayed clean) |
| 2 Analyzer | exit 0; no findings |
| 3 Type check | not applicable to PowerShell |
| 4 Architecture boundary | no separate PowerShell check is defined; Leak scan: 1216 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures. exit 0 |
| 5 Unit tests | exit 0; TOTAL tests 2707 failed 0 skipped 0 |
| 6 Contract and schema | no contract file changed; not applicable |

The gate ran inline, because it is the last gate before the final QA phase.

Union rule: the test selections of the tasks of this phase, each as recorded in its task check, without duplicates.

| File | Tests | Failed | Skipped | Time |
|---|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | tests 1063 | failed 0 | skipped 0 | 10.206 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` | tests 9 | failed 0 | skipped 0 | 0.922 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1` | tests 6 | failed 0 | skipped 0 | 0.166 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | tests 107 | failed 0 | skipped 0 | 4.295 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.RowsPart2.Tests.ps1` | tests 119 | failed 0 | skipped 0 | 4.886 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` | tests 135 | failed 0 | skipped 0 | 3.824 s |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | tests 117 | failed 0 | skipped 0 | 3.506 s |
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 5.897 s |
| `tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1` | tests 42 | failed 0 | skipped 0 | 3.582 s |
| `tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1` | tests 7 | failed 0 | skipped 0 | 0.109 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart3.Tests.ps1` | tests 104 | failed 0 | skipped 0 | 5.229 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` | tests 194 | failed 0 | skipped 0 | 7.135 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.SingleMerge.Tests.ps1` | tests 55 | failed 0 | skipped 0 | 1.301 s |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.LaterGates.Tests.ps1` | tests 130 | failed 0 | skipped 0 | 5.182 s |
| `tests/scripts/codex-hooks/codex-pretooluse-transport.PayloadShape.Tests.ps1` | tests 6 | failed 0 | skipped 0 | 8.173 s |
| `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` | tests 91 | failed 0 | skipped 0 | 8.770 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1` | tests 104 | failed 0 | skipped 0 | 4.801 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | tests 77 | failed 0 | skipped 0 | 4.176 s |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuardDeny.Tests.ps1` | tests 196 | failed 0 | skipped 0 | 5.066 s |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Validators.Tests.ps1` | tests 68 | failed 0 | skipped 0 | 2.701 s |
| `tests/scripts/codex-hooks/codex-pretooluse-transport.SafePayload.Tests.ps1` | tests 3 | failed 0 | skipped 0 | 6.419 s |
| `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Deployment.Tests.ps1` | tests 69 | failed 0 | skipped 0 | 6.773 s |
