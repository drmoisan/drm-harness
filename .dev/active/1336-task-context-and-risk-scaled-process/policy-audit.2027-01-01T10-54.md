# Policy Compliance Audit: Task context and risk-scaled process (Issue #1336)

---

**Audit Date:** 2027-01-01
**Audit Type:** Full re-audit after remediation cycle 2
**Code Under Test:** merge base `7f04459d66987d1e48fb9f80eb36f66c4259aced` of `origin/main` and reviewed head `1efa2fa8416de8153f1ea3337e7634fa2cb3a251`; 223 changed files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 9 production files with bundle copies, 8 test files | 36471 tests | 36452 pass, 0 fail, 19 skipped | 97.23% lines (CI) | 97.16% lines (local) | 100% lines |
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

The code is correct for every case reviewed, and the full branch diff has no blocking policy finding. Finding CI1 is resolved: the three constructions that the analyzer reported are replaced in all four copies of `enforce-batch-budget-route.ps1`, no suppression was added, and the route decisions did not change.

One correction applies to earlier evidence. On Linux, `Invoke-PoshQCFormat` and `Invoke-PoshQCAnalyze` skip files below folders whose names start with a dot. Every local "0 findings" figure for PowerShell recorded before cycle 2, and the two earlier reviews that relied on it, therefore did not cover 18 of the 26 changed PowerShell files. Section 2.5 states what covers them now. CI on the reviewed head had not finished when this audit was written.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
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

