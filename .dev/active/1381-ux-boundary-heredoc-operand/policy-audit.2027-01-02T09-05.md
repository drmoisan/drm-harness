# Policy Compliance Audit: UX boundary heredoc operand (Issue #1381)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `4e067b323f3284ad7cd7f720ebba74cb9d900e29` of `origin/epic/ux-gated-workflow-integration` and reviewed head `eb983edd431af5a4d20f1f81f3a923aecc37ac0c`; the full branch diff (62 files), summarized in section 9. Re-audit after remediation cycle 1

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 12 files (2 production files in 4 copies each, 4 changed tests) | 44595 tests | 0 failures, 0 errors, 13 skipped | 97.31% lines | 97.32% lines | 100.00% |

Python, TypeScript, C#, and Bash have no changed files on the branch. The remaining changed files are feature records.

In this document SPAN(x) is the word `"$(cat <<'WORD' ... WORD )"` with the body x, STORE is a fixture path under the approval receipt store, STRUCT is `ux-write-boundary-command-structure.ps1`, and CMD is `ux-write-boundary-command.ps1`.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `N/A - out of scope`
- TypeScript post-change coverage artifact: `N/A - out of scope`
- PowerShell baseline coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/baseline/pester.2027-01-02T07-22.md`
- PowerShell post-change coverage artifact: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/pester.2027-01-02T08-55.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch marks the span of a message heredoc in the structure reader, adds one pure function that decides whether a span stands in a counted position, and routes such a command text to the quote-blind read. Remediation cycle 1 corrected finding F1: every counted span of a command whose word was read now returns the blind result with its words, and one record is added when the blind texts give none. The reviewer confirmed on probes of the reader and of the entry hook that F1 is closed. All gates pass and coverage did not drop.

One new blocking finding was identified, F6. When a counted span stands in the same `cp` or `mv` command before a literal target directory in attached form (`-tDIR` or `--target-directory=DIR`), the blind read does not separate the directory from the option name, so a receipt-store directory is not recognized. Without a UX run the call is not refused. The merge base refuses the same text, so this is a regression of the branch. It was introduced by the original change and was not found by the first review.

The reviewer read `artifacts/pester/powershell-coverage.xml` and `artifacts/pester/pester-junit.xml` of the final full run and did not re-run the suite. The commits after that run's head `ad1feb3a4` change only paths in the feature folder.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PARTIAL `.claude/rules/general-unit-test.md` (scenario completeness, finding F6)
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
| **Changed Files Meet Thresholds** | PASS | STRUCT 202 of 202 and CMD 236 of 236 lines in `.claude/hooks` and in `.codex/hooks`, read from the coverage XML. |
| **New Code Coverage** | PASS | No missed line in the four measured files. |
| **Positive Flows** | PASS | `gives a record and no target for <Form>` (28 rows per copy). |
| **Negative Flows** | PASS | `keeps <Form> without a record`, `keeps the exact target of <Form>`. |
| **Edge Cases** | PARTIAL | The permuted `sed` order of F1 and nine further positions have rows now. No row has a counted span before a literal attached target directory, which is the case that fails (F6). |
| **Error Handling** | PASS | Null and empty arguments of the new function are covered. |
| **Concurrency** | N/A | The functions are pure. |
| **State Transitions** | N/A | The functions hold no state. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.32% lines. Change: +0.01% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1381-ux-boundary-heredoc-operand/evidence/qa-gates/pester.2027-01-02T08-55.md`.

