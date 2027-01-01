Timestamp: 2027-01-01T10-50
Command: sh SCRATCH/issue-1336-static.sh; sh SCRATCH/issue-1336-direct-task.sh (-Mode gate); then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pester -TestPath <selection>, pytest <selection> --cov=scripts.dev_tools --cov-branch, jest-extension <test files> --coverage --coverageThreshold={}, and jest <test files> --coverage --coverageThreshold={}
EXIT_CODE: 0
Output Summary:
- Remediation gate of cycle 2, run inline. Gated commit `374001d43` (cycle commit `8f7255434` plus one gate fix). The only uncommitted files were the remediation plan and one task-check record.
- Static stages and contract checks: every step exit 0, 0 findings, no file rewritten.
- Direct dot-folder checks: 18 files, 0 with findings, 0 with format differences.
- Unit stage: Pester 1612 cases, 0 failures, 0 errors, 6 skipped; pytest 1536 passed; Jest (extension) 1701 passed, 61 suites; Jest (root) 1701 passed, 61 suites.
- Both listed copies of `enforce-batch-budget-route.ps1` have 49 of 49 lines covered (100%).

## Static Stages and Stage 6

| Command | Exit code | Findings |
|---|---|---|
| `poetry run black --check .` | 0 | 0 (1085 files unchanged) |
| `poetry run ruff check .` | 0 | 0 |
| `poetry run pyright` | 0 | 0 |
| `npm run format:check`, `npm run lint`, `npm run typecheck` (root) | 0 each | 0 |
| `npx prettier --check`, `npm run lint`, `npm run typecheck` (extension) | 0 each | 0 |
| `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze` (branch module) | 0 each | 0 |
| `Invoke-PoshQCLeakScan` | 0 | 0 failures (1015 files, 81 findings, 79 exempt, 2 allowlisted) |
| `python -m scripts.dev_tools.check_quality_tiers` | 0 | 0 (41 entries) |
| `python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

Architecture-boundary stage: the repository defines no such command.

## Direct Checks for Files Below Dot Folders

On Linux the PoshQC analyze and format stages skip every file below a folder whose name starts with a dot, so the two results above do not cover those files. A direct `Invoke-ScriptAnalyzer` run and a direct `Invoke-Formatter` comparison with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` covered every PowerShell file below a dot folder that `git diff --name-only origin/main...HEAD` lists: 18 files, 0 findings, 0 differences, no file written. `git status --porcelain` beside that run:

```text
 M .dev/active/1336-task-context-and-risk-scaled-process/remediation-plan.2027-01-01T09-47.md
?? .dev/active/1336-task-context-and-risk-scaled-process/evidence/other/task-check.P1-T2.2027-01-01T10-02.md
```

## Unit Selection

Rule: as P1-T3 states it, with these additions.

- Pester: the files under `tests/scripts/` that match `(python|powershell)-batch-budget|enforce-batch-budget-route`, plus the six named suites; 30 files. `codex-pretooluse-integration.Tests.ps1` matches the search and is not run, because its name is in the integration lane.
- pytest: the six named push-down files, plus the tests that import or name the changed Python validator modules of this branch, so that the coverage report describes those modules.
- Jest: the three named push-down files, plus the validate tests of the changed TypeScript modules of this branch; 61 files, given as literal `.test.ts` names to both suites.

## Coverage

| Copy | Lines covered | Line % | Prior figure |
|---|---|---|---|
| `.claude/hooks/enforce-batch-budget-route.ps1` | 49 of 49 | 100 | 96.00 |
| `.codex/hooks/enforce-batch-budget-route.ps1` | 49 of 49 | 100 | 96.00 |
| claude-customizations bundle copy | not listed | not listed | not listed |
| codex-and-agents-customizations bundle copy | not listed | not listed | not listed |

The two bundle copies are byte-identical to the listed copies (one SHA-256 digest for all four). The prior figure is from `coverage-comparison.2027-01-01T07-46.md`. All other percentages in these runs cover a selection only and are not gate figures.

Reports, all written after `374001d43` and each under a `selection` run-scope record: `artifacts/pester/powershell-coverage.xml`, `artifacts/python/lcov.info`, `coverage/lcov.info`, and `extensions/drm-harness/coverage/lcov.info`.

## Restart

The first PowerShell selection passed (1608 cases, 0 failures), but both listed copies were at 95.92% (47 of 49), below 96.00%. The fix of P1-T1 removed one covered line; the two uncovered lines were the `catch` block of `Test-BatchBudgetLargePathRoute`, as before. Fix: the test `BUD-READ-FAILURE` in both `RouteDecision` suites, the stored patch written again (`git apply -R --check` exit 0), commit `374001d43`, and the gate restarted from the static stages. A first form of the test called the hook, which also calls the mocked function outside the `try`, and failed 2 cases in each suite run; the committed form calls the function under test.

## Timing

| Figure | Value |
|---|---|
| Gate start to end (UTC) | 10:03:10 to 10:50:40 |
| Gate duration | 2850 s |
| Static stages and contract checks | three runs: 10:03:10 to 10:05:39, 10:05:47 to 10:08:27, and 10:38:09 to 10:40:17 |
| Launcher queue timeouts (exit 75) inside the gate | 15, about 90 s each, about 1350 s |
| Queue timeouts in the task checks before the gate | 3 |
| Successful runs | pester 10:22:58 to 10:26:25 and 10:42:19 to 10:44:45; pytest 10:45:06 to 10:46:44; jest-extension 10:50:19 to 10:50:23; jest 10:50:37 to 10:50:40 |

Each queue timeout was caused by suites of other worktrees holding the machine test-suite lock; each run was repeated.

## Deviations

- The first run of the extension Prettier step exited 2, because the scratch script ran it from the repository root. The script was corrected and the static stages were run again from the first step.
- The first Jest runs of the gate passed (61 suites each) but were recorded with run scope `full`, because the arguments were path patterns. Both suites were run again with literal file names.
- One gate fix needed its own commit, because amending `8f7255434` would rewrite history.

## Hook Refusals

- `TEST_EXECUTION_POLICY_BLOCKED` (local integration lane): the PowerShell selection named `codex-pretooluse-integration.Tests.ps1`. The selection was issued again without that file, the form the refusal documents. See `evidence/other/lane-exclusion.2027-01-01T10-50.md`.
