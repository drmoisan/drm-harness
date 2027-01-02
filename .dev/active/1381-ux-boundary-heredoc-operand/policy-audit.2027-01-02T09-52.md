# Policy Compliance Audit: UX boundary heredoc operand (Issue #1381)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `4e067b323f3284ad7cd7f720ebba74cb9d900e29` of `origin/epic/ux-gated-workflow-integration` and reviewed head `548369db222d43486b0832cf141863098d7c507f`; the full branch diff (82 files), summarized in section 9. Re-audit after remediation cycle 2

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 12 files (2 production files in 4 copies each, 4 changed tests) | 44671 tests | 0 failures, 0 errors, 13 skipped | 97.31% lines | 97.32% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are feature records.

In this document SPAN(x) is the word `"$(cat <<'WORD' ... WORD )"` with the body x, STORE is a fixture path under the approval receipt store, STRUCT is `ux-write-boundary-command-structure.ps1`, and CMD is `ux-write-boundary-command.ps1`.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/baseline/pester.2027-01-02T07-22.md`
- PowerShell post-change coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/pester.2027-01-02T09-46.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch marks the span of a message heredoc in the structure reader, adds one pure function that decides whether a span stands in a counted position, and routes such a command text to the quote-blind read. Remediation cycle 2 corrected finding F6: the words of a blind result now also hold the value of each attached target directory option and the operands that an exact read of the same text finds. The reviewer confirmed on own probes of the entry target function and of the decision function that F6 is closed. Outside one form, no receipt-store path that the merge base recognizes is lost in 7192 generated texts.

The exception is the form that the comparison record of cycle 2 lists: a span inside an option name of `cp`, `mv`, or `sed`. The reviewer judges it as non-blocking (F7). It is a limit that decision MS-6 confirmed and the help block states, no acceptance criterion speaks of an option name, and the written path is not in the span. A second non-blocking finding is new (F8): a literal governed path in another worktree beside a counted span is no longer refused when only that other worktree has an active run.

All gates pass and coverage did not drop. The reviewer read `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/pester-junit.xml` of the final full run and did not re-run the suite. The commits after that run's head `7e5d48b66` change only paths in the feature folder.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md` (the branch adds no project)
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, C#, and Bash: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full workflow against the resolved base branch. Decision MS-6 of the main session interprets AC-2 (a command-word position that the reader identifies); it narrows no audit scope and was applied as recorded. The statement that criteria which depend on integration CI are pending agrees with the workflow; no criterion of this issue depends on CI.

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
| **No Coverage Regression** | PASS | Both production files stay at 100.00%; repository 97.311% to 97.317%. |
| **Changed Files Meet Thresholds** | PASS | STRUCT 202 of 202 and CMD 233 of 233 lines in `.claude/hooks` and in `.codex/hooks`, read from the coverage XML. |
| **New Code Coverage** | PASS | No missed line in the four measured files. |
| **Positive Flows** | PASS | `gives a record and no target for <Form>` (28 rows per copy). |
| **Negative Flows** | PASS | `keeps <Form> without a record`, `keeps the exact target of <Form>`. |
| **Edge Cases** | PASS | The cases of F6 have rows now: attached, clustered, inline, abbreviated, and quoted target directories, and 13 operand spellings that the blind texts split or change. |
| **Error Handling** | PASS | Null and empty arguments of the new function are covered. |
| **Concurrency** | N/A | The functions are pure. |
| **State Transitions** | N/A | The functions hold no state. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.32% lines. Change: +0.01% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/pester.2027-01-02T09-46.md`.

Pester measures line and command coverage only, so no branch figure applies. The reviewer read the post-change figures from the coverage XML (58724 of 60343 lines) and obtained the same values.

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
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T09-46.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` with seven acceptance criteria. |
| **Read existing change plans** | PASS | The original plan cites the plain-forms design of #1327 and the overlap with #1328. |
| **Document the plan** | PASS | `plan.2027-01-02T01-49.md` and the remediation plans `2027-01-02T08-02` and `2027-01-02T09-05`. |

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
| **At or below the 800-line hard limit** | PASS | Logical lines: CMD 499, STRUCT 432, largest changed test file 457. No file reaches 700 lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No existing name or parameter was removed. |
| **No circular dependencies** | PASS | STRUCT does not reference CMD. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Test-UxWriteBoundaryCommandSpanOperand`. |
| **Docs/docstrings** | PASS | Rule M states the positions, the exclusions, the accepted consequence, and the limits, with the option name of F7. The help of CMD states the further words of cycle 2 and their side effect. |
| **Comment why, not what** | PASS | Comments name the rule or the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static-powershell.2027-01-02T09-38.md`: no file rewritten. |
| **2. Linting** | PASS | Same artifact: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full Pester run, 0 failures. |
| **Full toolchain loop** | PASS | The hash of CMD at the reviewed head equals the one that the static gate recorded, and no file outside the feature folder changed after that gate. |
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
| **Requirement Test Inventory** | PASS | All three plans: each `TEST:` row names a case that exists in the JUnit file of the final run with 0 failures. The rows of cycle 2 (R-001 to R-012, R-014, and R-015) assert their row; the reasons of the `NO-TEST:` rows hold. |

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
| gives a record and no target for (28 rows per copy) | Positive | PASS |
| returns the store path as a word for (36 rows per copy) | Positive | PASS |
| returns the exact operand as a word for (13 rows per copy) | Positive | PASS |
| adds one record that names the message heredoc (1 per copy) | Positive | PASS |
| keeps a form without a record (10 rows per copy) | Negative | PASS |
| keeps the exact target of (10 rows per copy) | Negative | PASS |
| decides a position (35 rows per copy) | Boundary | PASS |
| denies and gives no output (28 and 4 new cases per runtime) | Decision | PASS |

