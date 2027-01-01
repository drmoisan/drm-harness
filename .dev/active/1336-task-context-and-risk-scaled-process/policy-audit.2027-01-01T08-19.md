# Policy Compliance Audit: Task context and risk-scaled process (Issue #1336)

---

**Audit Date:** 2027-01-01
**Audit Type:** First full review
**Code Under Test:** merge base `b89bb1b70ded92855714c12bf324451fdfc6366d` of `origin/main` and reviewed head `327308fe926160c6afd0c4b66252636f0e4ddaf4`; 189 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 9 production files with 9 bundle copies, 8 test files | 36471 tests | 36452 pass, 0 fail, 19 skipped | 97.23% lines (CI) | 97.16% lines (local) | 100% lines |
| Python | 5 production files, 6 test files | 17681 tests | 17674 pass, 0 fail, 7 skipped | 98.01% lines, 95.54% branches (CI) | 98.02% lines, 95.56% branches | 100% lines, 100% branches |
| TypeScript | 5 production files, 1 config file, 2 test files | 7745 tests | 7744 pass, 0 fail, 1 skipped | 97.76% lines, 95.31% branches | 97.77% lines, 95.34% branches | 100% lines, 95.77% branches or more |

C# and Bash have no changed files. The remaining files are Markdown, JSON, and one stored patch.

