# Policy Compliance Audit: Preflight test inventory and plan gate G14 (Issue #1332)

---

**Audit Date:** 2026-12-31
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` of `main` and reviewed head `8a1e6fbf6de6b32d4faa187219cb5deb15351c9a`; the diff between them lists the changed files (106 files: 47 added, 59 modified)

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| Python | 6 files (2 modules, 4 test files) | 17290 tests | 17284 pass, 0 fail, 6 skipped | 98.00% lines, 95.50% branches | 98.00% lines, 95.51% branches | 100.00% lines, 100.00% branches |
| TypeScript | 5 files (2 modules, 2 test files, 1 configuration file) | 7511 tests | 7510 pass, 0 fail, 1 skipped | 97.74% lines, 95.26% branches | 97.74% lines, 95.26% branches | 100.00% lines, 97.50% branches |
| PowerShell | 1 file (test file) | 34681 tests | 34659 pass, 0 fail, 18 skipped, 4 not run | 97.07% lines | 97.07% lines | N/A (0 production lines changed) |
| JSON | 1 file | N/A | generation check reports no drift | N/A | N/A | N/A |

C# and Bash have no changed files. The remaining files are Markdown, TOML agent definitions, and one stored patch.

- Python baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pytest.2026-12-31T18-51.md`
- Python post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pytest.2026-12-31T20-57.md`
- TypeScript baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-jest.2026-12-31T18-51.md`
- TypeScript post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-jest.2026-12-31T20-57.md`
- PowerShell baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pester.2026-12-31T18-51.md`
- PowerShell post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pester.2026-12-31T20-57.md`
- Per-language comparison summary: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` and section 1.2.1

---

## Executive Summary