**Coverage:** 100.00% lines for both files in both hook trees.

**Not covered:** No line. The forms of F7 and F8 have no row.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 43838 tests, 0 failures, 13 skipped | Recorded |
| Final full Pester run | 44671 tests, 0 failures, 0 errors, 13 skipped, 422 s | PASS |
| Fail-before runs of the original plan | 64 reader cases and 24 decision cases failed, expected | PASS |
| Fail-before runs of cycle 1 | 20 reader cases and 12 decision cases failed, expected | PASS |
| Fail-before runs of cycle 2 | 44 of 506 reader cases and 16 of 156 decision cases failed, expected | PASS |
| Remediation gate of cycle 2 | Pester 4385, pytest 51, Jest 6 passed; 0 failures | PASS |
| Sync check | The integration branch did not move in cycle 2, so no merge was made | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| Invoke-Formatter | `Invoke-PoshQCFormat` | no file rewritten | PASS |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze` | 0 findings | PASS |
| Pester full gate | launcher `pester` suite | exit 0 | PASS |
| Bundle contract | launcher `pytest` and `jest-extension` selections of the remediation gate | exit 0 | PASS |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 failures | PASS |
| Whitespace | `git diff --check` | no finding | PASS |

---

## CI Cross-check

This epic child has no pull request and no child CI run, so each row compares with the committed local final-QC evidence. CI runs on the integration pull request and is pending there. The Python total (`Enforce Python coverage thresholds`) has no local claim, because no Python file changed.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings, no file reformatted | 548369db222d43486b0832cf141863098d7c507f | final-qc-static-powershell.2027-01-02T09-38.md |
| poshqc / PowerShell QC | pass | 97.32% line repository; 44671 tests, 0 failures | 548369db222d43486b0832cf141863098d7c507f | pester.2027-01-02T09-46.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract files only: 51 passed | 548369db222d43486b0832cf141863098d7c507f | remediation-gate.R2.2027-01-02T09-38.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F7 (not blocking): a span inside an option name of `cp`, `mv`, or `sed` is not counted. The merge base recognized such a text because the placeholder letter fits the option pattern; the head does not. Stated limit of rule M, confirmed by decision MS-6. See the code review.
- F8 (not blocking): a counted span makes the whole text unresolvable, and such a text is decided against the state of the session-root worktree only. A literal governed path in another worktree with an active run, beside the span, is refused at the merge base and not at the head. See the code review.
- F5 of the second review stays open as a follow-up to #1327; the merge base has the same result.
- F2 to F4 stay open as non-blocking. F1 and F6 are closed.
- The refusal-rate population differs from the #1327 snapshot (21226 against 21720 commands). The evidence states both differences and compares old with new only, as the plan allows. Not blocking.

### Approved Exceptions
- Decision MS-6: the scope choice of the plan, its stated limits, and its reading of AC-2.

### Removed/Skipped Tests
**None.** One expected value changed (the placeholder character of the span), as the plan states.

---

## 9. Summary of Changes

- STRUCT (four copies): each character of a span is written as `$`; new function `Test-UxWriteBoundaryCommandSpanOperand`; rule M in the help block.
- CMD (four copies): every counted span of a command whose word was read returns the blind result with its words (cycle 1); the words also hold attached option values and the operands of an exact read (cycle 2); a text with a counted span or a command word that holds a span goes to the quote-blind read; a redirection operand with an attached substitution is unresolvable; a result with a substitution record carries the words of the blind texts.
- Four test files: 334 added cases.
- Feature records: `issue.md`, plans, research, evidence, the first two reviews, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: PASS

Coverage verdicts: PowerShell PASS. No blocking finding. Non-blocking findings: F2, F3, F4, F5, F7, and F8.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell code change and unit test policy

### Recommendation

**Ready for the integration branch.** Record F5, F7, and F8 as follow-ups. The CI run of the integration pull request is pending.

---

## Appendix A: Test Inventory

- `ux-write-boundary-command.PlainForms.Tests.ps1`: `gives a record and no target for <Form>`; `returns the store path as a word for <Form>`; `returns the exact operand as a word for <Form>`; `keeps <Form> without a record`; `keeps the exact target of <Form>`
- `ux-write-boundary-command-structure.Tests.ps1`: `decides <Position> as <Expected>`; `states <Item> in the help block`; `writes the span of a message heredoc as one quoted word of the same length`
- `enforce-ux-write-boundary.Tests.ps1` (both runtimes): `denies <Form> <StateCase> with <Code>`; `gives no output during a run for <Form>`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 4e067b323f3284ad7cd7f720ebba74cb9d900e29..HEAD
git -C <worktree> diff --check 4e067b323f3284ad7cd7f720ebba74cb9d900e29 HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: coverage XML and JUnit parsing, each inventory row against the JUnit names, SHA-256 of the
# copies, logical line counts, and in-memory reads with pwsh -NoProfile -File <scratch>/gen4.ps1, decide.ps1, and gen2.ps1
# Read from executor evidence, not re-run: format, lint, full Pester, pytest, Jest
```

