# Policy Compliance Audit: UX run state and approval manifest (#1326)

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `c5d355656f32fceb72e2393beec6489a30059f7c` of `origin/epic/ux-gated-workflow-integration` and reviewed head `d39c5a51ececfca6322f5be20db20021a87a8803`; the diff between them lists the changed files (180 files, 16,238 insertions, 77 deletions).

Evidence file names below are relative to `.dev/active/1326-ux-run-state-and-approval-manifest/evidence/`, in `baseline/`, `qa-gates/`, `regression-testing/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| Python | 11 files | 17816 tests | ✅ 17809 pass, 0 fail, 7 skipped | 96.70% lines, 92.75% branches | 96.74% lines, 92.88% branches | 100.00% lines, 100.00% branches |
| PowerShell | 46 files (bundle copies included) | 36567 tests | ✅ 36548 pass, 0 fail, 19 skipped | 97.15% lines | 97.18% lines | 98.63% lines (lowest new file) |
| TypeScript | 17 files (one `.cjs`) | 7791 tests | ✅ 7790 pass, 0 fail, 1 skipped | 97.76% lines, 95.31% branches | 97.77% lines, 95.38% branches | 100% lines, 100% branches |
| JSON | 60 files | N/A | ✅ parsed by the contract and corpus tests | N/A (config and fixture files) | N/A (config and fixture files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T04-38.md`
- TypeScript post-change coverage artifact: `qa-gates/final-qc-jest-extension.2027-01-01T07-09.md`
- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T04-33.md`
- PowerShell post-change coverage artifact: `qa-gates/final-qc-pester.2027-01-01T07-00.md` and `artifacts/pester/powershell-coverage.xml`
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T04-35.md`
- Python post-change coverage artifact: `qa-gates/final-qc-pytest.2027-01-01T07-09.md` and `artifacts/python/lcov.info`
- Per-language comparison summary: section 1.2.1 of this audit

---

## Executive Summary

