# Policy Compliance Audit: Hook reader joins lines after an escaped backslash (Issue #1367)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full audit, initial review
**Code Under Test:** merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec` of `origin/main` and reviewed head `754c5895e03da1f5942972e0adb4bee6009c1387` (pull request #1374); 73 changed files.

**Coverage Metrics by Language:**

The PowerShell figures come from the full run of the executor. The reviewer recomputed the repository total and the per-file figures from `artifacts/pester/powershell-coverage.xml`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 18 production copies of 5 files; 8 test files | 41971 tests | 41948 pass, 0 fail, 19 skipped | 97.30% lines | 97.24% lines | 100.00% lines (131 of 131 changed executable lines) |

TypeScript, Python, C#, and Bash have no changed files. The remaining files are Markdown and JSON in the feature folder.

- PowerShell baseline coverage artifact: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md` and `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/changed-file-coverage.2027-01-01T22-25.md`
- PowerShell post-change coverage artifact: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/coverage-delta.2027-01-02T00-54.md` and `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/main-sync-check.2027-01-02T01-23.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch corrects the shared command reader, so that an even run of backslashes before LF ends the command. It adds four gate rules (G1 to G4) for texts with more than one governed command.

Format, analyzer, tests, coverage, and mirrors pass. Two blocking findings remain:

- **F1:** a push to main from a fast-mode epic worktree is denied today and is admitted after the change, when a merge or pull follows on the line after an even run. Both runtimes are affected.
- **F2:** the recorded comparison did not detect F1, because the direct leg never applied in its harness. The evidence for AC-21 does not hold for that leg.

**Policy documents evaluated:**
- FAIL `.claude/rules/general-code-change.md` (an invariant of the specification is violated, F1)
- PARTIAL `.claude/rules/general-unit-test.md` (missing scenario, F1)
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller requested the full skill contract for the whole branch.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` on the worktree exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row builds its own text and mocks. |
| **Isolation** | PASS | Separate suites for the reader, the consumers, each gate, and each runtime. |
| **Fast Execution** | PASS | In-memory functions only. |
| **Determinism** | PASS | No clock, random value, or live state. |
| **Readability & Maintainability** | PASS | Case tables with requirement identifiers. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run at 245f8a0f1. |
| **No Coverage Regression** | PASS | No changed executable line is uncovered. |
| **Changed Files Meet Thresholds** | PASS | Lowest measured copy: 93.15% lines. |
| **New Code Coverage** | PASS | No new production file; 131 of 131 changed lines covered. |
| **Comprehensive Coverage** | PARTIAL | No test has a push to main before a merge or pull (F1). |
| **Positive Flows** | PASS | Single merges and the listed texts stay admitted. |
| **Negative Flows** | PARTIAL | Each listed G1 to G4 text is denied. The F1 text is not listed. |
| **Edge Cases** | PASS | Runs of one to four, CRLF, mixed breaks, quotes, comments, and heredocs. |
| **Error Handling** | PASS | Unbalanced text and unreadable targets. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | N/A | Pure decisions. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.30% lines -> Post-change: 97.24% lines. Change: -0.06% lines. New/changed-code coverage: 100.00% (131 of 131 changed executable lines). Disposition: PASS. Evidence: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/ci-baseline.pester.2027-01-01T20-10.md`, `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/coverage-delta.2027-01-02T00-54.md`, and `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/main-sync-check.2027-01-02T01-23.md`

