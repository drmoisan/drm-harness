# Self-review (P3-T5)

Timestamp: 2026-12-31T23-16
Command: resolve_policy_audit_template_asset with the selectors `template`, `code-review-template`, and `feature-audit-template`; git diff origin/main...HEAD; python3 -I SCRATCH/acmap.py (looks up each named test case in the JUnit files of the final Pester run); poetry run python -m scripts.dev_tools.validate_json --verbose; poetry run python -m scripts.dev_tools.format_json --check --verbose
EXIT_CODE: 0 for the resolver, the diff, and the test lookup; 1 for each of the two JSON tools, because of files outside this feature (see JSON)
Output Summary: every applicable checklist item and all 16 acceptance criteria pass. There is no FAIL row. Four notes and one open operational item are listed at the end.

Scope: diff from merge base `9aec8aca0` to `454a48bba`. Changed languages: PowerShell and JSON. Windows sharing behavior was not probed: the lock probe ran on Linux only.

Evidence short names: STATIC = `static-powershell.2026-12-31T22-55.md`; PESTER = `pester.2026-12-31T23-07.md`; PYTEST = `pytest.2026-12-31T23-12.md`; JEST = `jest-extension.2026-12-31T23-13.md`; COST = `../other/cost-measurements.2026-12-31T22-34.md`; PROBE = `../other/linux-lock-probe.2026-12-31T22-50.md`.

## Policy audit template

### Unit test policy

| Item | Status | Evidence |
|---|---|---|
| Independence | PASS | Each case builds its own in-memory lock table; the suite ran in 4 parallel shards without a failure. |
| Isolation | PASS | Cost, decision, attempt, launcher, and wording cases are in separate files; each case has one rule ID. |
| Fast execution | PASS | SEL-PS with 2740 tests ran in 170.5 s; no case waits in real time. |
| Determinism | PASS | Clock, sleep, processor count, and file operations are injected. |
| Readability and maintainability | PASS | Each case name starts with the ID of the plan's inventory and states the expected behavior. |
| Baseline coverage documented | PASS | `../baseline/` holds the Pester, pytest, and Jest baselines. |
| No coverage regression | PASS | Pester 97.06 to 97.10; pytest 98.00 line and 95.50 branch, unchanged; Jest 97.73 line and 95.26 branch, unchanged. |
| Changed files meet thresholds | PASS | Lowest changed file: 91.67 percent (PESTER). |
| New code coverage at least 90 percent | PASS | All measured changed lines are covered in each of the nine measured files. |
| Comprehensive coverage | PASS | All rows of the plan's Spec Rule Test Inventory have a named case. |
| Positive flows | PASS | LAUNCH-SELECTION-BESIDE-FULL-*, DEC-BELOW-BUDGET, ADM-ADMIT-EFFECTS. |
| Negative flows | PASS | CFG-*-INVALID, LAUNCH-INVALID-KEY, FAIL-LIVE-INVALID. |
| Edge cases | PASS | DEC-EQUAL-BUDGET, DEC-ONE-ABOVE-BUDGET, TIME-* at each limit, RSV-TIE-BY-HASH. |
| Error handling | PASS | FAIL-OTHER-ERROR-RETHROWN, REL-DELETE-FAILS-IGNORED, LAUNCH-THROW-RELEASES. |
| Concurrency | PASS | ADM-RACE-ONE-ADMITTED and PROBE. |
| State transitions | PASS | LAUNCH-OVER-BUDGET-WAITS-THEN-RUNS, LAUNCH-RETRY-KEEPS-PLACE. |
| Clear failure messages | PASS | Exact-text assertions; DEC-EXHAUSTIVE prints the first failing combination. |
| Arrange-Act-Assert | PASS | The three phases are in this order in the new cases. |
| Document intent | PASS | Comment help in each new test file; IDs in names. |
| Avoid external dependencies | PASS | No test starts a suite or uses the machine lock directory. Two default-operation cases read committed files. |
| Mocks and stubs | PASS | One shared in-memory table, `TestExecutionLockTable.Helpers.ps1`. |
| Environment stability | PASS | No temporary file, `TestDrive`, or `Start-Sleep` in the added test lines. The case that sets `XDG_STATE_HOME` restores it. |
| Pre-submission review | PASS | This document. |

### Code change policy

