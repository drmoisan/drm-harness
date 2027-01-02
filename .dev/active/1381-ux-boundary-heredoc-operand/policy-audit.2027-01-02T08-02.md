# Policy Compliance Audit: UX boundary heredoc operand (Issue #1381)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `128a6b99208422720a4fca8f44d0ac510fab9cb9` of `origin/epic/ux-gated-workflow-integration` and reviewed head `2322aa8a2be47bdd9685b60eb7aab2995896127d`; the full branch diff (38 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 12 files (2 production files in 4 copies each, 4 changed tests) | 44040 tests | 0 failures, 0 errors, 13 skipped | 97.31% lines | 97.31% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are feature records.

In this document SPAN(x) is the word `"$(cat <<'WORD' ... WORD )"` with the body x, STORE is a fixture path under the approval receipt store, STRUCT is `ux-write-boundary-command-structure.ps1`, and CMD is `ux-write-boundary-command.ps1`.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/baseline/pester.2027-01-02T07-22.md`
- PowerShell post-change coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/pester.2027-01-02T07-54.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch marks the span of a message heredoc in the structure reader, adds one pure function that decides whether a span stands in a counted position, and routes such a command text to the quote-blind read. It also corrects three forms of a live substitution or an unmodelled prefix option that hid an operand. All gates pass and coverage did not drop.

One blocking finding was identified. When the in-place option of `sed` stands after an earlier span, or after the span that is its operand, the quote-blind read gives no record, its result is discarded, and the receipt-store path in the body is not seen. Without a UX run the call is not refused, which AC-3 requires. Finding F1 in `code-review.2027-01-02T08-02.md` holds the details.

The reviewer read `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/pester-junit.xml` of the final full run and did not re-run the suite. The commits after that run's head `dc60df744` change only paths in the feature folder.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PARTIAL `.claude/rules/general-unit-test.md` (scenario completeness, finding F1)
- PASS `.claude/rules/quality-tiers.md` (the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow against the resolved base branch. Decision MS-6 of the main session interprets AC-2 (a command-word position that the reader identifies); it narrows no audit scope and was applied as recorded.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `scripts/dev_tools/validate_evidence_locations.py --root <worktree>` exited 0. All evidence is under `.dev/active/1381-ux-boundary-heredoc-operand/evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | The new cases call pure functions or the in-memory seams that the suites already have. |
| **Isolation** | PASS | One command text or one position per row. |
| **Fast Execution** | PASS | In-memory reads only. |
| **Determinism** | PASS | No clock, randomness, network, environment read, or file write in the added lines. |
| **Readability & Maintainability** | PASS | Each row names its form in words. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | `evidence/baseline/pester.2027-01-02T07-22.md`. |
| **No Coverage Regression** | PASS | Both production files stay at 100.00%; repository 97.311% to 97.314%. |
| **Changed Files Meet Thresholds** | PASS | STRUCT 202 of 202 and CMD 236 of 236 lines in `.claude/hooks` and in `.codex/hooks`, read from the coverage XML. |
| **New Code Coverage** | PASS | No missed line in the four measured files. |
| **Positive Flows** | PASS | `gives a record and no target for <Form>` (26 rows per copy). |
| **Negative Flows** | PASS | `keeps <Form> without a record`, `keeps the exact target of <Form>`. |
| **Edge Cases** | PARTIAL | Every `sed` row that expects a counted operand has the in-place option before the first span. The permuted order is not tested and is the order that fails (F1). |
| **Error Handling** | PASS | Null and empty arguments of the new function are covered. |
| **Concurrency** | N/A | The functions are pure. |
| **State Transitions** | N/A | The functions hold no state. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.31% lines. Change: +0.00% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/coverage-comparison.2027-01-02T07-54.md`.

Pester measures line and command coverage only, so no branch figure applies. The reviewer read the post-change figures from the coverage XML (58646 of 60265 lines) and obtained the same values.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Assertions carry `-Because` texts and the case name states the form. |
| **Arrange-Act-Assert Pattern** | PASS | One call followed by its assertions. |
| **Document Intent** | PASS | Each new context has a comment that names the rule or the issue. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No network, process, or temporary file. |
| **Use Mocks/Stubs** | PASS | Existing seams only. |
| **Environment Stability** | PASS | No environment, location, or global state is set. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T07-54.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` with seven acceptance criteria. |
| **Read existing change plans** | PASS | The plan cites the plain-forms design of #1327 and the overlap with #1328. |
| **Document the plan** | PASS | `plan.2027-01-02T01-49.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | One function decides the positions; the existing blind read gives the records. |
| **Reusability** | PASS | The option table of CMD is passed in and not copied. |
| **Extensibility** | PASS | A position is added in one function. |
| **Separation of concerns** | PASS | Both files stay pure; the entry hooks are unchanged. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | STRUCT holds the rule, CMD derives the targets. |
| **At or below the 800-line hard limit** | PASS | Logical lines: CMD 499, STRUCT 432, largest changed test file 449. No file reaches 700 lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No existing name or parameter was removed. |
| **No circular dependencies** | PASS | STRUCT does not reference CMD. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Test-UxWriteBoundaryCommandSpanOperand`. |
| **Docs/docstrings** | PASS | Rule M states the positions, the exclusions, the accepted consequence, and the limits. The order of the `sed` options (F1) is not among the limits. |
| **Comment why, not what** | PASS | Comments name the rule or the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static-powershell.2027-01-02T07-44.md`: no file rewritten. |
| **2. Linting** | PASS | Same artifact: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester run, 0 failures. |
| **Full toolchain loop** | PASS | The hashes of the 12 files at the reviewed head equal those recorded by the static gate. |
| **Explicit reporting** | PASS | Each gate has an artifact with its command and exit code. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | One commit per task with the issue scope in the message. |
| **Design choices explained** | PASS | **Scope choice** of the plan and rule M. |
| **Update supporting documents** | PASS | Help blocks of both files. |
| **Provide next steps** | PASS | Section 8. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Reviewer hash comparison: the four copies of STRUCT are equal and the four copies of CMD are equal. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows/`, `.github/actions/`, or `scripts/benchmarks/` changed. |
| **Process-reduction ledger** | N/A | The branch reduces no evidence, task, gate, or review step. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **Tier classification** | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| **Requirement Test Inventory** | PASS | Rows R-001 to R-020: each named test exists, has 0 failures in the final run, and asserts its row; the reasons of the two rows without a test hold. The `sed` order of F1 is a missing case under R-001 and R-008 and not a missing test. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | No file rewritten. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType([bool])]` on the new function. |
| **Parameter validation** | PASS | Null and empty values are allowed explicitly. |
| **Avoid global state** | PASS | No script-scoped state was added. |
| **Error handling** | PASS | No new catch block and no silent failure. |
| **Approved verbs** | PASS | `Test`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `Context`, `It -ForEach`. |
| **Use PoshQC Configuration** | PASS | All recorded runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | The cases assert targets, records, words, and hook decisions. |
| **Organization** | PASS | The cases stand in the existing mirrored files. |
| **File Naming** | PASS | No test file was added. |

---

## 5. Test Coverage Detail

### ux-write-boundary-command.ps1 and ux-write-boundary-command-structure.ps1

| Test Name | Scenario Type | Status |
|---|---|---|
| gives a record and no target for (26 rows per copy) | Positive | PASS |
| returns the store path as a word for (6 rows per copy) | Positive | PASS |
| keeps a form without a record (8 rows per copy) | Negative | PASS |
| keeps the exact target of (8 rows per copy) | Negative | PASS |
| decides a position (35 rows per copy) | Boundary | PASS |
| denies and gives no output (12 and 4 new rows per runtime) | Decision | PASS |

**Coverage:** 100.00% lines for both files in both hook trees.

**Not covered:** No line. The missing case of F1 is an input and not a line.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 43838 tests, 0 failures, 13 skipped | Recorded |
| Final full Pester run | 44040 tests, 0 failures, 0 errors, 13 skipped, 557 s | PASS |
| Fail-before run, reader cases | 64 of 406 failed, expected | PASS |
| Fail-before run, decision cases | 12 cases per runtime failed, expected | PASS |
| Phase gate | Pester 4237, pytest 51, Jest 6 passed; 0 failures | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-PoshQCFormat` | no file rewritten | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contract | launcher `pytest` and `jest-extension` selections of the phase gate | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Whitespace | `git diff --check` | no finding | PASS |

