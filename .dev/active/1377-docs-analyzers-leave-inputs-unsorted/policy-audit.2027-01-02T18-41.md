# Policy Compliance Audit: Docs analyzers leave inputs unsorted (#1377)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `9d5094026173c950e95c466cda154b52f3f3aa17` to head `018dbcf1a0831eff95049b6e1a048acc3d629b1a` (branch `bug/docs-analyzers-leave-inputs-unsorted-1377`, pull request #1393). The PR context artifacts carry the same head (generated 2027-01-02 18:38:38 UTC). The audit covers the full branch diff of 55 files: 17 production modules and copies, 8 test files, 1 changelog, and 29 feature-folder files.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 25 (8 canonical modules, 9 copies, 8 test files) | 46440 total: 46427 passed, 13 skipped | ✅ 0 failures | 97.42% lines repo-wide (CI, merge base) | 97.35% lines repo-wide (local, without the integration lane) | 100% of changed executable lines (11 of 11) |
| Python | 0 files | none | N/A | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/ci-baseline.pester.2027-01-02T17-56.md
- PowerShell post-change coverage artifact: evidence/qa-gates/coverage-delta.2027-01-02T18-34.md, evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md, and `artifacts/pester/powershell-coverage.xml` (read by the reviewer)
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. PowerShell has no branch figure, because Pester does not measure branches.

---

## Executive Summary

The branch corrects seven sorts that ordered their keys but left the items unsorted. Six docs modules now call a new stable helper, `Get-DocsOrdinalSortedItem`. The UX handoff module uses a cast form of the same sort. Each site has a regression test that failed before the fix and passes after it.

The reviewer recomputed the coverage of the changed lines, compared the SHA-256 of all nine copies, read the JUnit file, searched for remaining uncast sorts, and compared the helper with an independent stable sort over 300 generated inputs. All results agree with the recorded evidence.

One Minor and three Info findings exist (see the code review). None stops the merge. AC8 and AC9 need the CI results of this head and stay open for S9.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the bundled asset directory `extensions/drm-harness/resources/templates/policy_audit/` and from a validated review of issue #1307.

**Temporary artifacts cleanup:** the reviewer wrote two scripts to the session scratch directory, outside the repository.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | The new cases share no state; they passed in the phase gate and in the full run |
| Isolation | ✅ PASS | Each new case calls one function |
| Fast execution | ✅ PASS | The slowest changed file took 4.56 s in the local full run |
| Determinism | ✅ PASS | Fixed in-memory inputs; no clock and no random value |
| Readability | ✅ PASS | Each name states the behavior and the input order |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ci-baseline.pester.2027-01-02T17-56.md |
| No regression on changed lines | ✅ PASS | 11 of 11 changed executable lines are covered; recomputed by the reviewer from the coverage XML |
| New files | N/A | The branch adds no production file |
| Modified production files | ✅ PASS | 99.25% to 100%; see section 5 |
| Requirement Test Inventory | ✅ PASS | R-001 to R-015: the reviewer found each named Pester case as passed in the JUnit file, and the named pytest case in the source. The `NO-TEST` reasons of R-016, R-017, and PF-002 hold. The PF-001 test exists; it is an integration-lane file, so only CI runs it |
| Positive, negative, and edge cases | ✅ PASS | Case order, equal keys, empty collection, one item, null item, empty key, unequal counts |
| Error handling | ✅ PASS | The count check is tested for its message |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.42% lines -> Post-change: 97.35% lines. Change: -0.07%. The baseline is a CI figure that includes the integration lane, and the local figure does not, so S9 judges the difference by comparing CI with CI. No changed module is below its baseline. New/changed-code coverage: 100% of executable lines. Disposition: PASS. Evidence: evidence/baseline/ci-baseline.pester.2027-01-02T17-56.md and evidence/qa-gates/coverage-delta.2027-01-02T18-34.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failure messages | ✅ PASS | The fail-before run shows the expected list, the actual list, and the differing index |
| Arrange-Act-Assert | ✅ PASS | Reviewer reading of the diff |
| Document intent | ✅ PASS | Comments state why the raw output is not sorted before the comparison |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external service or process | ✅ PASS | Reviewer diff inspection |
| No temporary file | ✅ PASS | Reviewer diff inspection |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before merge | ✅ PASS | evidence/qa-gates/self-review.2027-01-02T18-34.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, spec.md, and plan.2027-01-02T11-50.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One short helper, and one changed line at each site |
| Reusability | ✅ PASS | Six sites share the helper. The spec gives the reason for the local cast at the UX site |
| Extensibility | ✅ PASS | Named parameters; no existing signature changes |
| Separation of concerns | ✅ PASS | The helper is a pure function |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer. Largest production file 473, largest test file 496. `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help text, comments | ✅ PASS | The helper help text states the contract and its limits; the UX comment gives the reason for the casts |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md: 1351 files, 0 rewritten |
| Linting | ✅ PASS | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md: 1343 files, 0 findings |
| Type checking | N/A | PowerShell has no type checker |
| Architecture boundaries | ✅ PASS | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md: leak scan with 0 failures |
| Testing | ✅ PASS | evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md: 0 failures. The first full run had one failure, because the host has no `python` command; the loop then restarted from the static stage |
| Contract checks | ✅ PASS | Harness generation check without drift; mirror contract tests: 40 pytest and 12 Jest tests passed (evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md) |
| Integration tests | N/A | They run in CI; see the CI cross-check |

The final runs used commit `183f0226b`. The later commits change only the feature folder; the reviewer confirmed this with `git diff`.

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and behavior change recorded | ✅ PASS | The spec sections Decisions and Compatibility, and the changelog entry under `### Fixed` |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Analyzer and formatter clean | ✅ PASS | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md |
| Advanced function, typed and mandatory parameters | ✅ PASS | `CmdletBinding`, `OutputType`, and explicit empty and null rules |
| Explicit errors | ✅ PASS | Unequal counts throw `DOCS_IDENTITY_INPUT_INVALID`. A null `Item` argument gives an unspecific error (CR-1, Minor) |
| No suppression added | ✅ PASS | Reviewer diff inspection |
| Mirror copies identical | ✅ PASS | The reviewer compared the SHA-256 of eight sources and nine copies |