The branch adds plan rule G14, the requirement test inventory, and the preflight, execution, and review duties that use it. The audit covers the full branch diff against `main`. No blocking policy finding was identified. CI was still running on the reviewed head when this audit was written.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (`scripts/dev_tools` is T4 and `extensions/drm-harness` is T3)
- PASS `.claude/rules/plan-acceptance-gates.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/python.md` and `.claude/rules/python-suppressions.md`
- PASS `.claude/rules/typescript.md` and `.claude/rules/typescript-suppressions.md`
- PASS `.claude/rules/powershell.md`
- N/A C# and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller prompt requested the full workflow and did not narrow the scope.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations` with the worktree root exited 0. All evidence is under `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own text and report; the gates run in parallel workers. |
| **Isolation** | PASS | Each case asserts one condition of one function. |
| **Fast Execution** | PASS | 852 pytest cases of the Phase 2 selection took 4.29 s. |
| **Determinism** | PASS | No clock, random value, network, or process in the new cases. |
| **Readability & Maintainability** | PASS | Case names are descriptive and equal in both runtimes. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts, listed above. |
| **No Coverage Regression** | PASS | `plan_gate_discrimination.py` 99.26% to 99.28% lines, 98.08% branches in both runs; `plan-gate-discrimination.ts` 100% in both. The one uncovered Python line is not edited by the branch. |
| **Changed Files Meet Thresholds** | PASS | All four modules are above 85% lines and 75% branches. |
| **New Code Coverage** | PASS | `plan_gate_inventory.py` 85 of 85 lines and 34 of 34 branches; `plan-gate-inventory.ts` 219 of 219 lines and 39 of 40 branches. The reviewer read these from the raw reports. |
| **Comprehensive Coverage** | PASS | Requirements 5 to 17 each have a case in both runtimes. |
| **Positive Flows** | PASS | Ten valid row forms. |
| **Negative Flows** | PASS | Twenty-five malformed row forms and thirteen placeholder values. |
| **Edge Cases** | PASS | Three line endings, fences, repeated sections, bare hashes, and non-ASCII digits. |
| **Error Handling** | PASS | The command line exits 1 and writes the finding to standard error. |
| **Concurrency** | N/A | Pure functions over text. |
| **State Transitions** | PASS | Section open, close, and reopen cases. |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 98.00% lines -> Post-change: 98.00% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md`.
- TypeScript: Baseline: 97.74% lines -> Post-change: 97.74% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md`.
- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: +0.00% lines. New/changed-code coverage: 0 production lines changed, so none is uncovered. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Whole finding lists are compared; wording cases use `-Because`. |
| **Arrange-Act-Assert Pattern** | PASS | Longer cases separate the steps; short cases combine act and assert in one line. |
| **Document Intent** | PASS | Each Python case has a docstring; Jest and Pester names state the scenario. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network, or temporary file. |
| **Use Mocks/Stubs** | PASS | The command-line cases replace the file reader; the Jest context is a stub. |
| **Environment Stability** | PASS | Documentation and parity cases read only committed files. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md`, `## Context` and `## Root Cause`. |
| **Read existing change plans** | PASS | `research/2026-12-31-preflight-test-inventory-research.md` compares the prior plans. |
| **Document the plan** | PASS | `plan.2026-12-31T11-26.md`; the branch's own validator accepts it. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One pass over the unfenced lines. |
| **Reusability** | PASS | The line splitter, whitespace normalization, and task pattern are reused, not copied. |
| **Extensibility** | PASS | No existing signature changed. |
| **Separation of concerns** | PASS | The rule is pure; file reading stays in the entry point. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | One rule per new module. |
| **At or below the 800-line hard limit** | PASS | The largest covered files are `jest.config.cjs` 703, `test_plan_gate_inventory.py` 582, and `planning-contract-wording.Tests.ps1` 484 logical lines. The 703-line file is a Warning in the code review. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | Two public names per runtime. |
| **No circular dependencies** | PASS | The Python report type is imported for type checking only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Names state the rule and role. |
| **Docs/docstrings** | PASS | Every module and function is documented. One comment overstates a property; see the code review (Nit). |
| **Comment why, not what** | PASS | Comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Black, Prettier, and Invoke-Formatter exit 0 with no rewrite: `final-static-python`, `final-static-typescript`, and `final-static-powershell` (2026-12-31T20-57). |
| **2. Linting** | PASS | Ruff, ESLint, and PSScriptAnalyzer: 0 findings, same artifacts. |
| **3. Type checking** | PASS | Pyright 0 errors; `tsc` 0 errors. |
| **4. Testing** | PASS | pytest, Jest, and Pester exit 0 with 0 failures. |
| **Full toolchain loop** | PASS | One pass from 20:17 to 20:57 UTC on commit e103ad6b6. Later commits change only the feature folder and one line of ledger entry 0018. The reviewer re-ran the two ledger test files at the head; both exited 0. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commit messages and the pull request description. |
| **Design choices explained** | PASS | `spec.md`, `## Design`, and the research file. |
| **Update supporting documents** | PASS | Rule file, both contracts, and the executor and review agents. The planner summary and plan templates are not updated; see the code review (Minor). |
| **Provide next steps** | PASS | The extension release is named as a follow-up. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Harness generation** | PASS | The reviewer ran both generator checks at the head; both exited 0 with no drift. |
| **Mirror parity** | PASS | The reviewer compared 24 changed bundle copies with their sources; all are identical. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | Entry 0018, its patch, and its index row are in commit 5122cad36, whose subject contains `reduction: 0018`. The stored patch passes a reverse-apply check at the head. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | Both projects are classified. T3 and T4 require no property or mutation tests. |
| **Requirement test inventory** | PASS | The reviewer checked all 141 rows; see the feature audit. |
| **Suppressions** | PASS | No suppression comment was added in code. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Black, Ruff, Pyright** | PASS | 0 findings. |
| **Typing** | PASS | Full annotations; no `Any`. |
| **Error handling** | PASS | No exception is caught or hidden; each malformed row is reported. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 findings; only a test file changed. |

### Section 3D: JSON Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Valid JSON** | PASS | One `description` value changed; the generator reads the file and reports no drift. |

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Prettier, ESLint, tsc** | PASS | 0 findings. |
| **Typing** | PASS | No `any`; readonly types for inputs. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Python: pytest, mirrored layout** | PASS | Tests are in `tests/scripts/dev_tools/`. |
| **TypeScript: Jest, mirrored layout** | PASS | Tests are in `extensions/drm-harness/test/lib/validate/`. |
| **PowerShell: Pester, `.Tests.ps1`** | PASS | Existing file extended; run through the launcher. |