---

## CI Cross-check

This epic child has no pull request and no child CI run, so each row compares with the committed local final-QC evidence. CI runs on the integration pull request and is pending there. The Python total (`Enforce Python coverage thresholds`) has no local claim, because no Python file changed.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, no file reformatted | 2322aa8a2be47bdd9685b60eb7aab2995896127d | final-qc-static-powershell.2027-01-02T07-44.md |
| poshqc / PowerShell QC | pass | 97.31% line repository; 44040 tests, 0 failures | 2322aa8a2be47bdd9685b60eb7aab2995896127d | pester.2027-01-02T07-54.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract files only: 51 passed | 2322aa8a2be47bdd9685b60eb7aab2995896127d | phase-gate.P1.2027-01-02T07-43.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1 (blocking): a receipt-store path in the span operand of `sed` is not refused without a run when the in-place option stands after a span. See the code review and the remediation inputs.
- F2 to F4 of the code review. Not blocking.
- The refusal-rate population differs from the #1327 snapshot (21226 against 21720 commands). The evidence states both differences and compares old with new only, as the plan allows. Not blocking.

### Approved Exceptions
- Decision MS-6: the scope choice of the plan and its reading of AC-2.

### Removed/Skipped Tests
**None.** One expected value changed (the placeholder character of the span), as the plan states.