The baseline is a CI figure and the second figure is local. The comparison between two CI runs is pending (AC-18).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Case names carry the identifier and the text form. |
| **Arrange-Act-Assert Pattern** | PASS | The new suites keep this order. |
| **Document Intent** | PASS | Each suite has a header. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No governed command, git, or network call is started. |
| **Use Mocks/Stubs** | PASS | Seams are mocked after dot-sourcing. |
| **Environment Stability** | PASS | No temporary file; recorded leak scan: 0 failures. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| **Pre-submission Review** | PASS | This document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| **Clarify the objective** | PASS | `issue.md` and `spec.md` version 0.4. |
| **Read existing change plans** | PASS | The plan records the earlier plan and the two safety stops. |
| **Document the plan** | PASS | `plan.2027-01-01T17-01.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | The older join is kept for the texts that the new rule does not cover. |
| **Reusability** | PASS | One reader and one command helper serve both runtimes. |
| **Extensibility** | PASS | No public signature is broken. |
| **Separation of concerns** | PASS | Text functions stay free of input and output. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Each rule is in the file that owns the decision. |
| **At or below the 800-line hard limit** | PASS | Largest covered file: 693 lines (direct helper). `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No change in the exposed functions of a module. |
| **No circular dependencies** | PASS | No new import. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs. |
| **Docs/docstrings** | PASS | The reader help states R1 to R3. |
| **Comment why, not what** | PASS | Comments give reasons. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `powershell-static.2027-01-02T00-45.md`. The reviewer ran `Invoke-Formatter` directly on the 17 changed files outside the bundle: no difference. |
| **2. Linting** | PASS | The reviewer ran `Invoke-ScriptAnalyzer` directly on the same 17 files: 0 findings. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full suite, 0 failures; contract tests, 51 passed. |
| **Full toolchain loop** | PASS | Recorded in `evidence/qa-gates/`. |
| **Explicit reporting** | PARTIAL | `decision-comparison.2027-01-01T23-55.md` reports decisions of the direct leg that the harness did not test (F2). |

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **No command denied today for a correct reason becomes allowed** | FAIL | F1. Probes 1 to 7 in Appendix B. |
| **A single plain merge in its own command stays admitted** | PASS | MM-08 rows in both runtimes. |
| **Settings and policy files are unchanged** | PASS | Empty diff for settings, rules, skills, and config. |
| **Design choices explained** | PASS | `spec.md`. |
| **Update supporting documents** | PARTIAL | The follow-up list of `spec.md` says that the push case is not made worse. That holds for a push after a merge and not for a push before it (F1). |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Equal hashes of the reader, command helper, and direct helper in four directories, and of each gate and its bundle copy. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Tier classification** | PASS | No project is added. |
| **Requirement test inventory** | FAIL | R-024: the cited record does not prove the requirement for the direct leg (F2). The other 43 rows hold. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings, with direct checks below dot folders. |
| **Hook bootstrap** | PASS | The dot-source pattern is unchanged. |
| **Process calls** | PASS | No new process call. |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **PowerShell: Pester, `.Tests.ps1`** | PASS | `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`. |

---

## 5. Test Coverage Detail

| Unit | Line coverage | Changed executable lines | Status |
|---|---|---|---|
| `hook-command-payload.ps1`, Claude and Codex | 100.00% | 8 each, all covered | PASS |
| `enforce-epic-merge-gate-command.ps1`, Claude and Codex | 100.00% | 34 each, all covered | PASS |
| `enforce-epic-merge-gate-direct.ps1`, Claude and Codex | 100.00% | 12 each, all covered | PASS |
| `enforce-epic-merge-gate.ps1`, Claude | 100.00% (baseline 98.68%) | 6, all covered | PASS |
| `enforce-epic-merge-gate.ps1`, Codex | 99.48% (baseline 99.48%) | 1, covered | PASS |
| `enforce-pr-author-skill.ps1`, Claude | 93.15% (baseline 91.23%) | 16, all covered | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 41948 passed, 0 failed, 19 skipped | PASS |
| pytest contract tests | 51 passed, 0 failed | PASS |

The reviewer read these results from the existing artifacts and did not run a suite.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format | `Invoke-Formatter` on 17 files | no difference | PASS |
| PowerShell analyzer | `Invoke-ScriptAnalyzer` on 17 files | 0 findings | PASS |
| Evidence locations | `validate_evidence_locations.py --root` | exit 0 | PASS |
| Mirrors | SHA-256 comparison | equal | PASS |

---

## CI Cross-check

