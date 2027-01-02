# Policy Compliance Audit: UX boundary option span (Issue #1385)

---

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `3b19e131cdf37286d28b017483b6023838aff5cf` of `origin/epic/ux-gated-workflow-integration` and reviewed head `407c81284600eb4a54760160598e4a6413caf0e2`; the full branch diff (84 files), summarized in section 9

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 38 files (25 production files and bundle copies, 13 test files) | 46373 tests | 0 failures, 0 errors, 13 skipped | 97.34% lines | 97.35% lines | 100.00% lines |
| Python | 1 test file | 18136 tests | 0 failures, 7 skipped | 98.04% lines, 95.60% branches | 98.04% lines, 95.60% branches | 100.00% lines (no production line changed) |
| TypeScript | 1 test file | 7941 tests | 0 failures, 1 skipped | 97.79% lines, 95.41% branches | 97.79% lines, 95.41% branches | 100.00% lines (no production line changed) |

C# and Bash have no changed files on the branch. The other changed files are two JSON manifests and Markdown.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/baseline/suite-jest-extension.2027-01-02T13-04.md`
- TypeScript post-change coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/final-qc-jest-extension.2027-01-02T15-29.md`
- PowerShell baseline coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/baseline/suite-pester.2027-01-02T13-04.md`
- PowerShell post-change coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/final-qc-pester.2027-01-02T15-28.md`
- Python baseline coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/baseline/suite-pytest.2027-01-02T13-04.md`
- Python post-change coverage artifact: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/final-qc-pytest.2027-01-02T15-28.md`
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch corrects findings F7 and F8 of #1381 in the command reader of the UX write boundary, after a split of the reader file. It also corrects the file-tool rule U3 of the agent write-scope hook, the refusal of an empty list item by the implementation handoff writer, and two documents.

No blocking finding was found. The reviewer compared the reader before #1381, the reader at the merge base, and the reader at the head over 4000 texts of an independent generator. The head loses no refusal and no receipt-store path against either reader. The merge base loses refusals in 517 of these texts, so the generator covers the defect. The Claude and Codex decisions are equal in every text.

The two points that the executor reported are judged in the code review as findings R1 and R2. Neither is blocking. R2 concerns a hook refusal that was followed by a changed text and a second run; the committed evidence does not mention it. It does not affect the validity of the comparison.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- PASS `.claude/rules/python.md` and `.claude/rules/typescript.md` for one test list each
- N/A C#, Bash, and GitHub Actions: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the whole branch diff.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root <worktree>` exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row builds its own in-memory state. |
| **Isolation** | PASS | Span positions, reader results, and hook decisions have separate tests. |
| **Fast Execution** | PASS | The sync selection of 7689 tests and the other suites ran in 56 seconds. |
| **Determinism** | PASS | State, profile, worktree list, and user profile are injected. |
| **Readability & Maintainability** | PASS | Case names state the position, the form, and the state. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | Three suite records in `evidence/baseline/`; two are cited under the stated conditions and one was run. |
| **No Coverage Regression** | PASS | 1617 uncovered lines before and after. |
| **Changed Files Meet Thresholds** | PASS | Read from the report: command file 146 of 146, structure file 213 of 213, scan file 148 of 148 in both hook trees; Claude entry 161 of 167 (96.41%), Codex entry 163 of 172 (94.77%); agent write scope 87 of 87; handoff module 175 of 175. |
| **New Code Coverage** | PASS | New words file: 107 of 107 in both hook trees. |
| **Positive Flows** | PASS | Counted positions, exact targets, and respelled protected paths. |
| **Negative Flows** | PASS | Positions that do not count, admitted ordinary commands, and names that only resemble a protected path. |
| **Edge Cases** | PASS | Option-like tokens after `--`, attached values, a literal operand in a sibling worktree, nested empty items. |
| **Error Handling** | PASS | Exit code 1, the named refusal line, and zero write calls of the handoff command. |
| **Concurrency** | N/A | One call, no shared state. |
| **State Transitions** | PASS | No run, a run before G4, and a run in a sibling worktree; the suites of #1386 cover four approved gates. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.34% lines -> Post-change: 97.35% lines. Change: +0.01% lines. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/coverage-comparison.2027-01-02T15-29.md`.
- Python: Baseline: 98.04% lines, 95.60% branches -> Post-change: 98.04% lines, 95.60% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/coverage-comparison.2027-01-02T15-29.md`.
- TypeScript: Baseline: 97.79% lines, 95.41% branches -> Post-change: 97.79% lines, 95.41% branches. Change: +0.00% lines, +0.00% branches. New/changed-code coverage: 100.00%. Disposition: PASS. Evidence: `.dev/active/1385-ux-boundary-option-span/evidence/qa-gates/coverage-comparison.2027-01-02T15-29.md`.

No production line changed in Python and TypeScript, so no changed production line is uncovered. Pester measures no branch coverage, so no branch figure applies to it.

The reviewer read the same totals from the reports of the final runs: 59336 of 60953 PowerShell lines; 36157 of 36881 lines and 13440 of 14058 branches for pytest; 80959 of 82790 lines and 13164 of 13797 branches for Jest. The bundle copies are outside the coverage scope of the repository configuration; they are byte-identical to the measured files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Decision rows use `-Because` with the reason text. |
| **Arrange-Act-Assert Pattern** | PASS | Separated by blank lines. |
| **Document Intent** | PASS | Comments name the issue and the finding of each row group. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No process, network call, or temporary file. |
| **Use Mocks/Stubs** | PASS | Only at the existing seams. |
| **Environment Stability** | PASS | The user profile is a fixture value; no approval receipt is created or read. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2027-01-02T15-31.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `spec.md` and `issue.md`. |
| **Read existing change plans** | PASS | The research file and the reviews of #1381. |
| **Document the plan** | PASS | `plan.2027-01-02T07-15.md`; no task is open. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | Two rules inside the one function that owns rule M; no command or option is added to the model. |
| **Reusability** | PASS | F8 returns the exact read that existed already. |
| **Extensibility** | PASS | The routing decision is now a named function. |
| **Separation of concerns** | PASS | Word lists and word helpers, structure, and targets are in separate files. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | The words file calls no function of its siblings. |
| **At or below the 800-line hard limit** | PASS | Logical lines: largest production file 472, largest test file 500. No file reaches 700. |
| **Public vs internal** | PASS | No reason code and no exported name changed. |
| **No circular dependencies** | PASS | One guarded load line per entry file. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | `Get-UxWriteBoundaryCommandHiddenResult`, `Test-UxHandoffEmptyItem`. |
| **Docs/docstrings** | PASS | The help states both rules and removes the former limit. Finding R3 names one limit that it does not state. |
| **Comment why, not what** | PASS | The comments on `PSBase` and on the comma operator give the reason. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | PowerShell 0 of 56 files to rewrite, by direct check, so files below dot folders are included; black and prettier exit 0. |
| **2. Linting** | PASS | `Invoke-ScriptAnalyzer` 0 diagnostics over the same files; ruff and eslint 0 errors. |
| **3. Type checking** | PASS | pyright and tsc 0 errors. |
| **4. Testing** | PASS | Three full suites, 0 failures. |
| **Full toolchain loop** | PASS | One clean pass. Later commits change only files of the feature folder. |
| **Explicit reporting** | PASS | Each gate has an artifact with command and exit code. Finding R2 names one event that the evidence omits. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| **Summarize changes** | PASS | Commits carry the issue scope; the split has its own commit. |
| **Design choices explained** | PASS | `## Proposed Fix` of the specification. |
| **Update supporting documents** | PASS | User guide, brief in four copies, help texts, and the specification of #1330. |
| **Provide next steps** | PASS | Out-of-scope findings F2, F3, and F5 are named. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Hash comparison by the reviewer: each of the four reader files is equal in 4 copies, each entry text in 2, the write-scope hook in 2, the handoff module in 3. |
| **Harness generation** | PASS | `Invoke-HarnessGeneration.ps1 -Check` run by the reviewer: no drift. |
| **modified-workflow-needs-green-run** | N/A | No path under `.github/` or `scripts/` changed. |
| **Process-reduction ledger** | N/A | No evidence, task, gate, or review step is reduced. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest changed. |
| **File-size baseline** | PASS | `config/file-size-baseline.json` is unchanged. |
| **Tier classification** | PASS | No project is added. |
| **Dependencies** | PASS | No package or lock file changed. |
| **Requirement Test Inventory** | PASS | Each named test exists and passed in the JUnit file. The NO-TEST rows R-007 and R-016 to R-019 name records that hold the statements. |
| **Files reserved for #1386** | PASS | None is in the diff; the user guide differs in the Penpot bullet only. |
| **Windows behavior** | PASS by reading, pending CI | Windows path forms are synthetic texts. No Windows host was available. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatting with Invoke-Formatter** | PASS | 0 files differ. |
| **Linting with PSScriptAnalyzer** | PASS | 0 findings; no suppression added. |
| **Advanced functions** | PASS | `[CmdletBinding()]` and `[OutputType()]` present. |
| **Error handling** | PASS | The new file loads through the dependency guard and a load failure denies. |
| **Approved verbs** | PASS | `Get-`, `Test-`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Use Pester v6.x** | PASS | `Describe`, `It -ForEach`, `BeforeDiscovery`. |
| **Use PoshQC Configuration** | PASS | All recorded runs used the launcher. |
| **Test Behavior Over Implementation** | PASS | Decisions, codes, and operands are asserted. |
| **File Naming** | PASS | `*.Tests.ps1` under the mirrored `tests/` tree. |
| **Assertions not weakened** | PASS | 21 rows per copy moved from a count of 0 targets to their exact operands, which is the corrected behavior of F8. No row was removed. |