---

## 9. Summary of Changes

- STRUCT (four copies): each character of a span is written as `$`; new function `Test-UxWriteBoundaryCommandSpanOperand`; rule M in the help block.
- CMD (four copies): a text with a counted span or a command word that holds a span goes to the quote-blind read; a redirection operand with an attached substitution is unresolvable; a result with a substitution record carries the words of the blind texts.
- Four test files: 202 added cases.
- Feature records: `issue.md`, plan, research, evidence, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: PARTIAL, remediation required

Coverage verdicts: PowerShell PASS. One blocking finding (F1).

### Policy-by-Policy Summary

- PASS General code change policy
- PARTIAL General unit test policy (edge cases, F1)
- PASS PowerShell code change and unit test policy

### Recommendation

**Not ready for the integration branch.** Correct F1 and review again.

---

## Appendix A: Test Inventory

- `ux-write-boundary-command.PlainForms.Tests.ps1`: `gives a record and no target for <Form>`; `returns the store path as a word for <Form>`; `keeps <Form> without a record`; `keeps the exact target of <Form>`
- `ux-write-boundary-command-structure.Tests.ps1`: `decides <Position> as <Expected>`; `states <Item> in the help block`; `writes the span of a message heredoc as one quoted word of the same length`
- `enforce-ux-write-boundary.Tests.ps1` (both runtimes): `denies <Form> <StateCase> with <Code>`; `gives no output during a run for <Form>`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 128a6b99208422720a4fca8f44d0ac510fab9cb9..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: coverage XML and JUnit parsing, sha256sum of the copies, logical line counts,
# in-memory reads of the two reader versions with pwsh -NoProfile -File <scratch>/probe.ps1, entry.ps1, and delta.ps1
# Read from executor evidence, not re-run: format, lint, full Pester, pytest, Jest
```

### Parser probes

No probe text was executed. The base version of the reader files was exported from the merge base.

| Probe set | Result at the head | Result at the merge base |
|---|---|---|
| 57 stated texts (operands, operators with and without a blank, reserved words, prefix words, groups, substitutions, attached substitutions, commit messages) | The five texts listed below the table differ from the expected result or are notable; the others are as rule M states | The span and attached-substitution texts hide the operand |
| Generated texts with a seed: each span is compared with the same body in single quotes | 1500 texts, 560 with a store write: 10 texts lose the store path, all with `sed` and the in-place option after a span; 0 governed targets without a record; 0 additional refusals in 128 admitted texts | 300 texts: 117 misses |
| 4000 generated texts without a span, head against base | 38 differ, each a redirection operand with an attached substitution; no record is lost | reference |
| Entry-level targets (11 texts) | The three `sed` texts of F1 give no store target; `rm`, `sed -i` first, and the attached-substitution forms do | The span texts give no store target |
| Scratch candidate of the F1 correction | 2500 generated texts: 0 misses, 0 additional refusals; 4000 texts without a span: 0 differences from the head | not applicable |

Texts of note, each with the in-place option after a span:

- `sed SPAN(s/a/b/) -i SPAN(STORE)`: one record of kind variable, no words, no store target.
- `sed -e SPAN(s/a/b/) -i SPAN(STORE)`: the same.
- `sed s/a/b/ SPAN(STORE) -i`: the same. The literal spelling `sed s/a/b/ 'STORE' -i` gives a store target.
- `mkdir -pm SPAN(755) docs/a`: refused during a run, because the clustered option is not in the value table. This is in the fail-closed direction and equals the reading of the exact parser.
- `git commit -m SPAN(note on STORE) && echo x > log$(date)`: store word present, refused with and without a run (F2).

Not probed: texts outside the plain forms beyond those in the committed suites, because the branch does not change their path, and a live hook process.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
