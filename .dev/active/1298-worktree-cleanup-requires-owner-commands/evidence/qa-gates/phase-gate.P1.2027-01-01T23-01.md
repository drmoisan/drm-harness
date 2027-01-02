Timestamp: 2027-01-01T23-01
Command: sh SCRATCH/rem-gate.sh (the stages below, in order, on the working tree above a442464a8)
EXIT_CODE: 0
Output Summary: every stage passed in one pass with 0 failures, and the tree was unchanged by the gate.

An earlier start of this gate was stopped during stage 1, before any result, because a header comment of the standalone adapter was re-wrapped. The gate then ran from stage 1.

| Stage | Command | Exit | Result |
|---|---|---|---|
| 1 Format, PowerShell | Invoke-Formatter in check mode on the hook, library, and matching test trees | 0 | 1075 files, 0 to rewrite |
| 1 Format, shell and Python | shfmt -d; black --check . | 0 | no difference; 1087 files unchanged |
| 2 Lint, PowerShell | Invoke-ScriptAnalyzer on the same 1075 files | 0 | 0 findings |
| 2 Lint, shell and Python | shellcheck; ruff check . | 0 | 0 findings |
| 3 Type check | pyright | 0 | 0 errors, 0 warnings |
| 4 Architecture and parity | Invoke-HarnessGeneration.ps1 -Check; leak scan; check_quality_tiers; cmp of the three hook files and copies; git diff --check | 0 | no drift; 0 failures; 42 entries OK; 3 identical; clean |
| 5 Unit, Pester | run-test-suite.sh pester -TestPath (union selection of P1-T1 to P1-T4, all enforce-*-worktree-removal-gate*.Tests.ps1 suites, four codex suites) -Coverage | 0 | 2334 passed, 0 failed, 193.92 s; one queue timeout (exit 75) before the run |
| 5 and 6 Unit and contract, pytest | run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | 0 | 14 passed |
| 7 Integration | runs in CI | - | not run locally |

Line coverage of this run, compared with coverage-comparison.2027-01-01T21-53 and pester-final.2027-01-01T21-52:

| File | Before | After | Uncovered lines | Changed lines of this cycle uncovered |
|---|---|---|---|---|
| .claude/hooks/hook-standalone-worktree-removal.ps1 | 55/55, 100.00% | 63/63, 100.00% | none | none |
| .claude/hooks/enforce-worktree-removal-gate-standalone.ps1 | 39/42, 92.86% | 65/68, 95.59% | 64, 65, 67 | none |
| .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | 96.20% | 82/85, 96.47% | 98, 99, 101 | none |

The uncovered lines are the bodies of the two git seams, which this cycle does not change and which unit tests mock. The repository total of a selection run is not a repository figure.
Inventory check: each TEST row of `## Requirement Test Inventory` resolves to at least one passing row of this run.