---

## 5. Test Coverage Detail

### Changed behavior

| Test Name | Scenario Type | Status |
|---|---|---|
| `decides <Position> as <Expected>` | Span positions of F7 | PASS |
| `gives a record and the exact targets for <Form>` (50) | Exact targets of F8 | PASS |
| `denies <Form> with a run before G4 with <Code>` (8) | Decisions for a governed path, both runtimes | PASS |
| `denies a literal operand in a sibling worktree beside a span` (2) | Sibling decision, both runtimes | PASS |
| `denies <Agent> a write to <Protected> (U3)` | Letter case and trailing dots | PASS |
| `refusal of <Case> beside a filled member exits 1 with the named line and no write (fixture)` (3) | Handoff refusal | PASS |

**Coverage:** 100.00% of added lines.

**Not covered:** no added line.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Final full Pester run | 46373 tests, 0 failures, 0 errors, 13 skipped | PASS |
| Final full pytest run | 18129 passed, 0 failed, 7 skipped | PASS |
| Final full Jest run | 7940 passed, 0 failed, 1 skipped | PASS |
| Reviewer Jest selection (two push-down test files) | 14 passed, 0 failed | PASS |

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format and analyzer | `Invoke-Formatter`, `Invoke-ScriptAnalyzer` | 0 findings | PASS |
| Generator | `Invoke-HarnessGeneration.ps1 -Check` | no drift | PASS |
| Whitespace | `git diff --check` | one trailing blank in the evidence file `test-cadence-tier.2027-01-02T12-16.md`, which is tool output | PASS |