| Item | Status | Evidence |
|---|---|---|
| Clarify the objective | PASS | `spec.md`, issue 1339. |
| Read existing change plans | PASS | `plan.2026-12-31T13-08.md` and its resume notes. |
| Document the plan | PASS | Same plan, with each task checked off in its own commit. |
| Simplicity first | PASS | One shared lock, one gate, and one file per run or waiter; no service process. |
| Reusability | PASS | The file operations sit in one table that the launcher, helper, and tests share. |
| Extensibility | PASS | Costs are configuration keys with defaults; a new suite needs no code change. |
| Separation of concerns | PASS | Pure rules are in the decision helper and file access is in the lock helper. |
| Cohesive modules | PASS | No production file was added; each change is in the file that owns the concern. |
| At or below 800 lines | PASS | Largest changed file: 736 lines (`test-execution-admission.Tests.ps1`), above the 700-line advisory tier. See the notes. |
| Public and internal parts | PASS | COMPAT-SIGNATURES covers the kept function signatures. |
| No circular dependencies | PASS | The launcher loads the helpers; the helpers do not load the launcher. |
| Descriptive names | PASS | Example: `Get-TestExecutionAdmissionDecision`. |
| Docs | PASS | Each new function has comment help; both skills are updated. |
| Comments state why | PASS | Example: the reason that `XDG_STATE_HOME` is not read. |
| Formatting | PASS | STATIC: 0 of 2036 files rewritten. |
| Linting | PASS | STATIC: 0 findings. |
| Type checking | N/A | No Python or TypeScript file changed; PowerShell has no type checker. |
| Testing | PASS | PESTER, PYTEST, JEST: 0 failed. |
| Full toolchain loop | PASS | The second pass is clean from the format step to the last suite. The first pass stopped at the Pester suite. |
| Explicit reporting | PASS | One artifact for each gate, including the failed pass. |
| Summarize changes | PASS | Commit messages. |
| Design choices explained | PASS | `spec.md`. |
| Update supporting documents | PASS | `test-execution-policy` and `execution-environment` skills in all four copies. |
| Provide next steps | PASS | Section Notes and open item. |
| Temporary files removed | PASS | All helper scripts are in SCRATCH, outside the repository; the worktree is clean. |

### PowerShell

| Item | Status | Evidence |
|---|---|---|
| Invoke-Formatter | PASS | STATIC. |
| PSScriptAnalyzer | PASS | STATIC. |
| Fix all findings | PASS | 0 findings; no suppression added. |
| PowerShell 5.1 and 7.6+ compatible | N/A | The launcher and hooks run under `pwsh`, and the unchanged code already used .NET members that 5.1 does not have. All tests ran on 7.7.1. |
| Advanced functions | PASS | Each new function has `CmdletBinding`. |
| Parameter validation | PASS | `Mandatory` and type constraints; configuration ranges are checked in the policy helper. |
| Avoid global state | PASS | None added. |
| Error handling | PASS | Only sharing and access errors mean busy; every other error closes the handles and is rethrown. |
| Cohesive, at or below 800 lines | PASS | Production files: at most 464 lines. |
| Approved verbs | PASS | The analyzer rule reports no finding. |
| Comments state why | PASS | See above. |
| Format, analyze, and test steps | PASS | STATIC, PESTER. |
| Type check step | N/A | Not applicable to PowerShell. |
| Rerun loop if needed | PASS | One restart, from P3-T1. |
| Pester 6 | PASS | `Describe`, `Context`, `It`, `BeforeAll`, `-ForEach`. |
| PoshQC configuration | PASS | The launcher starts `Invoke-PoshQCParallelTest` with the repository settings. |
| Focused unit tests | PASS | See Isolation. |
| Behavior over implementation | PASS | Decisions, exit codes, file state, and message text are asserted. Event order is asserted where the specification sets it. |
| Mocking used sparingly | PASS | Only file, clock, and process seams. |
| Organization mirrors code | PASS | `tests/scripts/claude-hooks`, `codex-hooks`, `claude-skills/test-execution-policy`, `claude-runtime`. |
| File naming | PASS | `*.Tests.ps1`; the shared helper is `*.Helpers.ps1`. |
| Describe, Context, It structure and grouping | PASS | Contexts follow the rule groups of the specification. |
| Test comments | PASS | File help and rule IDs. |
| No alternative test runner | PASS | Pester through the launcher only. |

### JSON (`config/test-execution-policy.json`)

| Item | Status | Evidence |
|---|---|---|
| Formatting tool | N/A | The tool's governed file set does not include this file. Its exit code 1 comes from files that this feature did not change. |
| Schema validation and `$schema` | N/A | Same file set. The policy helper validates the keys, and the CFG cases test that. |
| Strict JSON | PASS | Parsed with a strict parser. |
| Deterministic key order | N/A | Not governed; the existing order of the file is kept. |

### Other sections

| Item | Status | Evidence |
|---|---|---|
| Python, TypeScript, C#, and Bash sections | N/A | No such file changed. |
| Test execution metrics | PASS | PESTER, PYTEST, JEST. |
| CI cross-check | N/A | No pull request exists yet. |
| Removed or skipped tests | PASS | No test was removed or skipped. Cases that asserted the single-suite lock were renamed and now assert the specified behavior. 18 skipped tests before and after. |

## Code review template