Pester measures line and command coverage only, so no branch figure applies. The reviewer read the post-change figures from the coverage XML (58730 of 60349 lines) and obtained the same values.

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
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T08-56.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` with seven acceptance criteria. |
| **Read existing change plans** | PASS | The plan cites the plain-forms design of #1327 and the overlap with #1328. |
| **Document the plan** | PASS | `plan.2027-01-02T01-49.md` and `remediation-plan.2027-01-02T08-02.md`. |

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
| **At or below the 800-line hard limit** | PASS | Logical lines: CMD 499, STRUCT 432, largest changed test file 452. No file reaches 700 lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No existing name or parameter was removed. |
| **No circular dependencies** | PASS | STRUCT does not reference CMD. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Test-UxWriteBoundaryCommandSpanOperand`. |
| **Docs/docstrings** | PASS | Rule M states the positions, the exclusions, the accepted consequence, and the limits. The effect of F6 is not among the limits. |
| **Comment why, not what** | PASS | Comments name the rule or the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `evidence/qa-gates/final-qc-static-powershell.2027-01-02T08-46.md`: no file rewritten. |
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
| **Requirement Test Inventory** | PASS | Original plan: rows R-001 to R-020 were verified by the first review, and each named test is still present with 0 failures. Remediation plan: rows R-001 to R-013 name tests that exist, pass in the final run, and assert their row; the reason of R-014 holds. F6 is a missing case and not a missing test. |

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
| returns the store path as a word for (22 rows per copy) | Positive | PASS |
| adds one record that names the message heredoc (1 per copy) | Positive | PASS |
| keeps a form without a record (9 rows per copy) | Negative | PASS |
| keeps the exact target of (10 rows per copy) | Negative | PASS |
| decides a position (35 rows per copy) | Boundary | PASS |
| denies and gives no output (18 and 4 new rows per runtime) | Decision | PASS |

**Coverage:** 100.00% lines for both files in both hook trees.

**Not covered:** No line. The missing case of F6 is an input and not a line.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Baseline full Pester run | 43838 tests, 0 failures, 13 skipped | Recorded |
| Final full Pester run | 44595 tests, 0 failures, 0 errors, 13 skipped, 451 s | PASS |
| Fail-before run, reader cases | 64 of 406 failed, expected | PASS |
| Fail-before run, decision cases | 12 cases per runtime failed, expected | PASS |
| Fail-before run of cycle 1 | 20 reader cases and 12 decision cases failed, expected | PASS |
| Remediation gate | Pester 4293, pytest 51, Jest 6 passed; 0 failures | PASS |
| Sync check after the merge of #1328 | pytest 2501 and Jest 4351 passed; 0 failures. Two pytest files were left out after a hook refusal and are recorded as not run; the merge changed neither | PASS |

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
| poshqc / PowerShell QC static | pass | 0 findings, no file reformatted | eb983edd431af5a4d20f1f81f3a923aecc37ac0c | final-qc-static-powershell.2027-01-02T08-46.md |
| poshqc / PowerShell QC | pass | 97.32% line repository; 44595 tests, 0 failures | eb983edd431af5a4d20f1f81f3a923aecc37ac0c | pester.2027-01-02T08-55.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | bundle contract files only: 51 passed | eb983edd431af5a4d20f1f81f3a923aecc37ac0c | remediation-gate.R1.2027-01-02T08-31.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F6 (blocking): a literal receipt-store directory in an attached target directory option after a counted span is not refused without a run. See the code review and the remediation inputs.
- F5 of the code review: in a text outside the plain forms, the blind read gives no record for `sed` when a separator or a line feed stands between the command word and the in-place option. The merge base has the same result, for a span and for a literal script. Not blocking.
- F2 to F4 of the first review stay open as non-blocking. F1 is closed.
- The refusal-rate population differs from the #1327 snapshot (21226 against 21720 commands). The evidence states both differences and compares old with new only, as the plan allows. Not blocking.

### Approved Exceptions
- Decision MS-6: the scope choice of the plan and its reading of AC-2.

### Removed/Skipped Tests
**None.** One expected value changed (the placeholder character of the span), as the plan states.

---

## 9. Summary of Changes

- STRUCT (four copies): each character of a span is written as `$`; new function `Test-UxWriteBoundaryCommandSpanOperand`; rule M in the help block.
- CMD (four copies): every counted span of a command whose word was read returns the blind result with its words (cycle 1); a text with a counted span or a command word that holds a span goes to the quote-blind read; a redirection operand with an attached substitution is unresolvable; a result with a substitution record carries the words of the blind texts.
- Four test files: 258 added cases.
- Feature records: `issue.md`, plans, research, evidence, the first review, and the promoted potential entry.

