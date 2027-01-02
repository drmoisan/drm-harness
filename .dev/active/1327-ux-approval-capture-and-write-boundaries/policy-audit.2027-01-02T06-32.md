# Policy Compliance Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `001d7bb0371e4b92d55ec16807b663372ce3a700` of `origin/epic/ux-gated-workflow-integration` and reviewed head `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09`; the diff between them lists the changed files (305 files in total; 103 files outside `.dev/`, 20,778 insertions, 24 deletions). This is the fifth review, after remediation cycle 4 (commits `84bf5c1f2..1788f0cfa`, after the merge `d5a3b752a` of the integration branch); the previous review sets carry the stamps `2027-01-01T18-12`, `2027-01-01T19-09`, `2027-01-01T21-39`, and `2027-01-02T00-30`.

Evidence file names below are relative to `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, in `baseline/`, `qa-gates/`, `regression-testing/`, `remediation-baseline/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 76 files (bundle copies and tests included) | 43379 tests (final QA pass on the tree of `1fa1f5665`) | ✅ 43360 pass, 0 fail, 19 skipped | 97.18% lines (53978 of 55543) | 97.30% lines (58452 of 60073) | 86.08% lines (lowest new file); parser, scan, and structure twins 100.00% (233 of 233, 148 of 148, 175 of 175) |
| Python | 2 files | 17969 tests | ✅ 17962 pass, 0 fail, 7 skipped | 96.74% lines, 92.88% branches | 96.77% lines, 92.94% branches | 98.23% lines, 88.89% branches (the one changed production file) |
| TypeScript | 2 files | 7921 tests | ✅ 7920 pass, 0 fail, 1 skipped | 97.78% lines, 95.39% branches | 97.78% lines, 95.41% branches | 98.10% lines, 93.94% branches (the one changed production file) |
| JSON, TOML, YAML | 13 files | N/A | ✅ parsed by the registration, parity, and manifest tests | N/A (configuration files) | N/A (configuration files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T10-21.md`
- PowerShell post-change coverage artifact: `qa-gates/pester-final.2027-01-02T06-09.md` and `artifacts/pester/powershell-coverage.xml` of that full run (parsed in this review)
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T10-21.md`
- Python post-change coverage artifact: `qa-gates/pytest-final.2027-01-02T06-12.md` and `artifacts/python/lcov.info` of that full run (parsed in this review)
- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T10-21.md`
- TypeScript post-change coverage artifact: `qa-gates/jest-extension-final.2027-01-02T06-12.md` and `extensions/drm-harness/coverage/lcov.info` (written by the selection run of the first review; per-file figures only)
- Per-language comparison summary: section 1.2.1 of this audit and `qa-gates/final-qc-comparison.2027-01-02T06-13.md`

---

## Executive Summary

Remediation cycle 4 replaced the construct-by-construct reading of Bash text with a plain-forms design. A new pure file, `ux-write-boundary-command-structure.ps1`, decides whether every character of a command text belongs to a short list of plain forms. A plain text is read exactly, as before. Every other text returns no target, and its records come from a quote-blind read (rule Q) in which each modelled write word at a command position and each output operator gives an unresolvable record. The entry hooks resolve the operands and words of such a text against the receipt store (rule S).

The three blocking findings of the fourth review are closed. Every text of F16, F17, and F18, and of the optional F19 and F20, is outside the plain forms and returns an unresolvable record for its write command; the receipt-store texts keep the store path as an operand. This review probed the reader in memory with 598 command texts of its own (Appendix B). In 500 texts in which Bash runs a modelled write command in a form the design covers, the reader returned a target or an unresolvable record in every case. No text that returned a target or a record at the pre-cycle commit `4aebeeedf` returns no record at the head, apart from one non-ordinary form (F23).

Two new non-blocking findings are recorded:

- F22: the quote-blind read denies, while a run is active, read-only commands that stand in a text outside the plain forms and hold a quoted write word at a blind command position or an output operator such as `2>/dev/null`. The executor measured 39 of 4546 read commands as newly refused. The direction is fail closed, and the coordinator's design direction accepts it.
- F23: a message heredoc, the one substitution that the plain forms admit, is written as a literal word. As the operand or the command word of a modelled write command (`rm "$(cat <<'EOF' ... )"`), the reader returns an exact target with a placeholder path, so the call is not denied. The pre-cycle reader returned an unresolvable record. The form is not ordinary command text.

The toolchain, coverage, file-size, evidence-location, mirror, and generation policies are met. The overall status is compliant, with the recorded observations.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file in the diff against the merge base

**Review method:** the scope is the full diff against the merge base. Outside the feature folder, cycle 4 changed 30 files: the new structure file in four locations, the parser file and the entry hook in four locations each, both `core.json` manifests, the four brief copies, and eleven test files. The structure file and the parser file were read in full, with the Bash path of the entry hook, the decision function of the policy file, the cycle 4 plan sections on rules Q and S, the moved rows, and the Requirement Test Inventory. Findings and verdicts of the earlier reviews for unchanged files were carried forward after confirming from `git diff 4aebeeedf..HEAD --stat` that the scan file, the policy file, and both shared scanner files are unchanged. The Pester coverage and JUnit files of the final run and both lcov files were parsed directly. The executor's report was not used as evidence.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the validated review of stamp `2027-01-02T00-30` in the same folder.

**Assumptions:** the review artifact set uses the stamp `2027-01-02T06-32`, read from the host clock with `date -u`. The integration branch has advanced to `f50eb1206` since the merge base `001d7bb03`; the audit uses the merge base, as `artifacts/pr_context.summary.txt` (generated 2027-01-02 06:18 UTC for this head) states. The attempt count of the remediation loop was not used in any severity judgment.

## Rejected Scope Narrowing

None. The caller supplied the base, the head, the run context, and working rules, stated that scope determination belongs to this review, and asked that no test suite be run. Coverage artifacts of the full final run exist for PowerShell and Python, and the full-run record and the per-file lcov file exist for TypeScript, so no re-run was needed. The review covers the full diff against the merge base.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>`, run from the worktree root, exited 0. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

## Process Deviations Recorded for Owner Review

Source: `other/orchestrator-deviations.2027-01-01T20-59.md` and the cycle 4 records. None of these was approved by the coordinator or the owner. They are carried forward unchanged.

| Id | Deviation | Effect on branch content or evidence | Disposition in this review |
|---|---|---|---|
| DEV-1 | First execution run: the Phase 1 gate unit stage was started through a wrapper script after the preimplementation gate refused the direct command | None on the reviewed head. The full suites were run through the launcher in the final QA pass on the tree of `1fa1f5665` | Non-blocking; for owner review |
| DEV-2 | First execution run: two commit subjects were re-issued without test-tool words after a refusal | None. The committed content is the same | Non-blocking; for owner review |
| DEV-3 | Cycle 2: the executor delivered a second report in which a matched word of two quoted refusal codes was respelled after the stop hook refused the first report | None on the branch content | Non-blocking; for owner review |
| Cycle 4 note | `qa-gates/pester-final.2027-01-02T06-09.md` records that a first start of the full run through a script under SCRATCH was refused (`TEST_EXECUTION_POLICY_BLOCKED: hidden wrapper suite launch`); the script was deleted and the launcher was called directly, the form the refusal names | None. The recorded run is the direct launcher run | Non-blocking. The second call is the documented form; the first call is a wrapper start of a suite, which the test-execution policy does not allow, and is listed for the owner |
| Design direction | `other/cycle-4-design-direction.2027-01-02T03-04.md`: a coordinator decision, not an owner directive, replaced the modelled reading with the plain-forms design and allowed existing rows to move from an exact target to an unresolvable record | 28 stated rows and 682 generated rows moved, as the plan lists; one row moved from no output to a denial during a run (`touch` in a quoted substitution on an ungoverned path) | Non-blocking; the reading of AC-35 that the check-off rests on is listed for owner confirmation in the feature audit |
| CD-1, CD-2 | Coordinator decisions of `spec.md` | Unchanged | For the owner; not approved |

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | The new suites call pure functions with in-memory texts; the case helper defines functions only |
| Isolation | ✅ PASS | Each row exercises one plain form, one excluded fragment, or one stated result |
| Fast execution | ✅ PASS | Full Pester run 675 s over four workers for 43379 tests; the generated rows are built in memory |
| Determinism | ✅ PASS | No clock, file, environment, or process in the new cases; three cases mock the structure reader, the lexical pass, and the scanner |
| Readability | ✅ PASS | Row ids are `<wrapper>.<command>.<path>`; stated rows carry a form label |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/`; `remediation-baseline/baseline-citation.2027-01-02T04-43.md` for the cycle |
| No regression on changed lines | ✅ PASS | Parser twins 223 of 223 before the cycle and 233 of 233 after; entry hooks 95.12% to 95.86% and 92.97% to 94.00% (`qa-gates/coverage-delta.2027-01-02T05-54.md`, confirmed from the coverage file) |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 94.00% among the cycle files (`.codex/hooks/enforce-ux-write-boundary.ps1`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line | ✅ PASS | Structure twins 175 of 175; lowest new file of the branch `.codex/hooks/record-ux-approval.ps1`, 86.08% (68 of 79); PowerShell has no branch gate |
| Repo-wide thresholds | ✅ PASS | PowerShell 97.30% line; Python 96.77% line and 92.94% branch; TypeScript 97.78% line and 95.41% branch, all from the full final run |
| Coverage exclusions | ✅ PASS | No coverage configuration file is in the diff; no `vendored-coverage-exemptions.json` and no `.push-down-manifest.json` change |
| Every-file comparison | ✅ PASS | `qa-gates/final-qc-comparison.2027-01-02T06-13.md`: 568 files in both coverage files, none lower. The 19 files below 85% in the coverage file are not in the branch diff |
| Fail-before evidence of the cycle | ✅ PASS | `regression-testing/fail-before.P1-T1.2027-01-02T05-16.md`, `fail-before.P1-T2.2027-01-02T05-17.md`, and `fail-before.P1-T3.2027-01-02T05-17.md`; the suites that hold those cases report 0 failures in the final run |
| Scenario completeness | ⚠️ Noted (non-blocking) | The plain wrapper list holds a message heredoc only as an argument of `git commit`, not as the operand or the command word of a modelled write command (F23). The read-only rows after an excluded fragment use commands without a quoted write word and without an output operator (F22) |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.30% lines. Change: +0.12 points (97.1824% to 97.3016%). New/changed-code coverage: 86.08% to 100.00% lines over the new files; parser twins 100.00% (233 of 233); scan twins 100.00% (148 of 148); structure twins 100.00% (175 of 175); entry hooks 95.86% and 94.00%. Disposition: PASS. Evidence: `qa-gates/pester-final.2027-01-02T06-09.md`, confirmed from `artifacts/pester/powershell-coverage.xml` (58452 of 60073 lines over 575 files).
- Python: Baseline: 96.74% lines, 92.88% branches -> Post-change: 96.77% lines, 92.94% branches. Change: +0.03 and +0.07 points. New/changed-code coverage: 98.23% lines (111 of 113), 88.89% branches (16 of 18) for the changed file, confirmed from `artifacts/python/lcov.info` (18504 of 19122 lines, 6534 of 7030 branches). Disposition: PASS. Evidence: `qa-gates/pytest-final.2027-01-02T06-12.md`.
- TypeScript: Baseline: 97.78% lines, 95.39% branches -> Post-change: 97.78% lines, 95.41% branches. Change: +0.01 and +0.02 points (97.7769% to 97.7879%; 95.3874% to 95.4117%). New/changed-code coverage: 98.10% lines (412 of 420), 93.94% branches (62 of 66) for the changed file in `extensions/drm-harness/coverage/lcov.info`, the selection file of the first review; the file is unchanged since commit `55c3f0a6b`. Disposition: PASS. Evidence: `qa-gates/jest-extension-final.2027-01-02T06-12.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | The full-table cases fail with the ids of the differing rows; a named row prints the expected and the observed result |
| Arrange, Act, Assert | ✅ PASS | The three parts are separated in the added tests |
| Documented intent | ✅ PASS | Each new file has a header comment |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | Pure functions only; the Bash comparison is evidence outside the suites (`other/plain-form-bash-parse.2027-01-02T05-33.md`) |
| No temporary file, no system clock, no environment variable | ✅ PASS | The new cases are command texts; the structure suite asserts that the structure file performs no I/O and reads no environment variable |
| Test location | ✅ PASS | `tests/scripts/claude-hooks/` mirrors `.claude/hooks/`; the suites run both copies |
| Fixture labeling | ✅ PASS | The added rows use `fixture` names and synthetic paths |
| Existing rows kept | ✅ PASS | The moved rows are the ones the plan lists (`### Existing rows whose expected result changes`): ten rows of each targets suite (confirmed from `git diff 4aebeeedf..HEAD`), four rows of the parser suite, and four stated rows or cases of the probe-table suite. Each move is from an exact target to an unresolvable record, except the one row stated in the deviation table |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `qa-gates/self-review.2027-01-02T06-14.md` |
| Requirement Test Inventory | ✅ PASS | Cycle 4 plan (`remediation-plan.2027-01-02T03-04.md`): 22 rows (R-001 to R-016, PF-001 to PF-006). Each named `It` text is present in the JUnit file of the final run, with 0 failures in each suite (structure 274, plain forms 310, probe table 562, parser 274, scan 134, Claude targets 269, Codex targets 270, parity 105, identity 46, skill contract 339). The two `NO-TEST:` rows hold: R-014 rests on `other/plain-form-bash-parse.2027-01-02T05-33.md` (a unit test may start no process) and R-015 on `other/refusal-rate.2027-01-02T05-39.md` (a test may not read local session transcripts). The inventories of the earlier plans were verified in the earlier reviews; their moved rows are listed in the cycle 4 plan |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md`, `user-story.md`, the plan, and the remediation plans; all 22 tasks of `remediation-plan.2027-01-02T03-04.md` are checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ✅ PASS | The claim of the reader is reduced to a stated list of plain forms with one fail-closed path; the body read of the parser was removed |
| Reusability | ⚠️ PARTIAL | Three private helpers are duplicated between the two receipt modules (F4, Minor, non-blocking, carried forward). The structure file holds copies of the reserved-word and prefix-word lists of the parser file, which the structure suite compares |
| Extensibility | ✅ PASS | `-StoreRoot` is an optional parameter; `-Segment` callers are unchanged |
| Separation of concerns | ✅ PASS | The structure reader and the blind texts are pure functions in a file of their own |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 588 logical lines; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines; seven are at or above 500 (guidance tier, no finding) |
| Bundle mirrors and twins | ✅ PASS | One SHA-256 prefix for the four copies of each twin file, computed in this review: parser `ce48482211952be7`, scan `705e45c4159818b3`, structure `371052e73f465414`, policy `e014c9160beb0ae1` |
| Parity bound of 500 lines | ✅ PASS | Parser file 498, its suite 490, structure file 339, scan file 369 (measured in this review) |
| Generated files | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check` reports no drift in `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` |
| Tier classification | ✅ PASS | `quality-tiers.yml` gains one entry for `.claude/lib/ux-approval` (T3); the cycle adds no folder |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs; comment-based help on each function |
| Limit statements | ⚠️ Noted (non-blocking) | The help block of the structure file lists the plain forms, rules Q and S, and the uncovered classes. Two statements are less exact than the behavior: "a read-only command is not denied" holds only for a text without a modelled write word and without an output operator in its blind texts (F22), and the sentence that a substitution operand of a modelled write command is denied during a run does not hold for a message heredoc (F23). The help block of the scan file still describes the removed body read (reported by the executor's self-review) |
| Spec inventory | ✅ PASS | `spec.md` holds the production row and the test row of the structure file (lines 692 and 750) and the DD-8 paragraphs on the plain forms and rules Q and S (lines 183 to 201) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md`, `final-qc-static-python.2027-01-02T05-57.md`, `final-qc-static-typescript.2027-01-02T05-57.md`. The 19 changed PowerShell files, of which 8 lie below dot folders, were checked by path (format drift 0, analyzer findings 0) |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs of the final QA pass, 0 failures |
| Contract checks | ✅ PASS | The harness generation check reports no drift |
| Integration stage | N/A locally | Runs in integration CI |
| Tested tree equals reviewed head | ✅ PASS | `git diff --name-only 1fa1f5665..HEAD` lists 9 paths, all inside the feature folder (eight evidence files and the plan) |
| One full confirmation pass | ✅ PASS | Every stage exited 0 with no restart (`qa-gates/final-qc-comparison.2027-01-02T06-13.md`) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | Task checks, fail-before records, two gate records, the Bash comparison, both refusal-rate records, the design direction, the preflight records, and the self-review of the cycle |
| Executor deviations | ⚠️ Noted (non-blocking) | See `## Process Deviations Recorded for Owner Review` |
| Process-reduction ledger | N/A | `.dev/engineering/process-reductions/` exists. The branch diff reduces no evidence, plan task, gate, or review process: it adds hooks, and the two edits of the preimplementation gate files add the `.dev/ux/` record classification audited in the first review |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1285 files, 0 findings; the 19 cycle files checked by path |
| Suppressions | ✅ PASS | The cycle added none |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, `OutputType` |
| Dependency guard | ✅ PASS | Each entry hook loads the structure file with a guarded dot-source after the scan file and before the policy file and the parser file (lines 62 to 66 of the Claude entry) |
| Correctness | ✅ PASS, with observations | F16 to F20 are closed. F22 (over-refusal in the fail-closed direction) and F23 (a message heredoc as an operand) are non-blocking; see the code review |

### Section 3B: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Black, Ruff, Pyright | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | Unchanged since the first review; the cycle changes no Python file |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Prettier, ESLint, tsc | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | Unchanged since the first review; the cycle changes no TypeScript file |
| Dependencies | ✅ PASS | No `package.json` or lock file change |

### Section 3D: Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Pack manifests | ✅ PASS | Each `core.json` gains one line for the structure file; the manifest closure and completeness tests passed in the final run |
| Registration files | ✅ PASS | Unchanged in the cycle |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, mirrored location, `*.Tests.ps1` | ✅ PASS | Two new suites under `tests/scripts/claude-hooks`; nine existing test files edited |
| Python: pytest, mirrored location | ✅ PASS | Unchanged |
| TypeScript: Jest, mirrored location | ✅ PASS | Unchanged |
| Twin parity | ✅ PASS | The structure, plain-forms, probe-table, scan, and parser suites run every case against the `.claude/hooks` and `.codex/hooks` copies; the parity suite compares the bytes of four twin files in four locations |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `ux-write-boundary-command.ps1` (both twins) | 100.00% each (233 of 233) | not measured by Pester |
| `ux-write-boundary-command-scan.ps1` (both twins) | 100.00% each (148 of 148) | not measured by Pester |
| `ux-write-boundary-command-structure.ps1` (both twins) | 100.00% each (175 of 175) | not measured by Pester |
| `ux-write-boundary-policy.ps1` (both twins) | 100.00% each (171 of 171) | not measured by Pester |
| `enforce-orchestration-preimplementation-gate-ux-records.ps1` (both twins) | 100.00% (3 of 3) | not measured by Pester |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.83% (183 of 189) | not measured by Pester |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100.00% (192 of 192) | not measured by Pester |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 95.86% (139 of 145) | not measured by Pester |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 94.00% (141 of 150) | not measured by Pester |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 94.44% (34 of 36) | not measured by Pester |
| `.claude/hooks/record-ux-approval.ps1` | 90.41% (66 of 73) | not measured by Pester |
| `.codex/hooks/record-ux-approval.ps1` | 86.08% (68 of 79) | not measured by Pester |
| `UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1` | 100.00% (70 of 70; 145 of 145) | not measured by Pester |
| `push_down_codex_and_agents_customizations.py` | 98.23% (111 of 113) | 88.89% (16 of 18) |
| `codex-agents-customizations.ts` | 98.10% (412 of 420) | 93.94% (62 of 66) |

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS. The PowerShell rows were parsed in this review from `artifacts/pester/powershell-coverage.xml`, which is the file of the full final run (its total, 58452 of 60073, equals the recorded repo-wide figure). Full line coverage of the three reader files did not reveal F22 or F23, because the cases are inputs and not lines.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full (final QA pass on the tree of `1fa1f5665`) | 43360 | 0 | 19 | 675 s |
| pytest, full (final QA pass) | 17962 | 0 | 7 | 113 s |
| Jest extension, full (final QA pass) | 7920 | 0 | 1 | 46 s |

The JUnit file of the final run holds 43375 test case elements, 0 with a failure or an error, and 19 skipped; the record states 43379 tests. The difference of 4 is in the count only and was not traced.

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` |
| Format and analyzer by path for the 19 changed PowerShell files | 0 drift, 0 findings | `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` |
| Black, Ruff, Pyright | 0 findings | `qa-gates/final-qc-static-python.2027-01-02T05-57.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/final-qc-static-typescript.2027-01-02T05-57.md` |
| Harness generation check | no drift | `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` |
| Copy hashes and line counts | one hash per twin file; bounds met | this review, Appendix B |

The final QA pass ran on the tree of commit `1fa1f5665`. `git diff --name-only 1fa1f5665..HEAD` lists only paths inside the feature folder, so the tested tree equals the reviewed head outside that folder.

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local evidence of the full final QA pass. Integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite final-QC artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/final-qc-static-powershell.2027-01-02T05-57.md` |
| `poshqc / PowerShell QC` | pass | 97.30% line, 0 failed of 43379 | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/pester-final.2027-01-02T06-09.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the hook suites of the full run | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/pester-final.2027-01-02T06-09.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/final-qc-static-python.2027-01-02T05-57.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.77% line, 92.94% branch | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/pytest-final.2027-01-02T06-12.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.78% line, 95.41% branch | `1788f0cfac73739ce6a90f7e8e4ea942f4b9ad09` | `qa-gates/final-qc-static-typescript.2027-01-02T05-57.md`, `qa-gates/jest-extension-final.2027-01-02T06-12.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F22 (non-blocking, new in cycle 4): read-only commands in a text outside the plain forms are denied during a run when the text holds a quoted write word at a blind command position or an output operator.
- F23 (non-blocking, new in cycle 4): a message heredoc as the operand or the command word of a modelled write command returns a placeholder target and no denial.
- F3 to F8, F11, F15, and F21 (carried forward): observations in `code-review.2027-01-02T06-32.md`. F19 and F20 are closed by the design.
- AC-59 to AC-62 of `spec.md` and the last criterion of `user-story.md` are pending integration CI.
- The two live-session checks of DD-13 are unverified by design; the spec states that they are not a completion condition.
- The reading of AC-35 on which its check-off rests (exact results for the plain forms; a fail-closed record for every other text) is listed for owner confirmation.
- The probes of this review call the parser function with `-CommandText`, as both entry hooks do. The entry hooks were not run on the probe texts; the statements on denial rest on the decision function of the policy file, which denies a target with a forced code while a run is active.
- Not probed: the Codex `shell_command` envelope (the same parser function is called), commands longer than a few lines, Bash before 4.4 for the message heredoc, and combinations of three or more excluded forms.

### Approved Exceptions

None granted by this review.

### Removed/Skipped Tests

No test file was removed. Rows moved as the plan lists. Skipped counts of the full runs equal the Phase 0 baselines (19 Pester, 7 pytest, 1 Jest).

## 9. Summary of Changes

Cycle 4 adds `ux-write-boundary-command-structure.ps1` (339 lines, four byte-identical copies) with the structure reader and the three blind texts of rule Q. The parser calls the structure reader for a command text, reads a plain text as before, and reads every other text, and a plain text on which the readings disagree, through the blind texts with every unit opaque. The entry hooks pass the receipt store root and resolve the operands and the words of an unresolvable text against it. Two suites are new, and nine test files gain rows or pins.

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT, with recorded non-blocking observations

| Area | Result |
|---|---|
| F16, F17, F18 (blocking in the fourth review) | Closed |
| F19, F20 (optional in the fourth review) | Closed by the design |
| General code change policy | PASS |
| General unit test policy | PASS, with two scenario observations |
| PowerShell, Python, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |
| Distribution of the structure file | Correct |
| Process deviations | Non-blocking; for owner review |

### Recommendation

Verdict: PASS. No blocking finding. F22 and F23 are recorded for a follow-up change; neither holds the merge into the integration branch. AC-59 to AC-62 and the last user-story criterion stay pending until integration CI has run.

## Appendix A: Test Inventory

- Pester, new in cycle 4: `ux-write-boundary-command-structure.Tests.ps1` (274 tests over both copies) and `ux-write-boundary-command.PlainForms.Tests.ps1` (310 tests: the plain rows and the excluded rows as full tables, named rows, and the stated forms of F16 to F20).
- Pester, edited in cycle 4: `ux-write-boundary-command.Tests.ps1`, `ux-write-boundary-command-scan.Tests.ps1`, the probe-table suite and its case helper, both `enforce-ux-write-boundary.Targets.Tests.ps1` suites (269 and 270 tests), `ux-write-boundary.Parity.Tests.ps1` (105), `cross-tree-helper-identity.Tests.ps1`, and `ux-approve-skill-contract.Tests.ps1` (339).
- Pytest and Jest: unchanged in cycle 4.

## Appendix B: Toolchain Commands Reference

```text
# Review commands (item worktree named by absolute path)
git log --oneline ; git diff --stat 4aebeeedf..HEAD -- . ':!.dev'
git diff --name-status 001d7bb03..HEAD ; git diff --shortstat 001d7bb03..HEAD -- . ':!.dev'
git diff --name-only 1fa1f5665..HEAD
git diff 4aebeeedf..HEAD -- <targets suites, entry hooks, scan, policy, and shared scanner files>
git show 4aebeeedf:.claude/hooks/<scanner, heredoc helper, scan, parser>     # pre-cycle copies, written to the scratch folder
sha256sum <four copies of each twin file>
sh <scratch>/evidence-locations.sh <item worktree>     # cd to the worktree, python3 -m scripts.dev_tools.validate_evidence_locations --root
python3 -I <scratch>/read_artifacts.py <item worktree> <name patterns>     # coverage file, JUnit file, inventory names
python3 -I <scratch>/sizes_lcov.py <item worktree> 001d7bb03     # logical line counts and both lcov files
nice -n 15 pwsh -NoProfile -File <scratch>/probe.ps1 -HookDir .claude/hooks -CaseFile <case file>
nice -n 15 pwsh -NoProfile -File <scratch>/probe.ps1 -HookDir <scratch>/old -CaseFile <case file> -Old
```

No test suite was run by this review. At most one probe process ran at a time, at niceness 15. Case texts were written to files with the Write tool. No probe command was run; each text was passed as a string to the reader functions.

### Hook refusals in this review

Three calls were refused. None was repeated in another spelling of the same command; each was replaced by a form that the refusal or the `bash-command-shape` rule documents.

1. A call that chained `cd <worktree>` before `sha256sum` and `awk`: `Forbidden Bash pattern: 'cd ... && awk' (or ';'-chained).` The hashes were computed by absolute path with no `cd`.
2. A loop that read nine evidence files with `cut` and `head`: `PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.` The files were read with the Read tool.
3. A call that chained `cd <worktree>` before the evidence-location validator and `cat`: `Forbidden Bash pattern: 'cd ... && cat' (or ';'-chained).` The validator was run through a script under the scratch folder that changes the directory internally, the form the rule names for a sibling worktree.

### Parser probes

PowerShell 7; `hook-command-scanner.ps1`, `ux-write-boundary-command-scan.ps1`, `ux-write-boundary-command-structure.ps1`, and `ux-write-boundary-command.ps1` dot-sourced from `.claude/hooks` of the item worktree; `Read-UxWriteBoundaryCommandStructure -CommandText <text>` and `Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /w -ProfilePath /home/u`, the call of both entry hooks. Paths are synthetic fixtures. 598 texts in six case files. "none" means no target, no unresolvable record, and no uncovered form. `LF` stands for a line feed in the text. A text that holds a pipe character is described in words. Every text was also passed to the parser files of the pre-cycle commit `4aebeeedf`.

Counts:

| Case file | Texts | Result |
|---|---|---|
| A, plain texts in which a write runs | 123 | 122 give the exact target or the unresolvable operand; `$(echo rm) src/a.ts` gives none (a command word that a substitution produces, an uncovered class, unchanged) |
| B, heredoc forms | 92 | 48 texts with a write on or after a plain heredoc: the target in 43 and a record in 5. 20 texts with body text only, or with a header or a body outside the plain forms: a record in each of the 17 in which a write runs, none in the 3 read-only texts. 15 message heredoc texts: the expected result in each. 9 texts with a substitution as an operand: 7 of F23, see below, and 2 ordinary quoted substitutions with a record |
| C, texts outside the plain forms in which a write runs | 138 | a record in each, apart from `eval "rm src/a.ts"` and `timeout 5 rm src/a.ts` (F11, unchanged). All ten receipt-store texts keep the store path as an operand or a word |
| D, read-only texts | 78 | 65 without an output operator: none in 61, the expected uncovered form in 3, one record (F22). 13 with an output operator or a comparison: see F22 |
| E, further forms with a write | 140 | the target or a record in each |
| F, interpreters, message heredoc beside a write, path spellings | 27 | 22 with a target or a record; 3 with the uncovered form `script-file`; 2 with none (F11) |

F16 to F20, at the head (all outside the plain forms):

| Command text | Result |
|---|---|
| `x="$(echo case)"; rm src/a.ts`, `x="$(grep -c case notes.txt)"; rm src/a.ts` | unresolvable, command `rm`, operand `src/a.ts` |
| `echo "$(echo test case)" > src/main/a.ts`, `msg="$(git log --grep case -1)" && echo "$msg" > src/main/a.ts` | unresolvable redirection, operand `src/main/a.ts` |
| `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval`, `echo "${y:-$(rm -rf ~/.drm-harness/ux-approval)}"` | unresolvable, command `rm`, operand the store path |
| `x="${y:-$(rm src/a.ts)}"`, the `:+` form, `echo ${y:-"$(rm src/a.ts)"}`, the subscript form, the backtick form | unresolvable, command `rm` |
| `OUT="${OUT:-$(mkdir -p src/main/out && echo src/main/out)}"`, the `:=` form | unresolvable, command `mkdir` |
| `echo $'it\'s'; rm src/a.ts`, `x=$'\''; rm src/a.ts`, `git commit -m $'Don\'t break' LF rm src/a.ts` | unresolvable, command `rm` |
| `printf $'a\'b\n' > src/a.ts` | unresolvable redirection |
| `echo a\ #b; rm src/a.ts`, `rm src/file\ #1.ts` | unresolvable, command `rm` |
| `cat <<\EOF LF x LF EOF LF rm src/a.ts` | unresolvable, command `rm` |

Plain forms, exact target (examples of the 122): a quoted command word (`"rm"`, `'rm'`, `r"m"`, `/bin/rm`); each redirection spelling (`>`, `>>`, `N>`, `&>`, `&>>`, `>&word`, `<>`, attached and spaced, before the command word, after `&` with and without a blank); `case x in (x) rm src/a.ts; esac` on one line and on two; `( )` and unquoted `$( )` bodies, nested, with a quoted `)`, with a comment that holds `)`, with the words `case` and `esac` as arguments, with a `for` loop; `if`, `for`, `while`, `until`, `!`, `time`, `coproc`, `select`; assignment and prefix words; comments that hold an apostrophe, a quote, or `<<EOF`; quoted spans that hold `#`, `(`, `)`, `{`, `<<EOF`, a line feed, `\\`, an escaped backtick, or a letter outside ASCII; a here-string before a line that equals its word.

Heredoc forms, exact target for a later `rm` or for a redirection, `tee`, or a list on the header line: bare, single-quoted, and `<<-` delimiters; a blank before the delimiter; a descriptor before the operator; a comment or quoted words on the header line; a list operator at the end of the header line; bodies that hold an apostrophe, a double quote, `(`, `)`, `#`, `<<X`, `$NAME`, a letter outside ASCII, an empty line, a line that starts with the delimiter word, a delimiter line with leading blanks, and a delimiter line with a trailing blank (Bash does not end the body there, and the reader does not either); two heredocs in sequence. Outside the plain forms, with a record: `;`, a pipe, or `>` attached to the delimiter word, a double-quoted or backslash delimiter, a delimiter with `-`, a body with `$(`, a backtick, `${`, `$((`, an escaped dollar, a trailing backslash, or a carriage return, two heredocs on one line, a heredoc inside `( )` or `$( )`, and a quoted span or a parenthesis that crosses the header line.

Blind read, record present (examples of the 136): a command word written with a backslash, with a line continuation inside it, as `$'rm'` or `$"rm"`, after `$X`, `${E}`, `"$E"`, `"$(true)"`, or a backtick pair; a write after an assignment whose quoted value holds a substitution with following text (`Y="$(y)"c rm src/a.ts`, `X="a b" Y="$(y)c" rm src/a.ts`); a write behind `sudo -u "$U"`, `nice -n "$N"`, `env "A=$(x)"`, and `exec -a "$n"`; a write inside `{ }`, a function body, a case arm with `;;`, `if`, `for`, and `while` after a quoted substitution; a write after an unterminated quoted span, an unbalanced parenthesis, a carriage return, a letter outside ASCII, a no-break space, `a#b`, arithmetic with `<<`, a brace expansion, a process substitution, an extended glob, and `=~`; a write on the line after a comment that holds a quote character, in a text that also holds a quoted substitution.

F22, read-only texts that are denied while a run is active (result at the head, and at the pre-cycle commit):

| Command text | Head | Pre-cycle |
|---|---|---|
| `grep -c "touch" "$(pwd)/x"` | unresolvable, command `touch` | none |
| `cat "${F:-x}" 2>/dev/null` | unresolvable redirection, operand `/dev/null` | target `/dev/null`, not denied |
| `x="$(git rev-parse HEAD 2>/dev/null)"` | unresolvable redirection, operand `/dev/null` | target `/dev/null`, not denied |
| `ls "$(pwd)/src" 2>/dev/null` | unresolvable redirection, operand `/dev/null` | the same record |
| `if (( x > 3 )); then echo y; fi` | unresolvable redirection, operand `3` | target `3` in the working directory, not denied on an ungoverned path (a limit named in the fourth review) |
| For comparison, none at the head: `ls "$(pwd)/src"`, `cat "${F:-x}"`, `echo "$(git rev-parse HEAD)"`, `ls "$(pwd)/src" 2>&1`, `echo "$(date)" >&2`, `git commit -m "fix $(date): rm src/a.ts"`, `echo "count: $(grep -c rm src/main/a.ts)"`, `grep -rn "rm -rf" src/main`, `git commit -m "fix: rm src/a.ts no longer fails > out"`, `jq '.a > 1' f.json`, `diff <(sort a) <(sort b)`, `[ -n "$(git status --porcelain)" ] && echo dirty` | none | none |

The plain texts `ls src/main 2>/dev/null` and `ls src/main >/dev/null 2>&1` give the exact target `/dev/null`, which is outside the worktree and is not denied.

F23, a message heredoc as the operand or the command word of a modelled write command:

| Command text | Head | Pre-cycle |
|---|---|---|
| `rm "$(cat <<'EOF' LF src/a.ts LF EOF LF )"`, and the same with `touch` and `cp x` | exact target `/w/xxxx...` (the letter x for each character of the span) | unresolvable, the command, operand the substitution |
| `echo x > "$(cat <<'EOF' LF src/a.ts LF EOF LF )"` | exact redirection target `/w/xxxx...` | unresolvable redirection |
| `rm -rf "$(cat <<'EOF' LF /home/u/.drm-harness/ux-approval LF EOF LF )"` | exact target `/w/xxxx...` | unresolvable, command `rm` |
| `rm src/"$(cat <<'EOF' LF a.ts LF EOF LF )"` | exact target `/w/src/xxxx...` | unresolvable, command `rm` |
| `"$(cat <<'EOF' LF rm LF EOF LF )" src/a.ts` | none | none |
| For comparison, correct at the head: `sed -i "$(cat <<'EOF' LF s/a/b/ LF EOF LF )" src/a.ts` (target `src/a.ts`), `tee src/a.ts <<< "$(cat <<'EOF' ...)"`, `printf '%s' "$(cat <<'EOF' ...)" >> src/a.ts`, `git commit -m "$(cat <<'EOF' ...)" > src/a.ts 2>&1`, `git commit -m "$(cat <<'EOF' ...)" && rm src/a.ts` | exact target | unresolvable record or target |
| For comparison, outside the plain forms at the head: a span with one more character before or after the substitution, a bare delimiter, a body line equal to the delimiter word | unresolvable record for the later `rm` | |

Unchanged limits (the same result at the pre-cycle commit): `eval "rm src/a.ts"`, `timeout 5 rm src/a.ts`, `echo "rm src/a.ts"` piped into `sh`, and a quoted heredoc piped into `bash` give none (F11); `bash <<'EOF'` with a body gives the uncovered form `script-file`; four further texts in which the command name is split by an expansion or an ANSI-C string inside the word (`r$'m' src/a.ts`, `r$"m" src/a.ts`, `r"$E"m src/a.ts`, `r${E}m src/a.ts`) give none, a name that is not visible in the command text; `rm -rf ~/.drm-harness` (the parent of the store root) gives the exact target of the parent folder, which the policy file classifies by the store root and its children only.
