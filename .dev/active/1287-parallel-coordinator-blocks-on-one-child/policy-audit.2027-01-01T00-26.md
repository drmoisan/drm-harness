# Policy Compliance Audit: parallel coordinator blocks on one child (#1287)

---

**Audit Date:** 2027-01-01 (UTC)
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` with `main` to head `f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6` (branch `bug/parallel-coordinator-blocks-on-one-child-1287`, pull request #1352). The PR context artifacts carry the same head (generated 2027-01-01 00:21:12 UTC). The audit covers the full branch diff: two skill copies, two agent copies, one new Pester suite, and the feature folder. Review mode is concurrent, so CI runs on the head at review time.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 1 file (new test suite; 0 production files) | Pester 34480 passed, 18 skipped | ✅ 0 failures | 97.07% lines | 97.07% lines | N/A - no production PowerShell file in the branch diff |
| Python | 0 files | pytest 17147 passed, 6 skipped (contract suites read the changed Markdown) | ✅ 0 failures | 98.00% lines, 95.50% branches | 98.00% lines, 95.50% branches | N/A - no Python file in the branch diff |
| TypeScript | 0 files | 2 Jest contract suites, 36 passed | ✅ 0 failures | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-31T23-18.md
- PowerShell post-change coverage artifact: evidence/qa-gates/pester-final.2027-01-01T00-18.md (full run; the raw report `artifacts/pester/powershell-coverage.xml` carries the same LINE counter, 52059 covered and 1570 missed)
- Python baseline coverage artifact: evidence/baseline/pytest-baseline.2026-12-31T23-23.md
- Python post-change coverage artifact: evidence/qa-gates/pytest-final.2027-01-01T00-18.md (full run)
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder.

---

## Executive Summary

The branch specifies a coordinator event loop for `/parallel-run`. It adds `### Coordinator Event Loop (issue #1287)` (rules R1 to R10) to the `parallel-orchestrate` skill and a summary `### Event Loop` to the `parallel-orchestrator` agent, and it rewords the turn-gap, merge-confirmation, merge-conflict, slot-refill, and resume text to run inside that loop. The bundle copies are byte-identical to their sources. A new 258-line Pester suite of 14 tests pins the wording.

All local gates pass with no regression, all 16 acceptance criteria are met, and no blocking finding was identified. Three non-blocking observations are in the code review; CR-1 (no defined exit when an item can never become terminal) merits a follow-up issue.

Verdict: PASS. The merge remains subject to the orchestrator's join of this review with the CI green gate.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer created no file other than the three review artifacts.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, isolation | ✅ PASS | Shared data is set once in `BeforeAll` and not mutated by the 14 `It` blocks; one rule or parity check per block (reviewer read of the suite) |
| Fast execution | ✅ PASS | The suite reads four committed files and starts no process |
| Determinism | ✅ PASS | No clock, network, or randomness; ordinal comparison after whitespace collapse |
| Readability | ✅ PASS | Names are the binding names of `spec.md`; each missing token is reported with its copy name |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/pester-baseline.2026-12-31T23-18.md, evidence/baseline/pytest-baseline.2026-12-31T23-23.md |
| No regression | ✅ PASS | Equal line and branch counts before and after (evidence/qa-gates/coverage-delta.2027-01-01T00-18.md) |
| New and modified production files at threshold | N/A | No production code file in the diff |
| Negative and edge cases | ✅ PASS | T9 asserts absence of three removed inline-wait phrases, T11 asserts absence of `await_item_`, and an absent section yields an empty text that reports every token missing |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: +0.00%. New/changed-code coverage: N/A, the one changed file is a test file. Branch coverage is not measured by Pester. Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-31T23-18.md and evidence/qa-gates/pester-final.2027-01-01T00-18.md.
- Python: Baseline: 98.00% lines, 95.50% branches -> Post-change: 98.00% lines, 95.50% branches. Change: +0.00%. New/changed-code coverage: N/A, no Python file changed. Disposition: PASS. Evidence: evidence/baseline/pytest-baseline.2026-12-31T23-23.md and evidence/qa-gates/pytest-final.2027-01-01T00-18.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/scope-and-mirror.2027-01-01T00-19.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | Sections are marked in multi-step tests; comment-based help states the contract; the fail-before run names 13 failing tests (evidence/regression-testing/fail-before.2026-12-31T23-26.md) |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file in tests | ✅ PASS | Only `Get-Content` and `Get-FileHash` on committed files; leak scan reported 0 failures (evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md) |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2027-01-01T00-19.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, spec.md, plan.2026-12-30T19-33.md, research/research.2026-12-31T00-34.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | The loop is stated once in the skill and cited by the other sections and the agent; no new tool grant, script, or hook |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | The one covered file, the new suite, has 258 lines; Markdown is exempt; `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | Approved-verb helper names, comment-based help, and comments on non-obvious behavior in the suite |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting | ✅ PASS | 58 files checked, 0 drift, 0 findings (evidence/qa-gates/final-qc-static-powershell.2027-01-01T00-06.md) |
| Type checking | N/A | Not applicable to PowerShell or Markdown |
| Architecture boundaries | ✅ PASS | Leak scan exit 0 (evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md) |
| Testing | ✅ PASS | Full Pester and pytest runs, 0 failures (evidence/qa-gates/pester-final.2027-01-01T00-18.md, evidence/qa-gates/pytest-final.2027-01-01T00-18.md) |
| Contract checks | ✅ PASS | Generator check reports no drift (evidence/qa-gates/scope-and-mirror.2027-01-01T00-19.md) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | The self-review records three observations, one of which this review carries forward as CR-1 |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | N/A | No production PowerShell file changed (evidence/qa-gates/scope-and-mirror.2027-01-01T00-19.md) |
| Markdown skill and agent | ✅ PASS | Source and bundle copies identical (reviewer `cmp`); only `###` headings added; agent frontmatter unchanged (reviewer diff read) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Pester 5+ syntax, `*.Tests.ps1`, located with the sibling contract suites under `tests/scripts/claude-runtime/`, run through the launcher (evidence/regression-testing/pass-after.2027-01-01T00-01.md) |
| Python, TypeScript | N/A | No test file changed |