---

## 10. Compliance Verdict

### Overall Status: PARTIAL, remediation required

Coverage verdicts: PowerShell PASS. One blocking finding (F6).

### Policy-by-Policy Summary

- PASS General code change policy
- PARTIAL General unit test policy (edge cases, F6)
- PASS PowerShell code change and unit test policy

### Recommendation

**Not ready for the integration branch.** Correct F6 and review again.

---

## Appendix A: Test Inventory

- `ux-write-boundary-command.PlainForms.Tests.ps1`: `gives a record and no target for <Form>`; `returns the store path as a word for <Form>`; `keeps <Form> without a record`; `keeps the exact target of <Form>`
- `ux-write-boundary-command-structure.Tests.ps1`: `decides <Position> as <Expected>`; `states <Item> in the help block`; `writes the span of a message heredoc as one quoted word of the same length`
- `enforce-ux-write-boundary.Tests.ps1` (both runtimes): `denies <Form> <StateCase> with <Code>`; `gives no output during a run for <Form>`

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 4e067b323f3284ad7cd7f720ebba74cb9d900e29..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Reviewer checks, read-only: coverage XML and JUnit parsing, sha256sum of the copies, logical line counts,
# in-memory reads of the reader versions with pwsh -NoProfile -File <scratch>/probe.ps1, gen2.ps1, gen3.ps1, entry.ps1,
# shape.ps1, and delta.ps1
# Read from executor evidence, not re-run: format, lint, full Pester, pytest, Jest
```

### Parser probes

No probe text was executed. Reader versions: the head, the head before cycle 1 (`2322aa8a2`), and the merge base, each exported to the scratch directory. FX is a fixture store directory with an absolute path.

| Probe set | Result at the head | Comparison |
|---|---|---|
| The three texts of F1, and the same defect after a quoted separator, after a quoted command path with a blank, behind `env`, `if`, `!`, a group, a pipe, a commit, and `sudo -s` | Each gives a record and the store word; the entry hook reports a store target for the five texts read there | The head before cycle 1 gives no store word for the F1 texts |
| 2500 generated texts of the first review, each span against a single-quoted literal | 914 store writes, 0 misses, 0 additional refusals in 214 admitted texts | First review: 10 misses in 1500 texts |
| 5000 generated texts with wider wrappers and permuted option order | 1757 store writes, 1786 governed writes, 3 misses, each of the form of F6 | 11 misses in 2000 texts before cycle 1 |
| 6000 generated texts with spans beside literal paths, head against merge base | 97 texts lose the store path that the merge base recognizes, each with an attached target directory | 0 texts lose every record |
| 4000 generated texts without a span | Equal to the head before cycle 1; 38 differ from the merge base, as in the first review | reference |
| 19 entry-level texts for F6 | 7 give no store target: 6 with a span and 1 with a live substitution | The merge base gives a store target for the 6 with a span and not for the other |
| Scratch candidate of the F6 correction | 0 misses, 0 store paths lost, all 19 entry texts give a store target, no record added or removed | 4000 texts without a span: equal to the head |

Texts of F6, with the entry-level result at the merge base and at the head:

| Text | Merge base | Head |
|---|---|---|
| `cp SPAN(docs/a.md) -tFX` | store target | record only |
| `cp SPAN(docs/a.md) --target-directory=FX` | store target | record only |
| `mv SPAN(docs/a.md) --target-directory=FX` | store target | record only |
| `cp --target-directory=FX SPAN(docs/a.md)` | store target | store target |
| `cp SPAN(docs/a.md) -t FX` | store target | store target |

In the second generated set, 119 texts are refused although the literal spelling is admitted. Each of the 20 listed has a span as the command word, or a span after `sudo -s` beside another command. Rule M states both as counted positions.

Not probed: a live hook process, a profile path that holds a blank, and the Windows path forms.

---

**Audit Completed By:** feature-review (re-audit 1)
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