| Item | Status | Evidence |
|---|---|---|
| Findings with severity Blocker, Major, or Minor | PASS | None open. The defect of the first Pester pass is fixed in `ff031bff1`. |
| PowerShell implementation audit | PASS | Reviewed: gate order, handle release on each path, ticket rules, and message text. |
| Test quality | PASS | DEC-EXHAUSTIVE compares the decision with an independent reference; the lock table models sharing modes that PROBE confirms on Linux. |
| No secrets in code | PASS | Leak scan: 0 failures. |
| No unsafe subprocess or command construction | PASS | The suite command is built as before. State-file operations go through a `[scriptblock]` parameter; the hook scan accepts them. |
| Input validation at boundaries | PASS | Out-of-range keys give exit 2; invalid records make a run wait; unreadable tickets are deleted. |
| Error handling explicit | PASS | See PowerShell. |
| Configuration and path handling | PASS | The state directory is a fixed per-user path; the output key is normalized. |

## Feature audit template: acceptance criteria

Every named case passed in the final Pester run.

| Criterion | Status | Evidence |
|---|---|---|
| AC-1 | PASS | LAUNCH-SELECTION-BESIDE-FULL-OTHER-WORKTREE, LAUNCH-SELECTION-BESIDE-FULL-OTHER-RUNNER, REPO-DECISION-MATCHES-SUM. |
| AC-2 | PASS | LAUNCH-OVER-BUDGET-WAITS-THEN-RUNS, DEC-ONE-ABOVE-BUDGET, DEC-EQUAL-BUDGET, DEC-EXHAUSTIVE, ADM-RACE-ONE-ADMITTED. |
| AC-3 | PASS | DEC-EMPTY-ADMITS-OVER-BUDGET, RSV-EMPTY-MACHINE-WAITS. |
| AC-4 | PASS | TIME-OVERDUE, TIME-RESERVED, RSV-DELAYS-WAITS, RSV-FITS-ADMITS, LAUNCH-RETRY-KEEPS-PLACE, LAUNCH-HARMLESS-RUN-PASSES. |
| AC-5 | PASS | DEC-SAME-KEY-WAITS, KEY-SAME-RUNNER-TWO-SUITES, LAUNCH-SAME-KEY-WAITS, LAUNCH-EVENT-ORDER. |
| AC-6 | PASS | FAIL-KILL-RUNNING, FAIL-KILL-IN-GATE-PARTIAL-RECORD, ADM-DEAD-RECORD-DELETED; PROBE checks 8a to 8c with a killed process. |
| AC-7 | PASS | 32 RSCOPE-LAUNCH-SCOPE rows, RSCOPE-LAUNCH-NONZERO-EXIT, LAUNCH-COST-FROM-CALLER-WORDS. The diff does not touch `Get-TestSuiteRunScope`, the suite commands, or the lane words. |
| AC-8 | PASS | COST compared with the configuration in `../other/task-check.P2-T4.2026-12-31T22-37.md`; REPO-COSTS, REPO-UNMEASURED-UNDECLARED, COST-UNDECLARED-100, COST-SELECTION-DEFAULTS-TO-FULL. |
| AC-9 | PASS | COST: mean non-suite load 22.27 percent gives 77.73, rounded to 80; REPO-BUDGET. |
| AC-10 | PASS | HOOK-MCP-NAMES-RUN-RECORD, COMPAT-HOOK-PROBE, HOLD-RUN-RECORD-FALLBACK. |
| AC-11 | PASS | COMPAT-OLD-THEN-NEW, COMPAT-NEW-THEN-OLD, COMPAT-XDG-VALUES-SHARE-STATE. `PoshQC.McpTemplateLock.Tests.ps1` has no diff and passed (24 cases). |
| AC-12 | PASS | LAUNCH-BUDGET-ZERO, DEC-BUDGET-ZERO-NEW-WAITS, DEC-BUDGET-ZERO-RUNNING-STAYS-ALONE. |
| AC-13 | PASS | CFG-BUDGET-INVALID, CFG-FULL-INVALID, CFG-SELECTION-INVALID, LAUNCH-INVALID-KEY. |
| AC-14 | PASS | PROBE: 13 observations, repeated after the fix with the same results. |
| AC-15 | PASS | TEXT-NO-SINGLE-SUITE-CLAIM (28 rows); a wider text search over the changed files found no other claim; STATIC: no drift and equal hashes. |
| AC-16 | PASS | PESTER: lowest changed file 91.67 percent, no line lost, all changed lines covered. Full toolchain passed. |

## Notes and open item

- Warning, non-blocking: `test-execution-admission.Tests.ps1` has 736 lines, above the 700-line advisory tier and below the 800-line limit.
- The phase 2 gate ran before the correction of the `pytest` cost from 55 to 75. The repeated P2-T4 check and phase 3 cover the corrected value.
- The one-file pester selection beside a full pester run costs 15 + 65 = 80, which equals the budget. It fits with no margin.
- The plan's selections did not contain the repository scan that failed in the first full run. Only the full run could show the defect.
- Open item: no `selection` cost is declared for `pytest` and `jest-extension`, because no run gave two samples. Such a selection costs 75 or 90 and waits while a full pester run is in progress.