Local claims for comparison with CI. When the reviewer read the checks, none had failed and the PowerShell shards and the Linux hook suites were still running.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | 754c5895e03da1f5942972e0adb4bee6009c1387 | powershell-static.2027-01-02T00-45.md and reviewer direct checks |
| poshqc / PowerShell QC | pass | 97.24% line, 0 failed | 754c5895e03da1f5942972e0adb4bee6009c1387 | main-sync-check.2027-01-02T01-23.md and the raw coverage report |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | 754c5895e03da1f5942972e0adb4bee6009c1387 | main-sync-check.2027-01-02T01-23.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 51 contract tests passed | 754c5895e03da1f5942972e0adb4bee6009c1387 | pytest-contracts.2027-01-02T00-54.md and main-sync-check.2027-01-02T01-23.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1 and F2, described in the code review and the remediation inputs.
- The push in F1 was not executed. That both commands run was checked with `echo` in dash and bash: an even run at the end of a comment does not join the next line.
- Not probed: the preimplementation gate with checkpoint state, the removal gates with an authorizing record, and `validate-bash.ps1`.
- The Bash hook denied one reviewer command because of its `cd` prefix before `grep`. The search was then run with absolute paths, as the hook text instructs.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
**None.** Rows of the review guard suite changed their expected value because G2 denies them.

---

## 9. Summary of Changes

One reader function, two helper files, two merge gates, and the pull request author gate, with their copies; six new test files and two changed test files.

---

## 10. Compliance Verdict

### Overall Status: NOT COMPLIANT

F1 and F2 are blocking. PowerShell coverage verdict: PASS.

### Policy-by-Policy Summary

- FAIL General code change policy (F1)
- PARTIAL General unit test policy (missing scenario)
- PASS PowerShell policy

### Recommendation

**Do not merge. Correct F1 and F2 in one remediation cycle, then review again.**

---

## Appendix A: Test Inventory

- `tests/scripts/claude-hooks/`: `hook-command-payload.LineContinuation` (2824 tests), `hook-command-consumers.Issue1367` (77), `enforce-epic-merge-gate.MultipleMerge` (130), `enforce-epic-merge-gate-direct.MultipleTarget` (50), `enforce-pr-author-skill.MultipleCommand` (33), and the changed `enforce-epic-merge-gate.ReviewGuard` (389)
- `tests/scripts/codex-hooks/`: `enforce-epic-merge-gate-multiple-merge` (128)

---

## Appendix B: Toolchain Commands Reference

Decision probes. The reviewer called the unmodified gate functions of the merge base and of the head in memory, with mocked worktree and checkpoint state. No governed command was started. `/int` is a fast-mode epic integration worktree and `/plain` is a feature worktree. BS is a backslash and LF is a line feed. Claude and Codex gave the same results.

| # | Text | Merge base | Head |
|---|---|---|---|
| 1 | `git -C /int push origin HEAD:main # note BS BS LF git -C /plain merge x` | deny | **allow** |
| 2 | Same, with `git -C /plain pull` as the second command | deny | **allow** |
| 3 | Same as 1, with a second merge whose target cannot be read | deny | **allow** |
| 4 | Same as 1, with `push --all` | deny | **allow** |
| 5 | Same as 1, with the run after the value of `-o x` instead of a comment | deny | **allow** |
| 6 | Same as 1, with the run after the redirection target `2> log` | deny | **allow** |
| 7 | Same as 1, with a blank before the run | deny | **allow** |
| 8 | `git -C /int push origin HEAD:main` alone | deny | deny |
| 9 | `git -C /int merge --no-ff` with a commit id, alone | deny | deny |
| 10 | Same as 1, with CRLF | deny | deny |
| 11 | Same as 1, with a plain line break and no backslash | allow | allow |
| 12 | `git -C /plain merge x; git -C /int push origin HEAD:main` | allow | allow |

Wider sets, for each runtime:

| Set | Result |
|---|---|
| Pairs of commands with five separators, all gates | 30 texts change from deny to allow, all in the direct leg and all a push to main before a merge or pull; 0 in every other gate |
| 4000 seeded texts for the direct leg (seed 1367) | 15 change from deny to allow; each contains a push |
| Continuations inside 24 wrapper and quoting forms | 0 lost denials |
| The same pairs and seeded texts against a scratch copy with the correction proposed for F1 | Pairs: 0 lost. Seeded: 2, both correct, because the pushed reference is not `main` in them |
