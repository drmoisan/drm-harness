# Policy Compliance Audit: records-leg-zero-byte-checkpoint-read-as-absent (#1301)

**Audit Date:** 2026-12-31  
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` of `main` (origin/main) and reviewed head `759e9072352319920a881331206c1608ec081f89`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 3 files (hook, bundle copy, test) | 34494 tests | ✅ 34472 pass, 0 fail, 22 disabled | 97.07% lines | 97.07% lines | 100% (all 4 statement lines of the changed reader) |

Markdown and JSON evidence files in the feature folder are the only other changes. Python, TypeScript, C#, and Bash have zero changed files.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md`
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml`, summarized in `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md`
- Per-language comparison summary: section 1.2.1 and `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/coverage-comparison.2026-12-31T22-16.md`

---

## Executive Summary

The branch corrects one PowerShell reader so that an existing zero-byte checkpoint gives an empty string instead of `$null`. The change is applied identically to the hook and its bundle copy, and six test rows are added. The full branch diff against the merge base was reviewed. No FAIL or PARTIAL result was found.

The reviewer parsed the post-change JUnit and coverage files directly, compared the two hook copies with `cmp`, and ran the committed reader on a real zero-byte file under PowerShell 7. The baseline figures are taken from the baseline evidence artifact because the later full run overwrote the raw baseline files.

**Policy documents evaluated:**
- ✅ `general-code-change`
- ✅ `general-unit-test`
- ✅ `quality-tiers` (`quality-tiers.yml` exists; `.claude/hooks` is classified)

**Language-specific policies evaluated:**
- ✅ PowerShell
- N/A Python, Bash, TypeScript, C#, JSON configuration: no changed files

**Temporary artifacts cleanup:**
- ✅ The branch diff contains no temporary script. The reviewer's probe files were kept outside the repository and its zero-byte probe file and script were deleted.

---

## Rejected Scope Narrowing

None. The delegation asked for the full workflow and did not narrow the scope.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | ✅ PASS | `BeforeEach` resets `$script:ExistingLeaf` and both cmdlet mocks before each new row; the file passed in the parallel gate. |
| **Isolation** | ✅ PASS | Four rows each cover one reader state; two rows each cover one caller. |
| **Fast Execution** | ✅ PASS | The new rows perform no process, network, or file work. |
| **Determinism** | ✅ PASS | Git, worktree listing, `Test-Path`, and `Get-Content` are mocked or injected; no clock or randomness. |
| **Readability & Maintainability** | ✅ PASS | Row names state the condition and result; comments explain the mock design. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | 97.07% repo-wide lines (52059 of 53629); changed hook 100.00% (36 of 36). Artifact: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md` |
| **No Coverage Regression** | ✅ PASS | 97.07% repo-wide (52061 of 53631); changed hook 100.00% (38 of 38). Artifact: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/coverage-comparison.2026-12-31T22-16.md` |
| **Changed Files Meet Thresholds** | ✅ PASS | Changed hook 100.00% lines against the 85% line threshold. The bundle copy is outside the measured roots by existing configuration, which this branch does not change, and is byte-identical to the measured source. |
| **New Code Coverage** | ✅ PASS | Lines 49 to 52 of the hook have no missed instruction in `artifacts/pester/powershell-coverage.xml`. |
| **Comprehensive Coverage** | ✅ PASS | All four reader states, the root check, and the other-worktree scan are exercised. |
| **Positive Flows** | ✅ PASS | `returns the text of a non-empty file` |
| **Negative Flows** | ✅ PASS | `returns $null for an absent leaf` |
| **Edge Cases** | ✅ PASS | `returns an empty string for an existing file whose read emits nothing` |
| **Error Handling** | ✅ PASS | `throws when the read fails` |
| **Concurrency** | N/A | The reader has no concurrent behavior. |
| **State Transitions** | N/A | The reader is stateless. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.07% lines -> Post-change: 97.07% lines. Change: 0.00 percentage points. New/changed-code coverage: 100%. Disposition: PASS. Evidence: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md`, `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/coverage-comparison.2026-12-31T22-16.md`.