Python, TypeScript, C#, Bash, and GitHub Actions: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester 6, `*.Tests.ps1`, mirrored `tests/` tree | ✅ PASS | Eight existing files were extended |
| No assertion removed or weakened | ✅ PASS | 135 lines added and 0 removed in the test files |
| No external dependency | ✅ PASS | In-memory inputs only |

---

## 5. Test Coverage Detail

Post-change figures recomputed by the reviewer from `artifacts/pester/powershell-coverage.xml`.

| File | Lines covered | Line coverage | Baseline | Changed lines missed |
|------|---------------|---------------|----------|----------------------|
| `.claude/lib/docs/DocsSurface.psm1` | 134 of 135 | 99.26% | 99.24% | 0 |
| `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` | 103 of 103 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` | 132 of 133 | 99.25% | 99.25% | 0 |
| `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` | 151 of 151 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | 159 of 159 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | 137 of 137 | 100% | 100% | 0 |
| `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | 134 of 134 | 100% | 100% | 0 |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | 175 of 175 | 100% | 100% | 0 |

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, full local run | 46427 passed, 0 failed, 13 skipped, 454 s | evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md and its JUnit file |
| Pester, phase gate P2 | 4680 passed, 0 failed | evidence/regression-testing/pass-after.2027-01-02T18-14.md |
| Pytest, five mirror contract files | 40 passed, 0 failed | evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md |
| Jest, two mirror contract files | 12 passed, 0 failed | evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md |

The reviewer ran no test suite. It ran one scratch script that calls the helper directly.

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Evidence locations | `validate_evidence_locations.py --root .` ended with exit code 0 and no finding | ✅ |
| Merge state | GitHub reports `MERGEABLE` for #1393 | ✅ |
| Remaining uncast two-array sorts | None in `.claude`, `.codex`, `.agents`, `.github`, `scripts`, or the extension resources | ✅ |
| Tier classification | `.claude/lib/docs` is listed as T3 in `quality-tiers.yml`; no project is added. Property tests are not required at T3 | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no evidence, gate, or review step, so no entry is needed | ✅ |
| Workflow files | None changed, so modified-workflow-needs-green-run does not apply | ✅ |
| Absolute paths in the diff | None found | ✅ |

## CI Cross-check

CI ran at the same time as this review. The outcomes below are claims from local evidence, not CI results. S9 compares them with CI.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 format changes, 0 analyzer findings, 0 leak-scan failures | 018dbcf1a0831eff95049b6e1a048acc3d629b1a | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md |
| poshqc / PowerShell QC | pass | 0 failures; 97.35% lines locally, without the integration lane | 018dbcf1a0831eff95049b6e1a048acc3d629b1a | evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md |
| poshqc / PowerShell QC integration lane | pass | none; the lane was not run locally. The unit cases for the same property (PF-001) pass | 018dbcf1a0831eff95049b6e1a048acc3d629b1a | evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md |
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 12 mirror contract tests, 0 failures | 018dbcf1a0831eff95049b6e1a048acc3d629b1a | evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | no total claimed, because no Python file changed; 40 mirror contract tests, 0 failures; includes `Enforce Python coverage thresholds` | 018dbcf1a0831eff95049b6e1a048acc3d629b1a | evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- AC8 and AC9 need the CI results of this head. S9 owns both checks.
- CR-1 (Minor): a null `Item` argument gives an unspecific error. No caller passes null.

### Approved Exceptions

None.

### Removed/Skipped Tests

No test was removed or skipped. The 13 skipped tests are not in the changed files.

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt asks for the full scope from the branch diff.

---

## 9. Summary of Changes

The branch adds and exports `Get-DocsOrdinalSortedItem`, uses it at six docs sites, casts the sort at the UX site, refreshes nine copies, adds regression tests for each site, and describes the behavior change in the changelog.

## 10. Compliance Verdict

### Overall Status: PASS

No remediation inputs were written, because no finding stops the merge.

---

## Appendix A: Test Inventory

- `DocsSurface.Tests.ps1`: seven cases for `Get-DocsOrdinalSortedItem`.
- `DocsAnalyzerArchitecture.Tests.ps1`, `DocsAnalyzerConfigFiles.Tests.ps1`, `DocsAnalyzerPythonApi.Tests.ps1`: returns elements in ordinal path order for inputs in reverse path order.
- `DocsAnalyzerPythonCli.Tests.ps1`: binds the first handoff in path order for inputs in reverse path order.
- `DocsAnalyzerPythonHttp.Tests.ps1`: mounts the first path of a shared dotted module for inputs in reverse path order.
- `DocsAnalyzerRegistry.Tests.ps1`: returns elements by element_id and diagnostics by id, each with its own fields.
- `UxHandoffDocument.Tests.ps1`: sorts boards and a shared foundation with their own hash and approval.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git diff 9d5094026173c950e95c466cda154b52f3f3aa17..HEAD
git diff --stat 183f0226b HEAD -- . ':!.dev'
PYTHONPATH=. python3 scripts/dev_tools/validate_evidence_locations.py --root .
gh pr checks 1393
gh pr view 1393 --json headRefOid,mergeable
# Scratch scripts: line counts, SHA-256, and changed-line coverage;
# helper compared with a LINQ stable sort over 300 generated inputs

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
```