The branch meets the toolchain, coverage, file-size, suppression, evidence-location, mirror, and test policies. The fix of F1 is present and effective. One correctness gap remains in the same approval check: a `reuses[]` entry is accepted when the reused record was approved after its receipt expired, or when its gate differs from the gate in its file name (finding F9, `code-review.2027-01-01T08-08.md`). `Test-UxApprovalRecord` rejects the same record with `RECEIPT_EXPIRED` when it is checked directly. The gap affects acceptance scenario UX-15, so the overall status is partially compliant.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/architecture-boundaries.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`, `.claude/rules/self-explanatory-code-commenting.md`
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file

**Review method:** every new production file was read in full, independently of the earlier audit. The Pester, pytest, and Jest coverage files in the worktree were parsed directly. Format, lint, and type results were read from the static artifacts and not re-run. No test suite was run by this review, because current reports exist for each changed language. Behavior probes ran against in-memory inputs (Appendix B).

**Evidence for the head under review:** the full runs executed on the tree of `8d28ab1c5`. Outside the feature folder, the head differs from that tree in four files: `UxApprovalRecord.psm1`, its two byte copies, and `UxApprovalRecord.Binding.Tests.ps1`. The remediation evidence covers those files with a fail-before run (522 passed, 8 failed as expected), a pass-after run (530 passed, 0 failed), format and analyzer checks, and 26 contract tests. The `atomic-plan-contract` skill requires task checks only for a light cycle, so this evidence is adequate. No Python or TypeScript file changed after the full runs. Repository-wide Pester figures are those of `8d28ab1c5`; a full Pester run for the current head was in progress in this worktree and was not relied on.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the bundled asset directory `extensions/drm-harness/resources/templates/policy_audit/`.

## Rejected Scope Narrowing

None. The caller requested a full audit of the whole branch diff.

## Evidence Location Compliance

PASS. `validate_evidence_locations.py --root .` exited 0. The branch diff holds no file under `artifacts/`; all evidence is under the feature folder's `evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | Fixture factories return new objects; suites pass in parallel shards and workers |
| Isolation | ✅ PASS | Each table row exercises one rule or reason code |
| Fast execution | ✅ PASS | The 530-test Pester selection reports 12.2 s of test time |
| Determinism | ✅ PASS | Clocks, receipt lookups, and readers are injected; no random input |
| Readability | ✅ PASS | Row identifiers name the case and match the plan inventory |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/` |
| No regression on changed lines | ✅ PASS | No changed production file lost coverage against the Phase 0 baseline |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 95% (`mcp-tool-inputs.ts`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line and 75% branch | ✅ PASS | Lowest `UxCommon.psm1`, 98.63% line; PowerShell has no branch gate |
| Coverage exclusions | ✅ PASS | No production path is excluded; `jest.ux-workflow-coverage.json` adds thresholds only |
| Scenario completeness | ⚠️ PARTIAL | Every reason code has a row. The `reuse` rows have no case for a reused record approved after receipt expiry or with a gate that differs from its file name (F9) |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 96.70% lines, 92.75% branches -> Post-change: 96.74% lines, 92.88% branches. Change: +0.04 points line, +0.13 points branch. New/changed-code coverage: 100.00% lines and branches for both new files. Disposition: PASS. Evidence: `final-qc-pytest.2027-01-01T07-09.md`, confirmed from `artifacts/python/lcov.info` (18346 of 18964 lines, 6468 of 6964 branches).
- PowerShell: Baseline: 97.15% lines -> Post-change: 97.18% lines. Change: +0.03 points. New/changed-code coverage: 98.63% to 100.00% lines over nine modules; gate hooks 96.74% and 100.00%. Disposition: PASS. Evidence: `final-qc-pester.2027-01-01T07-00.md`. The per-file figures of the nine modules were confirmed from `artifacts/pester/powershell-coverage.xml`, which now holds the remediation selection run; `UxApprovalRecord.psm1` is 75 of 75 lines there.
- TypeScript: Baseline: 97.76% lines, 95.31% branches -> Post-change: 97.77% lines, 95.38% branches. Change: +0.01 points line, +0.07 points branch. New/changed-code coverage: 100% lines (579 of 579), 100% branches (190 of 190). Disposition: PASS. Evidence: `final-qc-jest-extension.2027-01-01T07-09.md`; the figures of the new file were confirmed from `extensions/drm-harness/coverage/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | Exact values and case identifiers are asserted |
| Arrange, Act, Assert | ✅ PASS | Marked in multi-step tests |
| Documented intent | ✅ PASS | Each test file has a header or docstring |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | In-memory readers, lookups, and the `_read_text` stub |
| No temporary file, no system clock | ✅ PASS | A search of the new tests found only the token lists of the static scan |
| Test location | ✅ PASS | Tests mirror the source tree under `tests/` and `extensions/drm-harness/test/` |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `self-review.2027-01-01T07-11.md` and the first audit set of 2027-01-01T07-29 |
| Requirement Test Inventory | ✅ PASS | 542 row names were searched for in the test sources, corpus, and JUnit report; each was found, apart from six templated names, such as `<file>` |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md`, `user-story.md`, `plan.2026-12-30T20-18.md` |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity and reuse | ✅ PASS | Plain functions; shared checks in `UxCommon.psm1`; vocabulary imported in Python and TypeScript |
| Extensibility | ✅ PASS | Profiles are data; optional parameters have defaults |
| Separation of concerns | ✅ PASS | All file, clock, and receipt access is injected; no function writes a file |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | No covered file exceeds it; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ⚠️ Warning (non-blocking) | `extensions/drm-harness/jest.config.cjs`, 711 lines (710 at the base) |
| Bundle mirrors | ✅ PASS | All 11 library files compared byte for byte with both stored copies; gate hook copies have equal hashes |
| Tier classification | ✅ PASS | `quality-tiers.yml` classifies `.claude/lib/ux-workflow` as T3; `check_quality_tiers` exit 0 |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Contract names match the spec; comment-based help and docstrings are present |
| D11 disclosure | ✅ PASS | Stated in `spec.md` and in the help of `UxWorkflow.psm1` |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `final-qc-static-*.2027-01-01T06-38.md`, 0 findings |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs, 0 failures |
| Contract checks | ✅ PASS | `generate_codex_agent_variants --check` and `check_quality_tiers` exit 0 |
| Integration stage | N/A locally | Runs in integration CI |
| Architecture boundaries | N/A | No dependency-cruiser configuration exists; the imports of the new files point one way |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | `local-final-qc.2027-01-01T07-09.md`, four deviations |
| Process-reduction ledger | ✅ PASS | The diff reduces no evidence, gate, or review process, so no entry is due |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Black, Ruff, Pyright | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | Full annotations; no `noqa` or `type: ignore`; no `Any` |
| Error handling | ⚠️ PARTIAL | Input nested beyond the interpreter limit raises `RecursionError` in place of the single root error (F5, Minor, non-blocking) |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1180 files, 0 findings |
| Suppressions | ✅ PASS | Four attributes, each with a specific justification |
| Design and safety | ⚠️ PARTIAL | Advanced functions and mandatory seams; the reuse check omits two S3 rules (F9) |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Prettier, ESLint, tsc | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | No `any`, no suppression |
| Dependencies | ✅ PASS | No `package.json` or lock file change |

### Section 3D: JSON Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Validity | ✅ PASS | Profiles, manifests, and the 51 corpus files parse and are exercised by tests |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Python: Pytest, parametrized, mirrored location | ✅ PASS | Five test files under `tests/scripts/dev_tools/` |
| PowerShell: Pester 5+ syntax, mirrored location | ✅ PASS | Ten suites under `tests/scripts/claude-lib/ux-workflow/` |
| TypeScript: Jest, mirrored location | ✅ PASS | Seven new suites under `extensions/drm-harness/test/` |
| Cross-runtime parity | ✅ PASS | 51 shared cases read by both runtimes, with a floor of 20 in each |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `UxApprovalRecord`, `UxApprovalRecordShape`, `UxBlockedReason`, `UxGateState`, `UxManifest`, `UxProfile`, `UxResumption`, `UxWorkflow` | 100.00% each | not measured by Pester |
| `UxCommon.psm1` | 98.63% (72 of 73) | not measured by Pester |
| `validate_ux_state.py`, `_ux_state_gates.py` | 100.00% each | 100.00% each |
| `validate_orchestration_artifacts.py` | 98.03% | 93.10% |
| `push_down_codex_and_agents_customizations.py` | 98.21% | 88.89% |
| `ux-state-core.ts` | 100% | 100% |
| `orchestration-artifacts.ts` | 100% | 97.64% |
| `codex-agents-customizations.ts` | 98.56% | 95.94% |
| `mcp-tool-inputs.ts` | 95% | 95% |
| Two MCP definition files | 100% | 100% (no branches) |

Verdicts: Python PASS, PowerShell PASS, TypeScript PASS. Full line coverage does not reveal F9, because the omitted checks are not code.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full | 36548 | 0 | 19 | 716 s |
| pytest, full | 17809 | 0 | 7 | 133 s |
| Jest extension, full | 7790 | 0 | 1 | 51 s |
| Pester, remediation selection (head) | 530 | 0 | 0 | 12.2 s test time |
| pytest, remediation contract selection (head) | 26 | 0 | 0 | not recorded |

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| Black, Ruff, Pyright | 0 findings | `final-qc-static-python.2027-01-01T06-38.md` |
| Prettier, ESLint, tsc | 0 findings | `final-qc-static-typescript.2027-01-01T06-38.md` |
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `final-qc-static-powershell.2027-01-01T06-38.md` |

The full gate runs used the tree of `8d28ab1c5`. The four later-changed files have format and analyzer results of 0 findings in `evidence/other/task-check.remediation-F1.P0-T1.2027-01-01T08-02.md`. The repository leak scan was not repeated for them; they contain synthetic fixture values only.

---

## CI Cross-check

This epic child opens no pull request, so no CI run exists for this head. The rows are claims from local evidence, for comparison with `local-final-qc.2027-01-01T07-09.md`; integration CI verifies them after the merge.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `d39c5a51ececfca6322f5be20db20021a87a8803` | `final-qc-static-python.2027-01-01T06-38.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.74% line, 92.88% branch | `d39c5a51ececfca6322f5be20db20021a87a8803` | `final-qc-pytest.2027-01-01T07-09.md` |
| `poshqc / PowerShell QC static` | pass | 0 findings | `d39c5a51ececfca6322f5be20db20021a87a8803` | `final-qc-static-powershell.2027-01-01T06-38.md` |
| `poshqc / PowerShell QC` | pass | 97.18% line | `d39c5a51ececfca6322f5be20db20021a87a8803` | `final-qc-pester.2027-01-01T07-00.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.77% line, 95.38% branch | `d39c5a51ececfca6322f5be20db20021a87a8803` | `final-qc-static-typescript.2027-01-01T06-38.md`, `final-qc-jest-extension.2027-01-01T07-09.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F9: reuse verification omits two S3 rules of the reused record (remediation required; `remediation-inputs.2027-01-01T08-08.md`).
- F2 to F8, F10, and F11: non-blocking observations in `code-review.2027-01-01T08-08.md`.
- F1 of the first review is closed: each of its cases now returns `REUSE_INVALID`.
- The Python Codex publisher with `--packs` publishes no virtual library directory. This predates the branch and is a documented exclusion of the spec.