---

## 5. Test Coverage Detail

| Unit | Cases | Status |
|---|---|---|
| `evaluate_inventory_gates` and its TypeScript twin | Sections, bullets, rows, findings, order, and wiring, with equal case names | PASS |
| Cross-runtime parity | 8 rows, plus severity and rendering checks | PASS |
| Contract, executor, and review wording | 193 `PCW-INV-` results | PASS |
| Rule documentation | Table row, shipped set, section order, and limits | PASS |

**Not covered:** one branch of `plan-gate-inventory.ts`.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| pytest | 17284 passed, 6 skipped, 369 s | PASS |
| Jest (extension) | 7510 passed, 1 skipped, 71 s | PASS |
| Pester | 34659 passed, 18 skipped, 0 failed, 832 s | PASS |
| Review re-run of the ledger tests at the head | 2 files, both exit 0 | PASS |
| Review coverage run of the TypeScript selection at the head | 16 suites, 355 passed; `plan-gate-inventory.ts` 100% lines and 97.5% branches, `plan-gate-discrimination.ts` 100% lines and branches | PASS |

The executor ran the `jest-extension` suite, which does not write the root report `coverage/lcov.info`. The reviewer produced that report with a selection run of the `jest` suite. It supplies per-file figures only; the repository-wide TypeScript figures come from the final gate.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `prettier --check`, `npm run lint`, `npm run typecheck` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 findings, 0 failures | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Runtime comparison by the reviewer | both G14 functions on 20000 generated plans | 0 mismatches | PASS |

---

## CI Cross-check

Local claims for comparison with CI on the reviewed head. The language checks below were pending when this section was written, so no CI result is used as evidence for a PASS in this audit.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 8a1e6fbf6de6b32d4faa187219cb5deb15351c9a | final-static-python.2026-12-31T20-57.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.00% line, 95.51% branch (`Enforce Python coverage thresholds`) | 8a1e6fbf6de6b32d4faa187219cb5deb15351c9a | final-pytest.2026-12-31T20-57.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.74% line, 95.26% branch; format, lint, and types 0 findings | 8a1e6fbf6de6b32d4faa187219cb5deb15351c9a | final-jest.2026-12-31T20-57.md and final-static-typescript.2026-12-31T20-57.md |
| poshqc / PowerShell QC static | pass | 0 findings | 8a1e6fbf6de6b32d4faa187219cb5deb15351c9a | final-static-powershell.2026-12-31T20-57.md |
| poshqc / PowerShell QC | pass | 97.07% line, 0 failed | 8a1e6fbf6de6b32d4faa187219cb5deb15351c9a | final-pester.2026-12-31T20-57.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-15 depends on CI, which was running at the reviewed head. This is not a finding.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** One documentation test was renamed from the G13 form to the G14 form and extended.

---

## 9. Summary of Changes

Preflight must enumerate requirements, and it now fixes an ownable missing test in place. Rule G14 checks the inventory rows in both runtimes. Ledger entry 0018 records the reduction.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: Python PASS, TypeScript PASS, PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Python, TypeScript, and PowerShell policies

### Recommendation

**Ready for merge once the required CI checks pass at the pull request head.**

---

## Appendix A: Test Inventory

- `tests/scripts/dev_tools/test_plan_gate_inventory.py`
- `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_document_docs.py` and `test_plan_gate_scratch_docs.py` (updated)
- `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts` and `plan-gate-inventory-parity.test.ts`
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`, `PCW-INV-` cases

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer at the head
poetry run python -m scripts.dev_tools.validate_evidence_locations --root .
poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan path>
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
git apply -R --check .dev/engineering/process-reductions/patches/0018-preflight-test-inventory.patch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --runTestsByPath <the plan-gate-*.test.ts and orchestration-artifacts*.test.ts files under extensions/drm-harness/test/lib/validate>
# Read from executor evidence, not re-run: format, lint, type check, and the three full test gates
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2026-12-31
**Policy Version:** Current (as of audit date)