- PowerShell baseline coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pester.2027-01-01T07-10.md`
- PowerShell post-change coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pester.2027-01-01T07-46.md`
- Python baseline coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pytest.2027-01-01T07-10.md`
- Python post-change coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pytest.2027-01-01T07-46.md`
- TypeScript baseline coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/jest-extension.2027-01-01T04-37.md`
- TypeScript post-change coverage artifact: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-jest-extension.2027-01-01T07-46.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch adds plan rule G15 (a `Context:` block on each code task of a new plan), a risk rule that selects the `small` or `large` route from seven recorded signals, completion checks for that record in three runtimes, a batch-budget exemption for a valid `small` decision, and a one-way escalation stop. It also rewrites the matching instruction text and adds ledger entry 0020.

The code is correct for every case reviewed, and all toolchain and coverage gates pass. One blocking policy finding exists: a memory note that the extension ships to the `orchestrator` agent still orders route selection by file count, which the specification requires to be corrected (section 2.6). No pull request and no CI run exist for the reviewed head.

**Policy documents evaluated:**
- PARTIAL `.claude/rules/general-code-change.md` (section 2.6)
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md`
- PASS `.claude/rules/typescript.md` and `.claude/rules/typescript-suppressions.md`
- N/A C# and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller left scope determination to the reviewer. The executor's evidence states that its own delegation excluded agent-memory paths ("The delegation excludes agent-memory paths from this change, so the note is reported and not edited."). That exclusion is in neither `spec.md` nor the plan, so this audit did not apply it.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. The reviewer ran `validate_evidence_locations.py --root .` at the reviewed head; it exited 0. All evidence is under `.dev/active/1336-task-context-and-risk-scaled-process/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each corpus row builds its own input; the hook suites use in-memory seams. |
| **Isolation** | PASS | Resolver, completion checks, hook exemption, and stop-hook decision have separate suites. |
| **Fast Execution** | PASS | pytest 139 s, Jest 32 s, and Pester 580 s for the full suites. |
| **Determinism** | PASS | No clock, random value, network, or process. G15 reads the stamp of the file name, and tests inject the cutoff. |
| **Readability & Maintainability** | PASS | Case IDs name the condition and match the requirement inventory. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts, listed above. |
| **No Coverage Regression** | PASS | No changed file is below its baseline. The PowerShell total differs by 0.07 points between CI and local measurement; `coverage-comparison.2027-01-01T07-46.md` traces this to integration tests that only CI runs. A local figure below a CI figure is not a finding, and S9 compares CI with CI. |
| **Changed Files Meet Thresholds** | PASS | Lowest changed file: `.claude/hooks/enforce-powershell-batch-budget.ps1` and its Python twin at 94.08% lines. Lowest branch figure: `plan-gate-context.ts` at 95.77%. |
| **New Code Coverage** | PASS | Both new Python modules 100% lines and branches; both new TypeScript modules 100% lines, 95.77% and 100% branches; the new PowerShell module 100% lines. |
| **Comprehensive Coverage** | PASS | 57 context cases and 57 route cases, shared by the runtimes. |
| **Positive Flows** | PASS | `CTX[three-kinds]`, `ROUTE[all-false]`, `BUD-VALID-SMALL`, `ESC-VALID`. |
| **Negative Flows** | PASS | Each G15 finding, each completion check, 22 `keeps the cap` rows, 17 refused escalation rows. |
| **Edge Cases** | PASS | Null, whitespace-only, case-variant, non-ASCII, and zero-width values; stamps before, at, and after the cutoff in both zones. |
| **Error Handling** | PASS | `ESC-IMPORT-FAILURE` shows that a failed module load blocks. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | PASS | Escalated records on `large` and `small`; `S2_research` inserted and appended. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.16% lines. Change: -0.07% lines (CI compared with local; no changed file is lower). New/changed-code coverage: 100% (`OrchestratorStateRouteDecision.psm1`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pester.2027-01-01T07-10.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pester.2027-01-01T07-46.md`.
- Python: Baseline: 98.01% lines -> Post-change: 98.02% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`plan_gate_context.py` and `_orchestrator_state_route_decision.py`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pytest.2027-01-01T07-10.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pytest.2027-01-01T07-46.md`.
- TypeScript: Baseline: 97.76% lines -> Post-change: 97.77% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`plan-gate-context.ts` and `orchestrator-state-route-decision.ts`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/jest-extension.2027-01-01T04-37.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-jest-extension.2027-01-01T07-46.md`.

The reviewer recomputed the Python total (35901 of 36625 lines, 13314 of 13932 branches) and the root Jest total (87952 of 89227 lines, 98.57%) from the raw reports; both match the evidence. The reports of those full runs predate the merge of #1356, so the reviewer then re-ran coverage over the branch test selection for Python and TypeScript at the head. Those newer reports supply per-file figures only; the totals above stay those of the final-QC artifacts. Every changed Python and TypeScript file has the recorded line coverage in them, and the lowest branch figure stays 95.77%. A later selection run had overwritten the raw PowerShell report, so its total is taken from the final-QC artifact. The reviewer ran the branch selection again: the changed PowerShell files have the recorded per-file figures, except `validate-executor-output.ps1` with 179 of 180 lines (99.44%) under that selection.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Corpus tests compare exact finding lists; text rows name the file and the missing sentence. |
| **Arrange-Act-Assert Pattern** | PASS | Longer cases separate the steps. |
| **Document Intent** | PASS | Each suite has a header, and each Python test has a docstring. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | File reads of the stop hook and checkpoint reads of the batch hooks are seams. |
| **Environment Stability** | PASS | Only committed repository files are read. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `user-story.md`. |
| **Read existing change plans** | PASS | `research/2026-12-31-task-context-and-risk-research.md`. |
| **Document the plan** | PASS | `plan.2026-12-31T22-50.md`; the branch's own validator accepts it with exit 0. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One pure function per rule; no new artifact type or flag. |
| **Reusability** | PASS | G15 reuses the task, stamp, and placeholder rules of G13 and G14. |
| **Extensibility** | PASS | Optional parameters with defaults; an absent checkpoint key stays valid. |
| **Separation of concerns** | PASS | The new modules read no file, clock, or environment value. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Two new Python modules, two TypeScript twins, one PowerShell twin. |
| **At or below the 800-line hard limit** | PASS | Largest covered file: `extensions/drm-harness/jest.config.cjs`, 719 lines (advisory row in the code review). `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | `PLACEHOLDER_RE` became public for its second consumer. |
| **No circular dependencies** | PASS | `PlanGateReport` is imported for type checking only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `resolve_route_decision`, `Test-ExecutorRouteEscalation`. |
| **Docs/docstrings** | PASS | Present on each new function. |
| **Comment why, not what** | PASS | The PowerShell module states why it avoids `-ceq`. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `final-static-*.2027-01-01T07-46.md` and `sync-check.2027-01-01T08-03.md`: no rewritten file. |
| **2. Linting** | PASS | Same artifacts: 0 findings. |
| **3. Type checking** | PASS | Same artifacts: 0 errors. |
| **4. Testing** | PASS | Final pytest, Pester, Jest, and extension Jest gates: 0 failures. |
| **Full toolchain loop** | PASS | One clean full pass on the tree that merged `49c91879d`. The later merge of #1356 had no conflict and was followed by a sync check with all static stages and a unit selection. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and ledger entry 0020. |
| **Design choices explained** | PASS | `spec.md`, sections 1 to 8. |
| **Update supporting documents** | FAIL | `spec.md` section 5 requires the change to update every statement that the search for `1-3` shows to be false. The shipped note `feedback_small_bug_uses_minor_audit.md` and its index line still state "At change-budget routing, if a bug impacts only 1-3 production files, select small path + minor-audit." `search-dispositions.2027-01-01T05-39.md` records the hit as false and not edited. See finding F1. |
| **Provide next steps** | PASS | Known gaps and revert signals in the ledger entry. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran `Invoke-HarnessGeneration.ps1 -Check` and the Codex variant check at the head: no drift. |
| **Mirror parity** | PASS | The reviewer compared every changed `.claude`, `.agents`, and `.codex` file with its bundle copy: identical. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | Entry 0020, its index row, and its patch exist; `git apply -R --check` exits 0. The ledger commits carry the token, and the commits that change the text do not (Minor row in the code review). |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. Two coverage thresholds were added to `jest.config.cjs`. |
| **Tier classification** | PASS | The new files lie in classified projects of tiers T3 and T4; no property test is required. |
| **Requirement test inventory** | PASS | All 115 rows were checked; see the feature audit. |
| **Suppressions** | PASS | One `SuppressMessageAttribute` in a test helper, with its justification. None in production code. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. The reviewer repeated Black and Ruff on the changed files. |
| **Typing** | PASS | Parsed JSON enters as `object` and is narrowed with `isinstance`. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings. |
| **Ordinal comparison** | PASS | Keys and values of the record are compared with `[string]::Equals` and `Ordinal`. |

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, tsc** | PASS | 0 findings; no `any`. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Python: pytest, mirrored layout** | PASS | `tests/scripts/dev_tools/`. |
| **TypeScript: Jest, mirrored layout** | PASS | `extensions/drm-harness/test/lib/validate/`. |
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/claude-hooks/`, `codex-hooks/`, `claude-lib/`, and `claude-runtime/`. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| G15, Python and TypeScript | 57 corpus cases each, plus route and cutoff tests | PASS |
| Risk rule and completion checks, three runtimes | 26 resolver and 31 completion cases each | PASS |
| Batch-budget exemption, Claude and Codex | 27 rows for each of two file kinds | PASS |
| Escalation stop | 3 allowed forms, 7 signals, 17 refusals, 3 boundary checks | PASS |
| Instruction text | `RSR-*` and `TCC-*` rows over sources, outputs, and bundles | PASS |

**Not covered:** whether an orchestrator records true signals. `spec.md` and the ledger entry state this limit.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 36452 passed, 0 failed, 19 skipped, 580 s | PASS |
| pytest, full | 17674 passed, 0 failed, 7 skipped, 139 s | PASS |
| Jest (root), full | 7761 passed, 0 failed, 1 skipped, 32 s | PASS |
| Jest (extension), full | 7744 passed, 0 failed, 1 skipped, 32 s | PASS |
| Sync check after the merge of #1356 | pytest 522, Pester 4991, Jest 202; 0 failures | PASS |
| Review run at the head, pytest selection with coverage | 2420 passed, 0 failed | PASS |
| Review run at the head, root Jest selection with coverage | 1633 passed, 0 failed, 59 files | PASS |
| Review run at the head, Pester selection | 2311 passed, 0 failed, 0 skipped, 65 files, 126 s (after four queue timeouts with exit 75) | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `prettier --check`, `npm run lint`, `npm run typecheck` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 findings, 0 failures | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Merge with `origin/main` | merge base equals `origin/main` (`b89bb1b70`) | no divergence | PASS |

---

## CI Cross-check

Local claims for comparison with CI. No CI run exists for the reviewed head. The full-suite figures were measured before the merge of #1356, as section 2.5 states.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 327308fe926160c6afd0c4b66252636f0e4ddaf4 | sync-check.2027-01-01T08-03.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | 327308fe926160c6afd0c4b66252636f0e4ddaf4 | final-pytest.2027-01-01T07-46.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.77% line, 95.34% branch; format, lint, and types 0 findings | 327308fe926160c6afd0c4b66252636f0e4ddaf4 | final-jest-extension.2027-01-01T07-46.md and sync-check.2027-01-01T08-03.md |
| poshqc / PowerShell QC static | pass | 0 findings | 327308fe926160c6afd0c4b66252636f0e4ddaf4 | sync-check.2027-01-01T08-03.md |
| poshqc / PowerShell QC | pass | 97.16% line, 0 failed | 327308fe926160c6afd0c4b66252636f0e4ddaf4 | final-pester.2027-01-01T07-46.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- Finding F1: the shipped orchestrator memory note contradicts the risk rule.
- CI has not run on the reviewed head. The S9 gate covers this.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

The instruction source text grows by 58 lines and 10535 bytes; the reviewer recomputed every row of the size report against the current merge base, and all match. The change adds five production modules and changes two validators, one completion gate, and seven hook files.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT UNTIL F1 IS CORRECTED

One FAIL result, in section 2.6. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, TypeScript coverage PASS.

### Policy-by-Policy Summary

- PARTIAL General code change policy
- PASS General unit test policy
- PASS PowerShell, Python, and TypeScript policies

### Recommendation

**Correct F1 before the pull request. Merge also requires the required CI checks to pass at the pull request head.**

---

## Appendix A: Test Inventory

- `tests/scripts/dev_tools/test_plan_gate_context.py`
- `tests/scripts/dev_tools/test_orchestrator_state_route_decision.py`
- `extensions/drm-harness/test/lib/validate/plan-gate-context.test.ts`
- `extensions/drm-harness/test/lib/validate/orchestrator-state-route-decision.test.ts`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRouteDecision.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1`
- `tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1`
- `tests/scripts/claude-hooks/validate-executor-output.RouteEscalation.Tests.ps1`
- `tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1`
- `tests/scripts/claude-runtime/task-context-contract.Tests.ps1`

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer at the head
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan path>
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
poetry run black --check <changed Python files> ; poetry run ruff check <changed Python files>
git apply -R --check .dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <batch-budget, executor stop hook, monotonic, orchestrator-state, route and context contract, helper identity, and ledger chain suites>
# Read from the final gate artifacts, not re-run: format, lint, type check, and the full Pester, pytest, and Jest suites
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