### Approved Exceptions

None.

### Removed/Skipped Tests

No test file was removed. Skipped counts equal the Phase 0 baselines.

## 9. Summary of Changes

The branch adds the `ux-state` validator in Python and TypeScript with a shared corpus, nine PowerShell modules and two profiles with two stored copies, dispatch and MCP registration, one checkpoint path in four gate copies, pack-manifest and publisher entries, and tests.

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

| Area | Result |
|---|---|
| General code change policy | PASS, with one correctness gap (F9) |
| General unit test policy | PASS, with one scenario gap (F9) |
| Python, PowerShell, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, one Warning |

### Recommendation

Remediate F9 before the merge into the integration branch, then re-review. Verdict: REMEDIATION_REQUIRED, full path, because the prior cycle was light.

## Appendix A: Test Inventory

- Pester: `UxApprovalRecord`, `UxApprovalRecord.Binding`, `UxBlockedReason`, `UxGateState`, `UxGateState.Readiness`, `UxManifest`, `UxProfile`, `UxResumption`, `UxWorkflow`, `UxWorkflow.Manifest`, and the edited gate suites.
- Pytest: `test_validate_ux_state`, `test_validate_ux_state_types`, `test_ux_state_parity`, `test_validate_orchestration_artifacts_ux_dispatch`, `test_push_down_codex_ux_workflow_virtual_directory`.
- Jest: `ux-state-core`, `ux-state-core-types`, `ux-state-core-vocabulary`, `ux-state-parity`, `orchestration-artifacts-ux-dispatch`, `codex-agents-ux-workflow-directory`, `mcp-ux-state-validation-definitions`, and the edited `mcp-tool-inputs-parallel-validation`.