Pester measures no branch coverage, so no branch threshold applies.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | The fail-before run named the exact failing rows. Artifact: `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/regression-testing/fail-before.2026-12-31T21-34.md` |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Each new row marks its sections. |
| **Document Intent** | ✅ PASS | The Describe name carries the issue number and scope. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No row starts a process or reads a real checkpoint. |
| **Use Mocks/Stubs** | ✅ PASS | Cmdlet mocks carry a `-ParameterFilter` limited to `/synthetic-worktrees/*`. |
| **Environment Stability** | ✅ PASS | No temporary file, environment variable, or global is used; paths use forward slashes. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This audit is the policy review for the branch. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | Issue #1301 and `spec.md` state the defect and the reader contract. |
| **Read existing change plans** | ✅ PASS | The spec refers to finding D1 of the #1296 remediation inputs. |
| **Document the plan** | ✅ PASS | `plan.2026-12-30T20-23.md`; all tasks are checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Three statements replace one; no new function. |
| **Reusability** | ✅ PASS | Follows the existing null-to-empty reader idiom of the repository. |
| **Extensibility** | ✅ PASS | The function signature is unchanged. |
| **Separation of concerns** | ✅ PASS | The I/O seam is corrected; decision logic is unchanged. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | The change is confined to one function. |
| **At or below the 800-line hard limit** | ✅ PASS | Hook and bundle copy: 141 lines each. Test file: 340 lines. No file reaches 700 lines and `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | ✅ PASS | No new function or parameter. |
| **No circular dependencies** | ✅ PASS | No dependency was added. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | `$text`, `$script:ZeroLeaf`, `$script:OtherLeaf`. |
| **Docs/docstrings** | ✅ PASS | The function synopsis states both the `$null` and the empty-string results. |
| **Comment why, not what** | ✅ PASS | The mock comment states why the read emits nothing. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | PoshQC format; 0 files rewritten. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **2. Linting** | ✅ PASS | PSScriptAnalyzer with the repository settings; 0 findings in each of the 3 files. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **3. Type checking** | N/A | Not applicable to PowerShell. |
| **4. Architecture and contract checks** | ✅ PASS | Quality-tier check, harness generation check, and leak scan exit 0. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/phase-gate.P2.2026-12-31T21-53.md` |
| **5. Testing** | ✅ PASS | Full Pester gate exit 0; Python contract selection 34 passed. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md`, `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pytest-contract-selection.2026-12-31T22-29.md` |
| **Full toolchain loop** | ✅ PASS | Format, analyze, and test completed in one pass with no restart. Integration tests run in CI. |
| **Explicit reporting** | ✅ PASS | Commands and exit codes are in the cited artifacts. |

No path outside `.dev/` changed after commit `14d8e009c`, so the final QC results apply to the reviewed head.

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects and the spec describe the change. |
| **Design choices explained** | ✅ PASS | The spec states the design and the non-goals. |
| **Update supporting documents** | ✅ PASS | Function help is updated; no other document states the changed fact. |
| **Provide next steps** | ✅ PASS | The spec names the separate CR-5 documentation follow-up. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | 0 files rewritten. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **Linting with PSScriptAnalyzer** | ✅ PASS | 0 findings. `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **Fix all findings** | ✅ PASS | No findings to fix. |
| **PowerShell version** | ✅ PASS | The hook declares PowerShell 7+. The syntax used is not version-specific. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | `CmdletBinding` and `OutputType` are retained. |
| **Parameter validation** | ✅ PASS | `Path` stays mandatory and typed. |
| **Avoid global state** | ✅ PASS | None added in production code. |
| **Error handling** | ✅ PASS | `-ErrorAction Stop` is retained; the caller maps a reader failure to `FOLDER_UNRESOLVED`. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | 141, 141, and 340 lines. |
| **Approved verbs** | ✅ PASS | `Get-` is unchanged. |
| **Comment why** | ✅ PASS | See section 2.4. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **Step 2: Analyze** | ✅ PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| **Step 3: Type check** | N/A | Not applicable to PowerShell. |
| **Step 4: Test** | ✅ PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` |
| **Rerun loop if needed** | ✅ PASS | No restart was needed. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester** | ✅ PASS | Existing Pester file extended with one Describe. |
| **Use PoshQC Configuration** | ✅ PASS | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`, which runs `Invoke-PoshQCParallelTest`. |
| **PowerShell version** | ✅ PASS | The test file requires version 7.0. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | ✅ PASS | One behavior per row. |
| **Test Behavior Over Implementation** | ✅ PASS | Rows assert the result, its type and length, and the deny code. |
| **Mocking Used Sparingly** | ✅ PASS | Only the two file cmdlets are mocked; the real reader and decision functions run. |
| **Organization** | ✅ PASS | Test file `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` covers `.claude/hooks/enforce-model-routing-receipt-records.ps1`, following the existing hook test layout. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | ✅ PASS | `.Tests.ps1` suffix. |
| **Describe/Context/It Structure** | ✅ PASS | One new Describe with six It blocks. |
| **Logical Grouping** | ✅ PASS | Separate from the Describe that mocks the reader. |
| **Docstrings/Comments** | ✅ PASS | Row names and arrange comments. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | ✅ PASS | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` |
| **No Alternative Test Runners** | ✅ PASS | The launcher was used for every recorded suite run. |

---

## 5. Test Coverage Detail

### Get-ModelRoutingRecordsOnlyFileText and its callers (6 new tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| returns an empty string for an existing file whose read emits nothing | Edge Case | 49 to 51 | ✅ |
| returns $null for an absent leaf | Negative | 49 | ✅ |
| returns the text of a non-empty file | Positive | 49 to 52 | ✅ |
| throws when the read fails | Error Handling | 49 to 50 | ✅ |
| declines with CHECKPOINT_PRESENT for a zero-byte root checkpoint | Edge Case | root check of the decision | ✅ |
| declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree | Edge Case | other-worktree scan | ✅ |

**Coverage:** 100% of the reader (lines 49 to 52)

**Not covered:** None

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 34494 | ✅ |
| Tests Passed | 34472 | ✅ |
| Tests Failed | 0 | ✅ |
| Disabled | 22, equal to the baseline | ✅ |
| Execution Time | 1101 s for the full gate | ✅ |
| Test File Size | 340 logical lines | ✅ |
| Code Coverage | 97.07% lines; no branch metric | ✅ |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format | 0 files rewritten | ✅ |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with repository settings | 0 findings | ✅ |
| Pester Tests | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | 0 failures | ✅ |
| Evidence locations | `python3 scripts/dev_tools/validate_evidence_locations.py --root .` | exit 0 | ✅ |

**Notes:** The first baseline Pester attempt failed because the host has no `python` command. The executor added the worktree virtual environment to `PATH`, re-ran, and recorded both runs in `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md`.

---

## CI Cross-check

No pull request exists for this head yet. Outcomes below are claims from local evidence for comparison with CI at the reviewed head; no CI run was read.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 findings, 0 files rewritten | 759e9072352319920a881331206c1608ec081f89 | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-static-powershell.2026-12-31T21-54.md` |
| poshqc / PowerShell QC | pass | 97.07% lines (52061 of 53631) | 759e9072352319920a881331206c1608ec081f89 | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failures | 759e9072352319920a881331206c1608ec081f89 | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` (local run on Linux) |

The Python total is not relied on because no Python file changed.

---

## Evidence Location Compliance

No file in the branch diff is under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. The location validator exited 0. All evidence is under the feature folder.

---

## 8. Gaps and Exceptions

### Identified Gaps
**None** that affects compliance. Rule-specific checks:

- modified-workflow-needs-green-run: not triggered; no workflow, benchmark, or action path changed.
- Documentation surface check: not applicable; `docs/documentation-estate/docs-profile.json` is absent.
- Process-reduction ledger: not triggered; no gate, task, or evidence rule is reduced.
- Coverage exclusions and `.push-down-manifest.json`: unchanged.

### Approved Exceptions
**None.** One execution condition is recorded for the coordinator: the executor set `XDG_STATE_HOME` to a directory in this worktree, so its suites held a worktree-local lock and did not queue behind suites of other worktrees. The executor and orchestrator attribute this to owner directive OD-1. The full gate passed under that condition. See the Info row of the code review.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

The checkpoint reader of the records-only delegation leg now returns an empty string for an existing zero-byte file, so both callers treat that file as a present checkpoint.

---

## 10. Compliance Verdict

### Overall Status: ✅ FULLY COMPLIANT

All required baseline, QA, and coverage-comparison artifacts are present with numeric values, and no policy failure was found.

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ All subsections pass.

#### Language-Specific Code Change Policy (Section 3)
- ✅ PowerShell: all subsections pass.

#### General Unit Test Policy (Section 1)
- ✅ All subsections pass.

#### Language-Specific Unit Test Policy (Section 4)
- ✅ PowerShell: all subsections pass.

### Metrics Summary

- ✅ 34472 tests passing, 0 failing
- ✅ 97.07% repo-wide line coverage; 100% for the changed hook
- ✅ All code quality checks passing

### Recommendation

**Ready for merge** once CI is green on the pull request head.

---

## Appendix A: Test Inventory

1. model-routing records-only file-text reader over mocked cmdlets (#1301) › returns an empty string for an existing file whose read emits nothing
2. same Describe › returns $null for an absent leaf
3. same Describe › returns the text of a non-empty file
4. same Describe › throws when the read fails
5. same Describe › declines with CHECKPOINT_PRESENT for a zero-byte root checkpoint
6. same Describe › declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree
7. model-routing records-only file-text seam (#1296) › the existing absent-path assertion, tightened

---

## Appendix B: Toolchain Commands Reference

Run by the reviewer:

```bash
git diff 9aec8aca0c049a696bccdf256633b5d6cb268453..759e9072352319920a881331206c1608ec081f89
cmp .claude/hooks/enforce-model-routing-receipt-records.ps1 extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1
PYTHONPATH=. python3 scripts/dev_tools/validate_evidence_locations.py --root .
```

Recorded by the executor and read from evidence:

```bash
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <three push-down contract test files>
```

---

**Audit Completed By:** feature-review agent  
**Audit Date:** 2026-12-31  
**Policy Version:** Current (as of audit date)