---

## 5. Test Coverage Detail

No production source file changed, so there is no per-file coverage row. The repo-wide figures of the full runs are in section 1.2.1. Source: evidence/qa-gates/coverage-delta.2027-01-01T00-18.md.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| New suite before the change | 13 failed (T1 to T13), 1 passed (T14) | evidence/regression-testing/fail-before.2026-12-31T23-26.md |
| New suite after the change | 14 passed, 0 failed | evidence/regression-testing/pass-after.2027-01-01T00-01.md |
| Pester, full | 34480 passed, 18 skipped, 0 failed | evidence/qa-gates/pester-final.2027-01-01T00-18.md |
| pytest, full | 17147 passed, 6 skipped, 0 failed | evidence/qa-gates/pytest-final.2027-01-01T00-18.md |
| Jest contract selection | 2 suites, 36 passed, 0 failed | evidence/qa-gates/phase-gate.P3.2027-01-01T00-06.md |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff names against the merge base | Five scoped files and the feature folder (reviewer `git diff --stat`) | ✅ |
| Merge with the current `origin/main` tip | `git merge-tree` completes without conflict; main changed none of the five scoped files since the merge base | ✅ |
| `await_item_` in skills and agents | No match (reviewer `grep`) | ✅ |
| `git diff --check` | One trailing space in a generated evidence file (see CR-3) | ✅ |
| `validate_evidence_locations.py` (reviewer run) | Exit 0 | ✅ |
| Tier classification | `quality-tiers.yml` exists; the diff adds no project | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no evidence, plan task, gate, or review step; the merge gates are restated as unchanged | ✅ |
| modified-workflow-needs-green-run | No workflow, benchmark, or action path in the diff; the rule does not fire | ✅ |

## CI Cross-check

The outcomes are claims from local evidence, for comparison at the join. At review time these checks are pending on the head, and no CI result is relied on as proof here. No Python or TypeScript static check was run on this branch because no such file changed; a `pass` claim for the Python static row rests on the unchanged sources.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format drift, 0 analyzer findings | f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6 | evidence/qa-gates/final-qc-static-powershell.2027-01-01T00-06.md |
| poshqc / PowerShell QC | pass | 0 failed; 97.07% lines | f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6 | evidence/qa-gates/pester-final.2027-01-01T00-18.md |
| quality-checks7 / Python 3.13 static | pass | no Python file changed | f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6 | evidence/qa-gates/scope-and-mirror.2027-01-01T00-19.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.00% lines, 95.50% branches (`Enforce Python coverage thresholds`) | f139e7bb0471b45dbc7ca2b118d1aaf13c003eb6 | evidence/qa-gates/pytest-final.2027-01-01T00-18.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

No blocking gap. Non-blocking observations CR-1 to CR-3 are in the code review.

### Approved Exceptions

None.

### Removed/Skipped Tests

None removed or skipped by the branch.

### Additional Policy Checks

- Coverage exclusions: no coverage configuration is in the diff. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Absolute paths in the feature folder: none found by the reviewer's search of the feature documents and evidence. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/`. All evidence is under `evidence/<kind>/` of the feature folder, and `validate_evidence_locations.py` exited 0. PASS.

## Rejected Scope Narrowing

None detected. The caller asked for the full workflow on the full branch diff.

---

## 9. Summary of Changes

The skill and agent now define one event loop over all in-flight items: background launches only, a per-event CI sweep and merge of every open item, queued-message handling between events, a fixed `next_step: event_loop`, resume from durable state, and a 90-minute merge-confirmation bound measured from the recorded enqueue time.

## 10. Compliance Verdict

### Overall Status: ✅ PASS

No FAIL or PARTIAL row and no blocking finding. The CI result on the head is joined by the item's orchestrator run.

---

## Appendix A: Test Inventory

Added: `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` (14 tests, T1 to T14). No other test file changed.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git diff <merge-base>..HEAD
git diff --check <merge-base>..HEAD
git merge-tree --write-tree HEAD origin/main
cmp <source copy> <bundle copy>
python3 scripts/dev_tools/validate_evidence_locations.py --root .
gh pr checks 1352

# Read from evidence, not run again by the reviewer
Invoke-Formatter, Invoke-ScriptAnalyzer, Invoke-HarnessGeneration.ps1 -Check, run-test-suite.sh pester, run-test-suite.sh pytest --cov --cov-branch, run-test-suite.sh jest-extension
```