None. The caller asked for the whole branch diff. The request not to rerun recorded static checks and suites matches the evidence model of the `feature-review-workflow` skill and does not narrow the scope.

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
| **No Coverage Regression** | PASS | No changed file is below its baseline. The PowerShell total differs by 0.07 points between CI and local measurement; `coverage-comparison.2027-01-01T07-46.md` traces this mainly to integration tests that only CI runs. S9 compares CI with CI. |
| **Changed Files Meet Thresholds** | PASS | Lowest changed file: the Claude batch-budget hooks at 94.08% lines. Lowest branch figure of the full run: `plan-gate-context.ts` at 95.77%. |
| **New Code Coverage** | PASS | Both new Python modules 100% lines and branches; both new TypeScript modules 100% lines, 95.77% and 100% branches; the new PowerShell module 100% lines. |
| **Comprehensive Coverage** | PASS | 57 context cases and 57 route cases, shared by the runtimes. |
| **Positive Flows** | PASS | `CTX[three-kinds]`, `ROUTE[all-false]`, `BUD-VALID-SMALL`, `ESC-VALID`. |
| **Negative Flows** | PASS | Each G15 finding, each completion check, the rows that keep the cap, 17 refused escalation rows. |
| **Edge Cases** | PASS | Null, missing-key, whitespace-only, case-variant (`BUD-NAME-CASE` record, route, and signals), non-ASCII, and zero-width values; stamps before, at, and after the cutoff in both zones. |
| **Error Handling** | PASS | `ESC-IMPORT-FAILURE` shows that a failed module load blocks. `BUD-READ-FAILURE` shows that a failed route read keeps the cap. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | PASS | Escalated records on `large` and `small`; `S2_research` inserted and appended. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.23% lines -> Post-change: 97.16% lines. Change: -0.07% lines (CI compared with local; no changed file is lower). New/changed-code coverage: 100% (`OrchestratorStateRouteDecision.psm1`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pester.2027-01-01T07-10.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pester.2027-01-01T07-46.md`.
- Python: Baseline: 98.01% lines -> Post-change: 98.02% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`plan_gate_context.py` and `_orchestrator_state_route_decision.py`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/ci-baseline.pytest.2027-01-01T07-10.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-pytest.2027-01-01T07-46.md`.
- TypeScript: Baseline: 97.76% lines -> Post-change: 97.77% lines. Change: +0.01% lines. New/changed-code coverage: 100% (`plan-gate-context.ts` and `orchestrator-state-route-decision.ts`). Disposition: PASS. Evidence: `.dev/active/1336-task-context-and-risk-scaled-process/evidence/baseline/jest-extension.2027-01-01T04-37.md` and `.dev/active/1336-task-context-and-risk-scaled-process/evidence/qa-gates/final-jest-extension.2027-01-01T07-46.md`.

The repository totals come from the final-QC artifacts. That full run predates the merges of #1356 and #1360 and both remediation cycles. The reports on disk come from the selection runs of `phase-gate.P1.2027-01-01T10-50.md` and supply per-file figures only. The reviewer read these figures from them:

| File | Lines | Branches |
|---|---|---|
| `plan_gate_context.py`, `_orchestrator_state_route_decision.py`, `plan_gate_inventory.py` | 100% | 100% |
| `plan_gate_discrimination.py` | 99.29% | 98.08% |
| `validate_orchestrator_state.py` | 99.53% | 99.00% |
| `plan-gate-context.ts` | 100% | 95.77% |
| `orchestrator-state-route-decision.ts`, `plan-gate-discrimination.ts` | 100% | 100% |
| `plan-gate-inventory.ts` | 100% | 97.44% |
| `orchestrator-state-core.ts` | 98.99% | 96.20% (full run: 96.34%) |
| `enforce-batch-budget-route.ps1`, Claude and Codex | 100% (49 of 49 lines; full run: 96.00%) | not measured |
| Batch-budget hooks, Claude; Codex | 94.08%; 95.80% | not measured |
| `validate-executor-output.ps1` | 100% in the full run; 99.44% in the sync check of #1360 | not measured |
| `OrchestratorStateCompletion.psm1`, `OrchestratorStateRouteDecision.psm1` | 100% in the full run and in the sync check of #1360 | not measured |

The Pester selection of cycle 2 does not run the suites of the last three files, so the report on disk shows no usable figure for them. Their content is unchanged since the sync check, whose figures the previous review read from the report. The one lower branch figure, `orchestrator-state-core.ts`, comes from the test selection; the branch did not change that file after the full run. No changed file has a regression.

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
| **Document the plan** | PASS | `plan.2026-12-31T22-50.md` and the two remediation plans. The reviewer ran the plan validator of the branch on the main plan and the cycle 2 plan, exit 0. |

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
| **1. Formatting** | PASS | `phase-gate.P1.2027-01-01T10-50.md`: no rewritten file, and a direct formatter comparison of the 18 files below dot folders shows no difference. In CI run 53119834073 the step `Format PowerShell`, which reads dot folders, also passed. |
| **2. Linting** | PASS | `phase-gate.P1.2027-01-01T10-50.md`: 0 findings for each language, and 0 findings in a direct `Invoke-ScriptAnalyzer` run over the 18 files below dot folders. The other 8 changed PowerShell files lie outside dot folders and are covered by `Invoke-PoshQCAnalyze`. The CI analyzer run on head `ebff44390` covered the whole repository and reported only the 12 findings of CI1. |
| **3. Type checking** | PASS | `phase-gate.P1.2027-01-01T10-50.md`: 0 errors. |
| **4. Testing** | PASS | Final pytest, Pester, Jest, and extension Jest gates: 0 failures. |
| **Full toolchain loop** | PASS | One full pass on the tree that merged `49c91879d`, except that its PowerShell format and analyzer stages skipped dot folders. The direct checks of cycle 2 supply that part. The later merges of #1356 and #1360 each had a sync check, and each remediation cycle had its own gate. The cycle 2 gate was restarted after a coverage fix and then passed in full. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and ledger entry 0020. |
| **Design choices explained** | PASS | `spec.md`, sections 1 to 8. |
| **Update supporting documents** | PASS | `spec.md` section 5. The shipped note `feedback_small_bug_uses_minor_audit.md` and its index line name the risk rule and no file count. The reviewer searched the instruction files again for file-count and small-path route statements. The remaining Claude hits are direct-mode limits or unrelated text; the Codex and Copilot hits are the gaps of `spec.md` section 7. |
| **Provide next steps** | PASS | Known gaps and revert signals in the ledger entry. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | `phase-gate.P1.2027-01-01T10-50.md` records the generator check and the Codex variant check: no drift. |
| **Mirror parity** | PASS | The reviewer compared all 37 changed `.claude`, `.agents`, and `.codex` files with their bundle copies, and the three copies of `orchestration-routing.json`: identical. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Process-reduction ledger** | PASS | Entry 0020, its index row, and its patch exist, and the merge line names pull request #1361. The 128 listed paths equal the changed paths outside `.dev/`, and `git apply -R --check` exits 0. Each later commit that changes a listed path holds the token. The original text commits carry no token (Minor row in the code review). |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. Two coverage thresholds were added to `jest.config.cjs`. |
| **Tier classification** | PASS | The tier check in the cycle 2 gate passes with 41 entries. The new files lie in classified projects of tiers T3 and T4; no property test is required. |
| **Requirement test inventory** | PASS | 115 rows of the plan and 5 rows of each remediation plan; see the feature audit. |
| **Suppressions** | PASS | One `SuppressMessageAttribute` in a test helper, with its justification. None in production code; CI1 was corrected without one. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings in `phase-gate.P1.2027-01-01T10-50.md`. |
| **Typing** | PASS | Parsed JSON enters as `object` and is narrowed with `isinstance`. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 differences and 0 findings, including the direct checks of the 18 files below dot folders. |
| **Ordinal comparison** | PASS | Values are compared with `[string]::Equals` and `Ordinal`. Names are read from `Dictionary[string, object]` built with `StringComparer.Ordinal`; a missing key reads as null under strict mode (checked by the reviewer on PowerShell 7.7.1). |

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
| Batch-budget exemption, Claude and Codex | 31 cases for each of two file kinds | PASS |
| Escalation stop | 3 allowed forms, 7 signals, 17 refusals, 3 boundary checks | PASS |
| Instruction text | 151 `RSR-*` and 31 `TCC-*` cases over sources, outputs, and bundles | PASS |

**Not covered:** whether an orchestrator records true signals. `spec.md` and the ledger entry state this limit.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 36452 passed, 0 failed, 19 skipped, 580 s | PASS |
| pytest, full | 17674 passed, 0 failed, 7 skipped, 139 s | PASS |
| Jest (root), full | 7761 passed, 0 failed, 1 skipped, 32 s | PASS |
| Jest (extension), full | 7744 passed, 0 failed, 1 skipped, 32 s | PASS |
| Remediation gate of cycle 1 | Pester 452, pytest 162, Jest 394; 0 failures | PASS |
| Remediation gate of cycle 2, Pester | 1612 cases, 0 failures, 6 skipped; the reviewer confirmed the totals in the JUnit report | PASS |
| Remediation gate of cycle 2, pytest and Jest | pytest 1536, Jest (root and extension) 1701 each; 0 failures | PASS |
| Sync check after #1360, Pester | 8232 cases, 0 failures | PASS |
| Sync check after #1360, pytest | 2443 passed, 0 failed | PASS |
| Sync check after #1360, Jest (root and extension) | 1437 passed each, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check .`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `prettier --check`, `npm run lint`, `npm run typecheck` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 findings, 0 failures | PASS |
| PowerShell files below dot folders | direct `Invoke-Formatter` comparison and `Invoke-ScriptAnalyzer` | 18 files, 0 differences, 0 findings | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Merge with `origin/main` | merge base equals `origin/main` (`7f04459d6`) | no divergence | PASS |

---

## CI Cross-check

Local claims for comparison with CI. CI run 53128185217 on the reviewed head was in progress. On the previous head `ebff44390`, run 53119834073 had three failed jobs: `PowerShell QC static` (finding CI1), `PowerShell QC`, which stops when the static job fails, and `CI Required Gate`. All six Pester shards, the Linux hook suites, and all Python and TypeScript jobs passed there. The merged PowerShell coverage step was skipped, so CI has not yet reported a PowerShell total for this branch.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 1efa2fa8416de8153f1ea3337e7634fa2cb3a251 | phase-gate.P1.2027-01-01T10-50.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.02% line, 95.56% branch (`Enforce Python coverage thresholds`) | 1efa2fa8416de8153f1ea3337e7634fa2cb3a251 | final-pytest.2027-01-01T07-46.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.77% line, 95.34% branch; format, lint, and types 0 findings | 1efa2fa8416de8153f1ea3337e7634fa2cb3a251 | final-jest-extension.2027-01-01T07-46.md and phase-gate.P1.2027-01-01T10-50.md |
| poshqc / PowerShell QC static | pass | 0 findings | 1efa2fa8416de8153f1ea3337e7634fa2cb3a251 | phase-gate.P1.2027-01-01T10-50.md |
| poshqc / PowerShell QC | pass | 97.16% line, 0 failed | 1efa2fa8416de8153f1ea3337e7634fa2cb3a251 | final-pester.2027-01-01T07-46.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- CI on the reviewed head had not finished. The S9 gate covers this.
- On Linux, `Get-PoshQCFile` skips files below dot folders, so local PoshQC format and analyzer results exclude most hook files. The defect exists on `main` in a file that this branch does not change. It is a follow-up item, listed as an Info row in the code review.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

The instruction source text grows by 58 lines and 10535 bytes. The previous review recomputed all 32 rows of the size report and they matched; the merge base and the instruction text have not changed since. The change adds five production modules and changes two validators, one completion gate, and seven hook files. Cycle 2 changed the collection type in four copies of one helper, added four cases for each file kind to two suites, and wrote the patch again. Cycle 1 changed a bundle-only memory note, its index, the route descriptions, one test file, and the ledger; these are outside the size report by its definition.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result. Coverage verdicts: PowerShell coverage PASS, Python coverage PASS, TypeScript coverage PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell, Python, and TypeScript policies

### Recommendation

**No remediation is required. Merge requires the required CI checks to pass at the pull request head.**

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
git apply -R --check .dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch
git diff origin/main...HEAD
gh run view 53119834073
# Read from the gate and sync-check artifacts, not re-run: format, lint, type check, generation checks, and all Pester, pytest, and Jest runs
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