---

## CI Cross-check

This epic child runs with `child_ci: integration_only` in fast mode. It has no pull request and no CI run, so each row names the committed local evidence. CI of the integration pull request is pending for this change.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 407c81284600eb4a54760160598e4a6413caf0e2 | final-qc-static-powershell.2027-01-02T15-17.md |
| poshqc / PowerShell QC | pass | 97.35% line; 0 failures | 407c81284600eb4a54760160598e4a6413caf0e2 | final-qc-pester.2027-01-02T15-28.md |
| quality-checks7 / Code Quality & Tests (3.13), step Enforce Python coverage thresholds | pass | 98.04% line, 95.60% branch; 0 failures | 407c81284600eb4a54760160598e4a6413caf0e2 | final-qc-static-python.2027-01-02T15-17.md and final-qc-pytest.2027-01-02T15-28.md |
| drm-harness extension tests | pass | 97.79% line, 95.41% branch; 0 failures | 407c81284600eb4a54760160598e4a6413caf0e2 | final-qc-static-typescript.2027-01-02T15-17.md and final-qc-jest-extension.2027-01-02T15-29.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- R1 and R2 (Minor) and R3 to R6 (Info and Minor) of the code review. None is blocking.
- CI, the Windows jobs, and the integration lane are pending on the integration pull request.
- The generator of the executor is deleted, as the plan requires. The reviewer could not run it again and used an independent one.

### Approved Exceptions
- F2, F3 in part, and F5 of #1381 are outside the scope by the specification.

### Removed/Skipped Tests
**None.** 46 cases have another name.