## Appendix B: Toolchain Commands Reference

```text
# Review commands
git diff c5d355656f32fceb72e2393beec6489a30059f7c..HEAD
git diff --name-only 8d28ab1c5..HEAD
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/check_quality_tiers.py
# Commands of the remediation evidence that this audit relies on
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ (plus three repository scan files)
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest (three push-down contract test files)
```

Final-QC commands are recorded in the files of section 7.

Behavior probes (PowerShell 7 with in-memory fixtures from `UxWorkflow.Fixtures.ps1`, and Python for the last row; no repository file written):

| Probe | Result |
|---|---|
| Reused record with `approved_at` equal to `receipt.expires_at` | `Valid` true (F9) |
| Reused record approved five months after `receipt.expires_at` | `Valid` true (F9) |
| The same foundation record checked directly | `RECEIPT_EXPIRED` |
| Reused G3 record in a file named `G1-1.json` | `Valid` true (F9) |
| Reused record with `source: recommendation` | `REUSE_INVALID` (F1 closed) |
| Reused record of another repository | `Valid` true (F10) |
| Reused record whose own `reuses[]` entry names an absent record | `Valid` true (F10) |
| Reused record whose receipt is unknown to the lookup | `Valid` true (F10) |
| Record bound to a manifest that declares another gate | `Valid` true (F2) |
| G1 `reopened`, G4 `approved` | `PermittedScope` `production` (F3) |
| G2 record omitted, input of G1 changed | `ReopenedGates` G1 only (F4) |
| Evidence changed on disk, path not in `-ChangedPaths` | `ReopenedGates` empty (F11) |
| 200,000 nested lists passed to the Python validator | `RecursionError` (F5) |
| Evidence path `../../outside.md` in `New-UxApprovalManifest` | accepted (F6) |
| Changed G2 evidence in the resumption report | `StaleGates` G2, `MANIFEST_STALE`; `NextAction` unchanged from the state (F7) |