### Parser probes

No probe text was executed and no receipt was written. The reader files of the merge base and of the head were exported to the scratch directory. FX is a fixture file under a synthetic receipt store.

**Generated texts, merge base against head.** Seed 73110, 8000 texts, read through `Get-UxWriteBoundaryEntryTarget`. The generator is the reviewer's own. It combines 21 command words, 14 prefixes, store paths in 7 spellings with 13 special folder names, spans, substitutions, option spellings, and redirections.

| Set | Texts | Store path recognized, merge base | Head | Lost | All output lost |
|---|---|---|---|---|---|
| With a span, none in an option name | 5537 | 2585 | 3677 | 0 | 0 |
| Without a span | 1655 | 642 | 738 | 0 | 0 |
| A span in an option name generated | 808 | 399 | 521 | 10 | 11 |

In the first two sets no exact target of the merge base is missing from a head result that has no record. In 33 texts the list of reported uncovered forms differs.

**Decisions, `Invoke-UxWriteBoundaryDecision` with in-memory seams.** The columns state where a synthetic run is active.

| Text | Merge base: none, session, sibling | Head: none, session, sibling |
|---|---|---|
| The seven texts of F6 and a quoted path with a blank after a span | refused, refused, refused | receipt-store code in all three |
| `cp $(echo docs/a.md) --target-directory=FX` | admitted, refused, admitted | receipt-store code in all three |
| `sed -SPAN(n)i s/a/b/ FX` (F7) | refused, refused, refused | admitted, admitted, admitted |
| `sed -SPAN(n)i s/a/b/ src/main/a.ts` (F7) | admitted, refused, admitted | admitted, admitted, admitted |
| `rm SPAN(docs/a.md) SIBLING/src/main/a.ts` (F8) | admitted, refused, refused | admitted, refused, admitted |
| `rm SPAN(SIBLING/src/main/a.ts)` | admitted, refused, admitted | admitted, refused, admitted |
| A commit message with a trailer, and the same before `rm SIBLING/src/main/a.ts` | admitted; the second refused for the sibling run | equal to the merge base |
| A pull-request body that names FX and holds a greater-than sign; a `grep` pattern | admitted, admitted, admitted | admitted, admitted, admitted |

**Span against the single-quoted literal at the head.** Seed 51, 4000 generated texts of plain forms: 1419 store writes and 1397 governed writes, 0 misses. Of 919 admitted literal texts, 94 are refused with a span; each of the 20 listed has a span as the command word or after `sudo -s`, which rule M states as counted positions.

Not probed: a live hook process, a profile path that holds a blank (the executor comparison covers it), and Windows path forms.

---

**Audit Completed By:** feature-review (re-audit 2)
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
