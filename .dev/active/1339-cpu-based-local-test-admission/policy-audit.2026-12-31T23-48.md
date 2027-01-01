# Policy Compliance Audit: CPU-based local test admission (#1339)

---

**Audit Date:** 2026-12-31
**Code Under Test:** merge base `3a23b49db470da73919106c246965920389eef66` of `main` and reviewed head `f31f36d193e07ce1ccaecd92cac3252a5cebb407` (branch `feature/cpu-based-local-test-admission-1339`). The audit covers the full branch diff: 80 files. A review of the earlier head `161b8d7ba` is stale because review records and a merge of `main` (#1348) followed it. The diff outside the feature folder is unchanged between the two heads (equal `git patch-id`), so earlier evidence is reused where stated.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 33 files | 35013 tests | ✅ 34995 pass, 0 fail, 18 skipped | 97.06% lines | 97.10% lines | 100% of measured changed lines |
| Python | 0 files | 17147 tests (contract consumers) | ✅ 17147 pass, 0 fail | 98.00% lines, 95.50% branches | 98.00% lines, 95.50% branches | N/A - no Python file in the branch diff |
| TypeScript | 0 files | 7375 tests (contract consumers) | ✅ 7375 pass, 0 fail | 97.73% lines, 95.26% branches | 97.73% lines, 95.26% branches | N/A - no TypeScript file in the branch diff |
| JSON | 1 file | configuration contract cases | ✅ validation by the policy helper | N/A (config file) | N/A (config file) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-extension.2026-12-31T19-30.md
- TypeScript post-change coverage artifact: evidence/qa-gates/jest-extension.2026-12-31T23-13.md
- PowerShell baseline coverage artifact: evidence/baseline/pester.2026-12-31T19-23.md
- PowerShell post-change coverage artifact: evidence/qa-gates/pester.2026-12-31T23-07.md
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. Repository-wide figures come from the final-QC artifacts. The coverage file now in `artifacts/pester/` comes from the reviewer's selection run (evidence/qa-gates/review-selection.2026-12-31T23-48.md) and was read for per-file figures only; every changed file is at or above 89 percent there.

---

## Executive Summary

The branch replaces the exclusive test-suite lock of the local launcher with admission by declared CPU cost. All policy requirements that apply are met. #1348 changes only documentation-finding files, which this branch does not touch. The final gates pass, line coverage of every changed file is above the threshold, all copies are identical, and no blocking finding was found. The reviewer read the concurrency code independently of the self-review and ran 1861 tests at the reviewed head without a failure (evidence/qa-gates/review-selection.2026-12-31T23-48.md). The run with concurrent and killed processes (evidence/other/review-concurrency-stress.2026-12-31T23-31.md) applies to this head, because the lock helpers are unchanged.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, powershell, quality-tiers, tonality, evidence location, file size, documentation surface, and process-reduction ledger.

**Temporary artifacts cleanup:** the helper scripts of the feature and of this review are in SCRATCH, outside the repository.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Each case builds its own table; four parallel shards pass (evidence/qa-gates/pester.2026-12-31T23-07.md) |
| Isolation | ✅ PASS | Cost, decision, attempt, launcher, and wording cases are in separate files |
| Fast execution | ✅ PASS | No case waits in real time; full run 692.5 s (evidence/qa-gates/pester.2026-12-31T23-07.md) |
| Determinism | ✅ PASS | Clock, sleep, processor count, and file operations are injected |
| Readability and maintainability | ✅ PASS | Case names start with a rule identifier |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline coverage documented | ✅ PASS | evidence/baseline/pester.2026-12-31T19-23.md, evidence/baseline/pytest.2026-12-31T19-27.md, evidence/baseline/jest-extension.2026-12-31T19-30.md |
| No coverage regression | ✅ PASS | No changed file lost coverage and no covered line was lost (evidence/qa-gates/pester.2026-12-31T23-07.md) |
| Changed files meet thresholds | ✅ PASS | Lowest changed file 91.67% lines against 85% (evidence/qa-gates/pester.2026-12-31T23-07.md) |
| New code coverage | ✅ PASS | All measured changed lines are covered (evidence/qa-gates/pester.2026-12-31T23-07.md, evidence/qa-gates/review-selection.2026-12-31T23-48.md) |
| Positive, negative, and edge cases | ✅ PASS | LAUNCH-*, CFG-*-INVALID, DEC-EQUAL-BUDGET, TIME-* cases |
| Error handling | ✅ PASS | FAIL-* and REL-* cases |
| Concurrency | ✅ PASS | ADM-RACE-ONE-ADMITTED; evidence/other/linux-lock-probe.2026-12-31T22-50.md; evidence/other/review-concurrency-stress.2026-12-31T23-31.md |
| State transitions | ✅ PASS | LAUNCH-OVER-BUDGET-WAITS-THEN-RUNS, LAUNCH-RETRY-KEEPS-PLACE |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.06% lines -> Post-change: 97.10% lines. Change: +0.04%. New/changed-code coverage: 100%. Disposition: PASS. Evidence: evidence/baseline/pester.2026-12-31T19-23.md and evidence/qa-gates/pester.2026-12-31T23-07.md. Pester measures no branch coverage, so no branch threshold applies.
- Python: Baseline: 98.00% lines, 95.50% branches -> Post-change: 98.00% lines, 95.50% branches. Change: +0.00%. New/changed-code coverage: N/A, no Python file changed. Disposition: PASS. Evidence: evidence/baseline/pytest.2026-12-31T19-27.md and evidence/qa-gates/pytest.2026-12-31T23-12.md.
- TypeScript: Baseline: 97.73% lines, 95.26% branches -> Post-change: 97.73% lines, 95.26% branches. Change: +0.00%. New/changed-code coverage: N/A, no TypeScript file changed. Disposition: PASS. Evidence: evidence/baseline/jest-extension.2026-12-31T19-30.md and evidence/qa-gates/jest-extension.2026-12-31T23-13.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | Inspection of the added test files |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | In-memory lock table; default operations read committed files only |
| Environment stability | ✅ PASS | Cases that set `XDG_STATE_HOME` restore it in `finally` |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pre-submission review | ✅ PASS | evidence/qa-gates/self-review.2026-12-31T23-16.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md, user-story.md, plan.2026-12-31T13-08.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One shared lock, one gate, and one file per run or waiter; no service process |
| Reusability and extensibility | ✅ PASS | One table of file operations; costs are configuration keys with defaults |
| Separation of concerns | ✅ PASS | Rules are pure functions in the decision helper; file access is in the lock helper |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| At or below 800 lines | ✅ PASS | Largest production file 464 lines; largest test file 736 lines, a non-blocking Warning (CR-5). `config/file-size-baseline.json` is not in the diff |
| Cohesion and dependencies | ✅ PASS | No production file added; the launcher loads the helpers and not the reverse |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, and comments | ✅ PASS | Approved verbs and comment help on each new function |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | 0 of 2036 files rewritten (evidence/qa-gates/static-powershell.2026-12-31T22-55.md, repeated in evidence/other/sync-check.2026-12-31T23-40.md) |
| Linting | ✅ PASS | 0 findings (evidence/qa-gates/static-powershell.2026-12-31T22-55.md, evidence/other/sync-check.2026-12-31T23-40.md) |
| Type checking | N/A | PowerShell has no type checker; no Python or TypeScript file changed |
| Testing | ✅ PASS | evidence/qa-gates/pester.2026-12-31T23-07.md, evidence/qa-gates/pytest.2026-12-31T23-12.md, evidence/qa-gates/jest-extension.2026-12-31T23-13.md; selections after the merge of `main` in evidence/other/sync-check.2026-12-31T23-40.md and evidence/qa-gates/review-selection.2026-12-31T23-48.md |
| Contract checks | ✅ PASS | Harness generation reports no drift (evidence/other/sync-check.2026-12-31T23-40.md); reviewer hash comparison of all copies |
| Full loop in one pass | ✅ PASS | The first final pass failed on a repository scan; the fix restarted the loop, and the second pass is clean |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and supporting documents | ✅ PASS | spec.md; both skills updated in four copies |

---

## 3. Language-Specific Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| PowerShell format and analysis | ✅ PASS | evidence/qa-gates/static-powershell.2026-12-31T22-55.md |
| PowerShell advanced functions and validation | ✅ PASS | `CmdletBinding` and typed, mandatory parameters on each new function |
| PowerShell error handling | ✅ PASS | Narrow error classification; other errors are rethrown |
| JSON configuration | ✅ PASS | Strict JSON; validated by the policy helper. The repository JSON tool exits 1 because of files outside the branch diff and does not list this file (reviewer run at 161b8d7ba; the file is unchanged) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester framework, location, and naming | ✅ PASS | `*.Tests.ps1` files under the `tests/` tree; shared helper named `*.Helpers.ps1` |
| PowerShell line threshold | ✅ PASS | Section 5 |

---

## 5. Test Coverage Detail

| File | Baseline % | Final % | Changed lines % | Verdict |
|---|---|---|---|---|
| `.claude/hooks/enforce-test-execution-policy.ps1` | 91.67 | 91.67 | 100.0 | PASS |
| `.claude/hooks/test-execution-lock-decision.ps1` | 100.0 | 100.0 | 100.0 | PASS |
| `.claude/hooks/test-execution-lock.ps1` | 91.3 | 99.21 | 100.0 | PASS |
| `.claude/hooks/test-execution-policy.ps1` | 100.0 | 100.0 | 100.0 | PASS |
| `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` | 93.89 | 94.2 | 100.0 | PASS |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 98.54 | 98.54 | 100.0 | PASS |
| `.codex/hooks/test-execution-lock-decision.ps1` | 100.0 | 100.0 | 100.0 | PASS |
| `.codex/hooks/test-execution-lock.ps1` | 95.65 | 100.0 | 100.0 | PASS |
| `.codex/hooks/test-execution-policy.ps1` | 100.0 | 100.0 | 100.0 | PASS |

Source: evidence/qa-gates/pester.2026-12-31T23-07.md. The changed-line figures were confirmed at the reviewed head (evidence/qa-gates/review-selection.2026-12-31T23-48.md). The `.agents` launcher and the bundle copies were outside the coverage set before this change and are byte-identical to measured files. No coverage exclusion was added.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, full | 34995 passed, 0 failed, 18 skipped | evidence/qa-gates/pester.2026-12-31T23-07.md |
| Pytest, full | 17147 passed, 0 failed, 6 skipped | evidence/qa-gates/pytest.2026-12-31T23-12.md |
| Jest extension, full | 7375 passed, 0 failed, 1 skipped | evidence/qa-gates/jest-extension.2026-12-31T23-13.md |
| Pester selection after the first merge of `main` | 2065 tests, 0 failed | evidence/other/sync-check.2026-12-31T23-22.md |
| Pester selection after the second merge of `main` | 296 tests, 0 failed | evidence/other/sync-check.2026-12-31T23-40.md |
| Pester selection of the reviewer at the reviewed head | 1861 tests, 0 failed | evidence/qa-gates/review-selection.2026-12-31T23-48.md |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Copies of helpers, hooks, launcher, and skills | One hash per group; the two hook texts differ from each other as specified | ✅ |
| Tier classification | `check_quality_tiers.py` reports OK with 41 entries (reviewer run) | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent; the check does not apply | ✅ |
| Process-reduction ledger | No new reduction. The patch of entry 0014 was refreshed in a commit with the token `reduction: 0014` | ✅ |
| modified-workflow-needs-green-run | No path under `.github/workflows/`, `scripts/benchmarks/`, or `.github/actions/` changed | ✅ |
| Absolute home paths in added lines | None found (reviewer search of the diff) | ✅ |

## CI Cross-check

Pull request #1351 is open and CI was in progress when this audit was written. The outcomes are claims from local evidence. The full-suite figures were measured before the two merges of `main`; the merged files are disjoint from the files of this branch.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format differences, 0 findings | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 1 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 2 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 3 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 4 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 5 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC shard 6 | pass | 0 failures | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md`, `evidence/other/sync-check.2026-12-31T23-40.md` |
| poshqc / PowerShell QC | pass | 97.10% lines | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pester.2026-12-31T23-07.md` |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.00% lines, 95.50% branches | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/pytest.2026-12-31T23-12.md` |
| drm-harness-extension-tests (ubuntu-latest) | pass | 97.73% lines, 95.26% branches | f31f36d193e07ce1ccaecd92cac3252a5cebb407 | `evidence/qa-gates/jest-extension.2026-12-31T23-13.md` |

The full local suites ran before the merge commits a8f6739c0 and f31f36d19. After each merge, the static checks and a selection ran, and the reviewer ran a further selection at the reviewed head, so CI is the first full run on the merged tree.

---

## 8. Gaps and Exceptions

### Identified Gaps

No policy requirement is unmet. The non-blocking findings CR-1 to CR-5 are in `code-review.2026-12-31T23-48.md`. Windows file-sharing behavior is a recorded limitation of the specification.

### Approved Exceptions

None.

### Removed/Skipped Tests

None. Cases that asserted the single-suite lock were changed to assert the specified behavior.

---

## Evidence Location Compliance

No file in the branch diff is under `artifacts/`. `validate_evidence_locations.py --root` exited 0. PASS.

## Rejected Scope Narrowing

None detected.

## Owner Directive Decisions

OWNER-DIRECTIVE-DECISION: OD-1 | scheduling | honored | 2026-12-31T23:43:35Z | This review does not hold any test run because another test run is active; no hook, gate, permission or setting is changed.

The review started one launcher suite and did not wait for other test runs to end first.

---

## 9. Summary of Changes

The launcher admits a local test run when its declared CPU cost fits a machine-wide budget, keeps runs with shared output apart, and gives a long-waiting run a reservation.

---

## 10. Compliance Verdict

### Overall Status: ✅ FULLY COMPLIANT

All applicable policy requirements pass, with numeric baseline and post-change coverage for each language. There is no blocking finding.

### Recommendation

**Ready for merge** after CI passes on the pull request head.

---

## Appendix A: Test Inventory

Added: `test-execution-admission.Tests.ps1`, `test-execution-admission-cost.Tests.ps1`, `test-execution-admission-decision.Tests.ps1`, `test-execution-admission-wording.Tests.ps1`, `Invoke-TestSuite.Admission.Tests.ps1`, and the helper `TestExecutionLockTable.Helpers.ps1`. Changed: the hook suites, `test-execution-lock-decision.Tests.ps1`, `test-execution-policy.Tests.ps1`, `test-execution-policy.RepoConfig.Tests.ps1`, `Invoke-TestSuite.Tests.ps1`, and `Invoke-TestSuite.RunScope.Tests.ps1`.

---

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 3a23b49db4...HEAD
git -C <worktree> diff 161b8d7ba..HEAD
run-test-suite.sh pester -TestPath <24 test files>
poetry -C <worktree> run python <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
poetry -C <worktree> run python <worktree>/scripts/dev_tools/check_quality_tiers.py

# Read from evidence, not run again
Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan, Invoke-HarnessGeneration.ps1 -Check
run-test-suite.sh pester, run-test-suite.sh pytest --cov --cov-branch, run-test-suite.sh jest-extension --coverage
```