---

## 9. Summary of Changes

- New file `ux-write-boundary-command-words.ps1` in four copies; the command file shrinks from 499 to 338 lines.
- Name rule and old-form rule in `Test-UxWriteBoundaryCommandSpanOperand`.
- Exact targets beside the records of a counted span, and the function `Get-UxWriteBoundaryCommandHiddenResult`.
- Rule U3 without regard to letter case and trailing dots.
- Refusal of an empty list or object as a list item in the handoff input.
- User guide, brief, help texts, and the specification of #1330.

---

## 10. Compliance Verdict

### Overall Status: PASS

Coverage verdict: PowerShell PASS, Python PASS, TypeScript PASS. No blocking finding.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS Language-specific policies

### Recommendation

**Ready to merge into the integration branch.** The integration pull request evaluates CI.

---

## Appendix A: Test Inventory

The names of the plan inventory were searched in the test sources, and their cases were counted in the JUnit file of the final run.

---

## Appendix B: Toolchain Commands Reference

```bash
# Scope
git -C <worktree> diff --stat 3b19e131cdf37286d28b017483b6023838aff5cf..HEAD
# Evidence locations
PYTHONPATH=<worktree> python3 -B <worktree>/scripts/dev_tools/validate_evidence_locations.py --root <worktree>
# Generator
pwsh -NoProfile -File <worktree>/scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
# Coverage report at the worktree root, which was absent: selection run through the launcher
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <codex-only-ux-install.test.ts> <push-down-bundle-manifest-completeness.test.ts> --coverage
# Probes, in memory; no probed text is run and no receipt is read or written
pwsh -NoProfile -File <scratch>/probe.ps1 -Root <git archive export> -Runtime <claude or codex> -TextFile <json> -OutFile <file>
# Read from executor evidence, not run again: format, analyzer, type checks, the three full suites
```

### Probes

Readers were exported with `git archive`: old (`4e067b323f3284ad7cd7f720ebba74cb9d900e29`), merge base (`3b19e131c`), and head (`407c81284`). The run states were no run, a run with no gate approved in the session root, the same only in the sibling worktree, and four approved gates in both. Each text was read from both working directories.

4000 generated texts, seed 99173, with a generator written by the reviewer. It varies quoting, spans in every part of an option, prefix words, reserved words, redirections, operand order, and texts outside the plain forms.

| Comparison | Result |
|---|---|
| Old refuses, head admits (three states without four approved gates) | 0 |
| Old refuses a receipt-store path, head does not (all states) | 0 |
| Merge base refuses, head admits | 0 in this set; the form of R1 is reproduced in the curated set |
| Control: old refuses, merge base admits | 517 texts, 5 of them with a receipt-store path |
| Claude and Codex at the head | 0 differences |
| Internal-error decisions | 0 |

Spelling comparison: each span was replaced by its body as a quoted literal. 48 of the 4000 texts are refused during a session run, or as a store write, in the literal spelling and not with the same strength in the span spelling. Reading each of them gave these classes, and the old reader gives no stronger result in any of them, apart from the state with four approved gates, which #1386 changed on purpose:

| Class | State |
|---|---|
| `sed` with its in-place option in a text outside the plain forms | F5 of #1381, out of scope (finding R4) |
| A receipt-store path split between literal text and a span | Stated limit of rule M; the text is refused as a hidden target during a session run |
| A command name split by a span in a text outside the plain forms | Stated limit of rule M |
| Options of `touch` that are hidden in a span | Outside AC-2, which names `cp`, `mv`, and `sed` |
| An option file or an option-like operand that only the pattern of the literal form reads as in-place | No write of a protected file |

Curated set, 48 texts: both forms of the issue, with STORE and with a governed path, are refused at the head and not at the merge base. The 14 ordinary texts (commits with a trailer, pull-request bodies, `grep`, `awk`, `sed -n`, `sed -ne`, `sed --expression=`, `cp -S`, `sed -i` on a document) give no output with any reader in any state.

Handoff fuzz, 6000 JSON values in five places of the input: at the merge base 612 accepted inputs end with an exception in the renderer. At the head 0 do, no input without an empty list item is refused for that reason, and the number of rendered inputs is equal.

---

**Audit Completed By:** feature-review
**Audit Date:** 2027-01-02
**Policy Version:** Current (as of audit date)
