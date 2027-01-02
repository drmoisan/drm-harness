# Policy Compliance Audit: Hook reader joins lines after an escaped backslash (Issue #1367)

---

**Audit Date:** 2027-01-02
**Audit Type:** Full audit, second review (after remediation cycle 1)
**Code Under Test:** merge base `633d0cbb45a65eacdcf48aa5bffe05cdf7284954` of `origin/main` and reviewed head `b6cb41d20859d4bd0749522a7ebc82b34fc0488b` (pull request #1374); 106 changed files.

**Coverage Metrics by Language:**

The PowerShell figures come from the full run of the executor on the same code. The reviewer recomputed the repository total and the per-file figures from `artifacts/pester/powershell-coverage.xml`, and the test counts from `artifacts/pester/pester-junit.xml`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| PowerShell | 14 production copies of 4 files; 8 test files | 39627 tests | 39614 pass, 0 fail, 13 skipped | 97.32% lines | 97.25% lines | 100.00% lines (119 of 119 changed executable lines) |

TypeScript, Python, C#, and Bash have no changed files. The remaining files are Markdown and JSON in the feature folder.

- PowerShell baseline coverage artifact: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md`
- PowerShell post-change coverage artifact: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/coverage-delta.2027-01-02T08-31.md` and `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/pester-full.2027-01-02T08-31.md`
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch no longer changes the command reader. It adds four gate rules (G1 to G4) that only add denials: one merge per text (G1), no unreadable merge (G2), each direct merge, pull, and push to main evaluated (G3), and one pull request command per text (G4). The defect in the title of issue #1367 stays open.

- No text changes from denied to allowed. The code supports this by its structure, the recorded comparison reports 0 cases, and the independent probes of this review report 0 cases.
- The blocking findings F1 and F2 of the first review are closed.
- There is no blocking finding. Two documentation points and two information points are recorded in the code review.
- CI passed at the reviewed head. AC-18 and AC-20 are met at that head and stay unchecked until the final head is confirmed.

**Policy documents evaluated:**
- PASS `.claude/rules/general-code-change.md`
- PASS `.claude/rules/general-unit-test.md`
- PASS `.claude/rules/quality-tiers.md`
- PASS `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- PASS `.claude/rules/powershell.md`
- N/A Python, TypeScript, and C#: no changed files

**Temporary artifacts cleanup:**
- PASS No temporary script is committed on the branch.

---

## Rejected Scope Narrowing

None. The caller asked for the full branch review and for a result on seven points. It asked that static checks are read from evidence and not repeated, which is the contract of the workflow.

## Evidence Location Compliance

PASS. The branch diff lists no path under `artifacts/`. `validate_evidence_locations.py --root` on the worktree exited 0.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Independence** | PASS | Each row decides one text with its own mocks. |
| **Isolation** | PASS | Separate suites for each gate and runtime. |
| **Fast Execution** | PASS | In-memory functions only; full suite 373 seconds. |
| **Determinism** | PASS | No clock, random value, or live state. |
| **Readability & Maintainability** | PASS | Case tables with row identifiers. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| **Baseline Coverage Documented** | PASS | CI run on the merge base. |
| **No Coverage Regression** | PASS | No changed executable line is uncovered, and no measured copy is below its baseline. |
| **Changed Files Meet Thresholds** | PASS | Lowest measured copy: 93.15% lines. |
| **New Code Coverage** | PASS | No new production file; 119 of 119 changed lines covered. |
| **Comprehensive Coverage** | PASS | The push cases of F1 are covered in both runtimes (DP-01). |
| **Positive Flows** | PASS | MM-08, DM-02, DP-02, PA-02. |
| **Negative Flows** | PASS | MM-01 to MM-07, MM-10, DM-01, DP-01, DP-04, PA-01, PA-03, PA-04. |
| **Edge Cases** | PASS | Runs before LF and CRLF, wrappers, heredocs, open quotes, and variable command words. |
| **Error Handling** | PASS | Unreadable targets and unreadable text. |
| **Concurrency** | N/A | No concurrent code. |
| **State Transitions** | N/A | Pure decisions. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.32% lines -> Post-change: 97.25% lines. Change: -0.07% lines. New/changed-code coverage: 100.00% (119 of 119 changed executable lines). Disposition: PASS. Evidence: `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/baseline/ci-baseline.pester.2027-01-02T06-46.md`, `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/coverage-delta.2027-01-02T08-31.md`, and `.dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/evidence/qa-gates/pester-full.2027-01-02T08-31.md`

The baseline is a CI figure and the second figure is local. The reviewer also compared CI with CI: the run for the reviewed head (53273203759) reports 97.33% lines for the repository (55429 covered, 1522 missed), against 97.32% in the baseline run. In that run each changed file has the figure of section 5, and all 119 changed executable lines are covered.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| **Clear Failure Messages** | PASS | Assertions carry the observed reason. |
| **Arrange-Act-Assert Pattern** | PASS | The new suites keep this order. |
| **Document Intent** | PASS | Each suite has a header that names its rows and rule. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| **Avoid External Dependencies** | PASS | No governed command, git, or network call is started. |
| **Use Mocks/Stubs** | PASS | Only read seams are mocked; a probe row confirms interception. |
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
| **Clarify the objective** | PASS | `issue.md` and `spec.md` version 1.0. |
| **Read existing change plans** | PASS | The history table of the spec names each earlier attempt and its stop record. |
| **Document the plan** | PASS | `remediation-plan.2027-01-02T07-05.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| **Simplicity first** | PASS | Each rule is one text function, called at one place for each decision path. |
| **Reusability** | PASS | One command helper and one direct helper serve both runtimes. |
| **Extensibility** | PASS | No signature is changed. |
| **Separation of concerns** | PASS | The new functions have no input or output of their own. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| **Cohesive modules** | PASS | Each rule is in the file that owns the decision. |
| **At or below the 800-line hard limit** | PASS | Largest covered file: 692 lines (direct helper). `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | PASS | No change in the exposed functions of a module. |
| **No circular dependencies** | PASS | No new import. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| **Descriptive names** | PASS | Approved verbs. |
| **Docs/docstrings** | PASS | Each new function has help that states its rule. |
| **Comment why, not what** | PASS | Comments give the reason for the order of the checks. No comment claims a corrected reader. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| **1. Formatting** | PASS | `powershell-static.2027-01-02T08-21.md`: no difference in the repository run and in the direct run on 24 files, which covers the files below dot folders. |
| **2. Linting** | PASS | The same artifact: 0 findings in both runs. |
| **3. Type checking** | N/A | PowerShell has no type checker. |
| **4. Testing** | PASS | Full suite, 0 failures; contract tests, 45 passed. |
| **Full toolchain loop** | PASS | One clean pass, recorded in `evidence/qa-gates/`. |
| **Explicit reporting** | PASS | The four records that relied on the unreached direct leg carry a correction note. |

The commits after the full run (`a4439d5fa` and `b6cb41d20`) change only files in the feature folder.

### 2.6 Correctness, Summary, and Documents

| Requirement | Status | Evidence |
|---|---|---|
| **No text changes from denied to allowed** | PASS | Code structure, the recorded comparison, and the probes in Appendix B. |
| **A single plain merge in its own command stays admitted** | PASS | MM-08 `plain`, MM-10, and probes in both runtimes. |
| **Settings and policy files are unchanged** | PASS | No such path in the branch diff. |
| **Design choices explained** | PASS | `spec.md`, Decision and History. |
| **Update supporting documents** | PASS | `spec.md`, `issue.md`, and the follow-up text state that the defect stays open. `user-story.md` still describes the earlier goal; recorded as a non-blocking finding. |

### 2.7 Repository-Specific Review Rules

| Requirement | Status | Evidence |
|---|---|---|
| **Mirror parity** | PASS | Equal SHA-256 values for each bundle copy, and one hash for each shared helper in four directories. |
| **modified-workflow-needs-green-run** | N/A | No workflow, action, or benchmark path changed. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` does not exist at the head. |
| **Coverage exclusions** | PASS | No exclusion entry and no push-down manifest hash changed. |
| **Process-reduction ledger** | PASS | No gate, evidence, or review requirement is reduced, so no entry is due. |
| **Tier classification** | PASS | No project is added. |
| **Requirement test inventory** | PASS | 32 rows. Every named test exists and asserts its requirement; the `NO-TEST:` reasons hold. |
| **Suppressions** | PASS | None added. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| **Formatter and analyzer** | PASS | 0 drift, 0 findings, with direct checks below dot folders. |
| **Hook bootstrap** | PASS | The dot-source pattern is unchanged. |
| **Error handling** | PASS | The repeated direct evaluation stays inside the existing `try` block, so an error denies. |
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
| `enforce-epic-merge-gate-command.ps1`, Claude and Codex | 100.00% | 34 each, all covered | PASS |
| `enforce-epic-merge-gate-direct.ps1`, Claude and Codex | 100.00% | 14 each, all covered | PASS |
| `enforce-epic-merge-gate.ps1`, Claude | 100.00% (baseline 98.68%) | 6, all covered | PASS |
| `enforce-epic-merge-gate.ps1`, Codex | 99.48% (baseline 99.48%) | 1, covered | PASS |
| `enforce-pr-author-skill.ps1`, Claude | 93.15% (baseline 91.23%) | 16, all covered | PASS |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|---|---|---|
| Pester, full | 39614 passed, 0 failed, 13 skipped | PASS |
| pytest contract tests | 45 passed, 0 failed | PASS |
| Denial rows against the gate files of main | 230 expected failures of 448 rows | PASS |

The reviewer read these results from the existing artifacts and did not run a suite.

---

## 7. Code Quality Checks

| Check | Command | Result | Status |
|---|---|---|---|
| PowerShell format | executor evidence, `powershell-static.2027-01-02T08-21.md` | no difference | PASS |
| PowerShell analyzer | executor evidence, same file | 0 findings | PASS |
| Evidence locations | `validate_evidence_locations.py --root` | exit 0 | PASS |
| Copies and files of AC-40 | SHA-256 and git object comparison by the reviewer | equal | PASS |

---

## CI Cross-check

Local claims for comparison with CI. When the reviewer read the checks for this head, all of them had passed, including `CI Required Gate`; run 53273203759 concluded with success.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| poshqc / PowerShell QC static | pass | 0 findings | b6cb41d20859d4bd0749522a7ebc82b34fc0488b | powershell-static.2027-01-02T08-21.md |
| poshqc / PowerShell QC | pass | 97.25% line, 0 failed | b6cb41d20859d4bd0749522a7ebc82b34fc0488b | pester-full.2027-01-02T08-31.md and the raw coverage report |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failed | b6cb41d20859d4bd0749522a7ebc82b34fc0488b | pester-full.2027-01-02T08-31.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 45 contract tests passed | b6cb41d20859d4bd0749522a7ebc82b34fc0488b | pytest-contracts.2027-01-02T08-32.md |

---

## 8. Gaps and Exceptions

### Identified Gaps
- The defect of the issue title stays open by decision. `spec.md` lists the texts that the gates still admit because of it.
- The evidence conditions of the review guard for a checkpoint with `review_mode` were not varied in the probes. MM-09 and the unchanged review suites cover that order.
- The Bash hook denied one reviewer command because of a `cd` prefix before `head`. The command was then run with absolute paths, as the hook text instructs.

### Approved Exceptions
**None.**

### Removed/Skipped Tests
The two test files of the corrected reader and nine dependent rows were added and removed on this branch. No test of main was removed. Six rows of the review guard cases expect a G1 denial instead of an allow, under the exception in `spec.md`.

---

## 9. Summary of Changes

Two helper files, two merge gates, and the pull request author gate, with their copies; six new test files and two changed test files of main. The command reader is unchanged.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No blocking finding. PowerShell coverage verdict: PASS. CI passed at the reviewed head.

### Policy-by-Policy Summary

- PASS General code change policy
- PASS General unit test policy
- PASS PowerShell policy

### Recommendation

**Ready to merge. CI must also pass at the final head if later commits are pushed.**

---

## Appendix A: Test Inventory

- `tests/scripts/claude-hooks/`: `enforce-epic-merge-gate.MultipleMerge` (131 tests), `enforce-epic-merge-gate-direct.MainPush` (60), `enforce-epic-merge-gate-direct.MultipleTarget` (42, both runtimes), `enforce-pr-author-skill.MultipleCommand` (26), and the changed `enforce-epic-merge-gate.ReviewGuard` (389)
- `tests/scripts/codex-hooks/`: `enforce-epic-merge-gate-multiple-merge` (129) and `enforce-epic-merge-gate-direct-main-push` (60)

---

## Appendix B: Toolchain Commands Reference

Decision probes of this review. Decision functions only, in memory, with an empty `PATH`, one process at a time; no governed command was started. The sides were the files of the merge base and of the head. The reviewer compared the SHA-256 values of the gate copies and of the reader on both sides with git before the run. BS is a backslash and LF is a line feed.

**Check of the recorded comparison.** The harness dot-sources each gate and replaces its read functions in the same scope. Each process starts with controls and stops when one fails. The stored control files show, for each session root, runtime, and side, that the worktree listing was called, that a push to main and a merge in `/int` are denied by the leg and by the full gate with the prefix of the leg (stages X and O), and that a merge in `/plain` is admitted. In the pair set, main denies 10049 of 25461 texts with a stage of the leg (S, T, or X). The leg is therefore reached on both sides.

**State of the independent probes.** A session with and without evidence for pull request 99, and a fast-mode epic in `/int` in which one merge is admissible, so that the leg also admits. The recorded comparison did not hold such an admissible merge and did not mix the two command families. Eight controls passed in every process, on both sides.

| Set | Texts for each runtime | Denied to allowed, Claude | Denied to allowed, Codex |
|---|---|---|---|
| Mixed texts, seed 9001 | 1500 | 0 (162 new denials) | 0 (137 new denials) |
| Mixed texts, seed 9002 | 6000 | 0 (620 new denials) | 0 (537 new denials) |
| Mixed texts, seed 9003 | 6000 | 0 (577 new denials) | 0 (492 new denials) |
| Named texts, four session states | 52 | 0 | 0 |
| Author gate, seed 1374 | 4000 | 0 (545 new denials) | n/a |

Each seeded text joins one to four commands out of 28 with 24 separators and 31 wrappers, among them `if`, `for`, `!`, `xargs`, substitutions, heredocs, and ANSI-C quotes, and some texts hold one inserted quote, backslash, or break.

| # | Text | Merge base | Head |
|---|---|---|---|
| 1 | `git -C /int push origin topic` BS BS LF `--mirror` LF `if true; then git -C /int merge --no-ff` with an id `; fi` | deny, stage X | deny, stage X |
| 2 | The `if` block of text 1 alone | allow | allow |
| 3 | Text 1 with a plain break in place of the run | allow | allow |
| 4 | `gh pr merge 99 --merge` with evidence | allow | allow |
| 5 | `gh pr merge 99 --merge` without evidence | deny | deny |
| 6 | `gh pr merge 12 --merge` | deny | deny |
| 7 | The admissible fast-mode merge alone | allow | allow |
| 8 | A merge in `/plain`, then the admissible fast-mode merge | allow | deny, stage S |
| 9 | Text 8, then `gh pr merge 12 --merge` | deny | deny |
| 10 | `echo a # it's`, with merge evidence, session on main | allow | deny, G2 |
| 11 | `echo a # it's`, without merge evidence | deny | deny |
| 12 | A merge of 12 followed by 60000 to 90000 characters that stress the new expressions | deny | deny, with no disproportionate run time |
| 13 | A merge of 12 beside a payload that raises an error only in the added readings | deny | deny |

Claude and Codex gave the same results for these rows.
