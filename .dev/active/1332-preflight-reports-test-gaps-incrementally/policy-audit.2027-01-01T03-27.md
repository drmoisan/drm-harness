# Policy Compliance Audit: Preflight test inventory and plan gate G14 (Issue #1332)

---

**Audit Date:** 2027-01-01
**Audit Type:** Re-audit after remediation cycle 1 (merge of `main` and of the #1335 branch)
**Code Under Test:** merge base `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d` of `main` and reviewed head `0a6512cf7d954ff67aeba355a582ece10dd56d48`; 179 changed files (113 added, 66 modified). The own change of #1332 is the diff from `651674c511f9308c63a4aee7eec92b12c6ef9431`, the merged head of #1335: 121 files (62 added, 59 modified).

**Coverage Metrics by Language:**

The selection results are those of the remediation gate. The repository-wide percentages are from the last full local run, on commit e103ad6b6 before the merges; CI measures them for the reviewed head (see `## CI Cross-check`). The new-code figures were measured after the merges.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| Python | 8 files (2 modules, 6 test files) | 2811 tests (selection) | 2804 pass, 0 fail, 7 skipped | 98.00% lines, 95.50% branches | 98.00% lines, 95.51% branches | 100.00% lines, 100.00% branches |
| TypeScript | 5 files (2 modules, 2 test files, 1 configuration file) | 1055 tests (selection) | 1055 pass, 0 fail | 97.74% lines, 95.26% branches | 97.74% lines, 95.26% branches | 100.00% lines, 97.43% branches |
| PowerShell | 6 files (2 production files of #1335, 4 test files) | 12512 tests (selection) | 12508 pass, 0 fail, 4 skipped | 97.07% lines | 97.07% lines | 100.00% lines |
| JSON | 1 file | N/A | generation check reports no drift | N/A | N/A | N/A |

C# and Bash have no changed files against `main`. The remaining files are Markdown, TOML agent definitions, and one stored patch.

- Python baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pytest.2026-12-31T18-51.md`
- Python post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pytest.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`
- TypeScript baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-jest.2026-12-31T18-51.md`
- TypeScript post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-jest.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`
- PowerShell baseline coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pester.2026-12-31T18-51.md`
- PowerShell post-change coverage artifact: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/final-pester.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`
- Per-language comparison summary: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` and section 1.2.1

---

## Executive Summary

The branch adds plan rule G14, the requirement test inventory, and the preflight, execution, and review duties that use it. Remediation cycle 1 merged `main` and the branch of #1335, renumbered the ledger entry to 0019, corrected two comments, and added four shared edge-value rows. No blocking policy finding was identified. CI was still running on the reviewed head when this audit was written.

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

The caller prompt contains this sentence:

> #1345 has its own review and merges first, so the diff against main still shows its files; do not raise findings against its content.

Justification for not applying it as a scope limit: the audit scope is the full branch diff against `main`, and PowerShell coverage must have a verdict because PowerShell files changed. The reviewer read the two production files of #1335, checked their coverage and size, and confirmed the recorded PASS of their own review. This gave no blocking finding. The detailed review concentrates on the own change of #1332 and the merge resolution.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. The reviewer ran `validate_evidence_locations` with the worktree root at the reviewed head; it exited 0. All evidence is under `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each case builds its own text and report; the gates run in parallel workers. |
| **Isolation** | PASS | Each case asserts one condition of one function. |
| **Fast Execution** | PASS | 440 pytest cases of the review selection took 1.86 s. |
| **Determinism** | PASS | No clock, random value, network, or process in the new cases. |
| **Readability & Maintainability** | PASS | Case names are descriptive and equal in both runtimes. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three baseline artifacts, listed above. |
| **No Coverage Regression** | PASS | No covered line or branch became uncovered. `plan_gate_discrimination.py` 99.28% lines (137/138) and 98.08% branches (51/52), and `plan-gate-discrimination.ts` 100%, are unchanged. The branch percentage of the new file `plan-gate-inventory.ts` reads 97.43% (38/39) instead of 97.50% (39/40); see section 5. |
| **Changed Files Meet Thresholds** | PASS | All four Python and TypeScript modules are above 85% lines and 75% branches; both PowerShell files are above 85% lines. |
| **New Code Coverage** | PASS | `plan_gate_inventory.py` 85 of 85 lines and 34 of 34 branches; `plan-gate-inventory.ts` 221 of 221 lines and 38 of 39 branches; `ReviewFinding.psm1` 369 of 369 lines and `Get-ReviewFindingReport.ps1` 19 of 19 lines. The reviewer read these from the raw reports. |
| **Comprehensive Coverage** | PASS | Requirements 5 to 17 each have a case in both runtimes. |
| **Positive Flows** | PASS | Ten valid row forms. |
| **Negative Flows** | PASS | Twenty-five malformed row forms and thirteen placeholder values. |
| **Edge Cases** | PASS | Three line endings, fences, repeated sections, bare hashes, and non-ASCII digits. The shared corpus now has blank, whitespace-only, case-variant, and non-ASCII rows. |
| **Error Handling** | PASS | The command line exits 1 and writes the finding to standard error. |
| **Concurrency** | N/A | Pure functions over text. |
| **State Transitions** | PASS | Section open, close, and reopen cases. |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 98.00% lines -> Post-change: 98.00% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`.
- TypeScript: Baseline: 97.74% lines -> Post-change: 97.74% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`.
- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/coverage-comparison.2026-12-31T20-57.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/qa-gates/remediation-gate.2027-01-01T03-18.md`; per-file figures from `artifacts/pester/powershell-coverage.xml`.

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
| **Document the plan** | PASS | `plan.2026-12-31T11-26.md` and `remediation-plan.2027-01-01T02-26.md`. |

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
| **At or below the 800-line hard limit** | PASS | The largest covered files are `jest.config.cjs` 710, `ReviewFinding.psm1` 698, and `test_single_pass_preflight_contracts.py` 606 logical lines. The 710-line file is a Warning in the code review. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | Two public names per runtime. |
| **No circular dependencies** | PASS | The Python report type is imported for type checking only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Names state the rule and role. |
| **Docs/docstrings** | PASS | Every module and function is documented. The inaccurate parser comment of the earlier review is corrected in both runtimes. |
| **Comment why, not what** | PASS | Comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | Black, Prettier, and Invoke-Formatter exit 0 with no rewrite: `remediation-gate.2027-01-01T03-18.md`, stage 1. |
| **2. Linting** | PASS | Ruff, ESLint, and PSScriptAnalyzer: 0 findings, same artifact. |
| **3. Type checking** | PASS | Pyright 0 errors; `tsc` 0 errors. |
| **4. Testing** | PASS | pytest, Jest, and Pester exit 0 with 0 failures. |
| **Full toolchain loop** | PASS | One remediation gate on commit d30229452, in the form that the contract requires for a cycle. Later commits change only three files of the feature folder, so the result applies to the reviewed head. |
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
| **Mirror parity** | PASS | The reviewer compared the 24 bundle copies that the own change touches with their sources; all are identical. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | PASS | Entry 0019, its patch, and its index row exist. Commit d30229452 has `reduction: 0019` in its subject. Patch 0019 passes a reverse-apply check at the head, and its 64 paths equal the own changed paths outside the ledger, the feature folder, and the promotion record. Entry 0018 is byte-identical to the #1335 branch. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | Both projects are classified. T3 and T4 require no property or mutation tests. |
| **Requirement test inventory** | PASS | All 15 rows of the remediation plan were checked; the 141 rows of the first plan were checked by the earlier review. See the feature audit. |
| **Suppressions** | PASS | No suppression comment was added by the own change. `ReviewFinding.psm1` of #1335 has one justified analyzer suppression for a function that changes no state. |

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
| **Formatter and analyzer** | PASS | 0 findings. The own change touches one test file; #1335 adds two production files. |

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
| Cross-runtime parity | 12 rows, four of them new, plus severity and rendering checks | PASS |
| Contract, executor, and review wording | 193 `PCW-INV-` results | PASS |
| Rule documentation | Table row, shipped set, section order, and limits | PASS |

**Not covered:** one branch of `plan-gate-inventory.ts`, the alternative of the constant severity test at line 186.

**Branch figure of `plan-gate-inventory.ts`.** The reviewer repeated the measurement. The same two inventory suites were run with and without the four new rows:

| Run | Branch ranges at line 88 | Branches | Uncovered |
|---|---|---|---|
| Without the four rows, two runs | 2 (counts 143 and 103) | 38 of 39 | line 186 |
| With the four rows | 1 (count 107) | 37 of 38 | line 186 |
| All `plan-gate-*` suites, with the rows, two runs | 1 (count 107) | 38 of 39 | line 186 |

The totals of the first two rows are one lower than those of the larger selection. The rows alone remove one reported range at line 88, and the uncovered branch is the same in every run. The only change to the module in this cycle is a comment. The executor's explanation is therefore confirmed. This is not a finding: no covered code became uncovered, the file is new and is judged against the 75% threshold, and the changed total is a property of the V8 report.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| pytest, remediation gate | 2804 passed, 7 skipped, 42.26 s | PASS |
| Jest (extension), remediation gate | 1055 passed | PASS |
| Pester, remediation gate | 12508 passed, 4 skipped, 0 failed | PASS |
| Review run, pytest selection at the head | 440 passed; `plan_gate_inventory.py` 100%, `plan_gate_discrimination.py` 1 line missed | PASS |
| Review run, TypeScript selection at the head | 13 suites, 313 passed; `plan-gate-inventory.ts` 221/221 lines and 38/39 branches, `plan-gate-discrimination.ts` 305/305 and 56/56 | PASS |

The executor's `jest-extension` suite does not write the root report `coverage/lcov.info`, and the existing file predated this head. The reviewer produced it with a selection run of the `jest` suite. Selection files supply per-file figures only.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Python format, lint, types | `black --check .`, `ruff check`, `pyright` | 0 findings | PASS |
| TypeScript format, lint, types | `prettier --check`, `npm run lint`, `npm run typecheck` | 0 findings | PASS |
| PowerShell format, analyzer, leak scan | `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, `Invoke-PoshQCLeakScan` | 0 findings, 0 failures | PASS |
| Generation and variants | both generators in check mode | no drift | PASS |
| Ledger patch | `git apply -R --check` of patch 0019 | applies | PASS |

---

## CI Cross-check

Local claims for comparison with CI on the reviewed head. When this section was written, the Python static and extension checks had passed, and the Python coverage and PowerShell checks were pending. No CI result is used as evidence for a PASS in this audit. The repository-wide figures are those of the full local run before the merges.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| quality-checks7 / Python 3.13 static | pass | 0 findings | 0a6512cf7d954ff67aeba355a582ece10dd56d48 | remediation-gate.2027-01-01T03-18.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.00% line, 95.51% branch (`Enforce Python coverage thresholds`) | 0a6512cf7d954ff67aeba355a582ece10dd56d48 | final-pytest.2026-12-31T20-57.md and remediation-gate.2027-01-01T03-18.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 97.74% line, 95.26% branch; format, lint, and types 0 findings | 0a6512cf7d954ff67aeba355a582ece10dd56d48 | final-jest.2026-12-31T20-57.md and remediation-gate.2027-01-01T03-18.md |
| poshqc / PowerShell QC static | pass | 0 findings | 0a6512cf7d954ff67aeba355a582ece10dd56d48 | remediation-gate.2027-01-01T03-18.md |
| poshqc / PowerShell QC | pass | 97.07% line, 0 failed | 0a6512cf7d954ff67aeba355a582ece10dd56d48 | final-pester.2026-12-31T20-57.md and remediation-gate.2027-01-01T03-18.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-15 depends on CI, which was running at the reviewed head (class `awaiting_ci`). This is not a finding. The criterion is already checked from the earlier head; the S9 gate must confirm it for the final head.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** In this cycle, `PCW-INV-PHASE0-ONCE-*` was narrowed: it still requires both short-path paragraphs in `## Phase 0 Requirements` and a single `Output Summary:` paragraph, and no longer requires a single artifact list, because a test of #1335 requires the second copy.

---

## 9. Summary of Changes

Preflight must enumerate requirements, and it now fixes an ownable missing test in place. Rule G14 checks the inventory rows in both runtimes. Ledger entry 0019 records the reduction. The cycle combined these rules with those of #1334, #1335, and #1339.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No FAIL or PARTIAL result was recorded. Coverage verdicts: Python PASS, TypeScript PASS, PowerShell PASS.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Python, TypeScript, and PowerShell policies

### Recommendation

**Ready for merge after #1345 has merged and the required CI checks pass at the pull request head.**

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
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
git apply -R --check .dev/engineering/process-reductions/patches/0019-preflight-test-inventory.patch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --runTestsByPath <the plan-gate-*.test.ts files> --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --runTestsByPath <both inventory test files> "--testNamePattern=<all but the four new rows>" --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <the plan gate, plan validator, and single-pass preflight test files> --cov=scripts.dev_tools.plan_gate_inventory --cov=scripts.dev_tools.plan_gate_discrimination --cov-branch --cov-report=term-missing
# Read from the remediation gate, not re-run: format, lint, type check, and the Pester selection
```

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-01
**Policy Version:** Current (as of audit date)
