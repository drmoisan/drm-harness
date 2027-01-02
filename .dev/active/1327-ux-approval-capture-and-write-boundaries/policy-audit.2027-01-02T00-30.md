# Policy Compliance Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f` of `origin/epic/ux-gated-workflow-integration` and reviewed head `4aebeeedf756353c4119506ebc44b82103353459`; the diff between them lists the changed files (258 files, 34,427 insertions, 396 deletions). This is the fourth review, after remediation cycle 3 (commits `e57ab81a3..4aebeeedf`); the previous review sets carry the stamps `2027-01-01T18-12`, `2027-01-01T19-09`, and `2027-01-01T21-39`.

Evidence file names below are relative to `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, in `baseline/`, `qa-gates/`, `regression-testing/`, `remediation-baseline/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 70 files (bundle copies included) | 41551 tests (confirmation pass on the tree of `761d3d1fb`) | ✅ 41532 pass, 0 fail, 19 skipped | 97.18% lines (53978 of 55543) | 97.28% lines (57730 of 59345) | 86.08% lines (lowest new file); parser twins 100.00% (223 of 223); scan twins 100.00% (148 of 148) |
| Python | 2 files | 17963 tests | ✅ 17956 pass, 0 fail, 7 skipped | 96.74% lines, 92.88% branches | 96.77% lines, 92.94% branches | 98.23% lines, 88.89% branches (the one changed production file) |
| TypeScript | 2 files | 7921 tests | ✅ 7920 pass, 0 fail, 1 skipped | 97.78% lines, 95.39% branches | 97.79% lines, 95.41% branches | 98.57% lines, 95.94% branches (the one changed production file) |
| JSON, TOML, YAML | 13 files | N/A | ✅ parsed by the registration, parity, and manifest tests | N/A (configuration files) | N/A (configuration files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T10-21.md`
- PowerShell post-change coverage artifact: `qa-gates/confirmation-pester.2027-01-02T00-01.md` and `artifacts/pester/powershell-coverage.xml` of that full run (parsed in this review)
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T10-21.md`
- Python post-change coverage artifact: `qa-gates/confirmation-pytest.2027-01-02T00-13.md` and `artifacts/python/lcov.info`
- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T10-21.md`
- TypeScript post-change coverage artifact: `qa-gates/confirmation-jest-extension.2027-01-02T00-16.md` and `extensions/drm-harness/coverage/lcov.info` (written by the selection run of the first review; per-file figures only)
- Per-language comparison summary: section 1.2.1 of this audit and `qa-gates/confirmation-comparison.2027-01-02T00-17.md`

---

## Executive Summary

Remediation cycle 3 closed the forms that finding F13 of the third review listed, and it corrected F14 and F12. A modelled write command inside a double-quoted `$( )` or backtick substitution, in an expanded heredoc body, and after a comment that holds a quote character now returns its exact target or an unresolvable record. Read-only bodies and a commit message built from a quoted-delimiter heredoc return no record. The split into `ux-write-boundary-command-scan.ps1` is distributed correctly: four byte-identical copies, one added line in each `core.json`, a guarded dot-source in each entry hook, and four identical brief copies. The full confirmation pass on the tree of `761d3d1fb` reports 0 failures and 100.00% line coverage of the parser and scan twins, and the toolchain, coverage, file-size, evidence-location, mirror, and generation policies are met.

F13 is not closed as a class. This review probed the parser with 269 command texts of its own (Appendix B) and found three classes in which an ordinary command that writes a governed path returns no target, no unresolvable record, and no uncovered form:

- F16, a regression of this cycle: the word `case` as an argument inside a double-quoted substitution (for example `x="$(grep -c case notes.txt)"; rm src/a.ts`) hides every later command of the call, including a write to the receipt store. The same texts returned the target at the pre-cycle commit `e57ab81a3`.
- F17, the remaining part of F13: a substitution that stands inside a parameter expansion in a double-quoted span, or a quoted substitution inside an unquoted expansion (`x="${y:-$(rm src/a.ts)}"`, `echo ${y:-"$(rm src/a.ts)"}`).
- F18, within the probe duty that the third review attached to F13: an ANSI-C quoted string with an escaped apostrophe (`echo $'it\'s'; rm src/a.ts`) hides the rest of the call.

The generated probe table is built as the plan requires and compares results, but its wrapper list holds none of these three classes, so 0 differing rows did not show them. The overall status is partially compliant.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file

**Review method:** the scope is the full diff against the merge base. Outside the feature folder, cycle 3 changed 26 files: the new scan file in four locations, the parser file and the entry hook in four locations each, both `core.json` manifests, the four brief copies, and nine test files. The scan file and the parser file were read in full, as were the probe-table case helper and its suite. Findings and verdicts of the earlier reviews for unchanged files were carried forward after confirming from `git diff e57ab81a3..HEAD --stat` that the files are unchanged. The Pester coverage and JUnit files of the confirmation pass were parsed directly and reproduce the executor figures. The executor's report was not used as evidence.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the validated review of stamp `2027-01-01T21-39` in the same folder.

**Assumptions:** the review artifact set uses the stamp `2027-01-02T00-30`, read from the host clock with `date -u`. The audit uses the merge base `1c48c57cf` that `artifacts/pr_context.summary.txt` (generated 2027-01-02 00:22 UTC for this head) states; the integration branch has advanced to `ae05ed278` since. The attempt count of the remediation loop was not used in any severity judgment.

## Rejected Scope Narrowing

None. The caller supplied the base, the head, and seven review tasks, asked that no test suite be run, and did not narrow the scope. Coverage artifacts of the full confirmation pass exist for all three languages, so no re-run was needed. The review covers the full diff against the merge base.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>` exited 0. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

## Process Deviations Recorded for Owner Review

Source: `other/orchestrator-deviations.2027-01-01T20-59.md`. None of the three was approved by the coordinator or the owner. They are carried forward unchanged.

| Id | Deviation | Effect on branch content or evidence | Disposition in this review |
|---|---|---|---|
| DEV-1 | First execution run: the Phase 1 gate unit stage was started through a wrapper script after the preimplementation gate refused the direct command | None on the reviewed head. The full suites were run through the launcher in each later confirmation pass, the last on the tree of `761d3d1fb` | Non-blocking; for owner review |
| DEV-2 | First execution run: two commit subjects were re-issued without test-tool words after a refusal | None. The committed content is the same | Non-blocking; for owner review |
| DEV-3 | Cycle 2: the executor delivered a second report in which a matched word of two quoted refusal codes was respelled after the stop hook refused the first report | None on the branch content | Non-blocking; for owner review. The respelling is a departure from the rule on refused actions and is a matter for the owner, not a defect of the branch |

Cycle 3 evidence records queue timeouts of the launcher (exit 75) that were repeated unchanged, and no hook refusal that was worked around (`qa-gates/phase-gate.P2.2027-01-01T23-44.md`, `qa-gates/confirmation-pytest.2027-01-02T00-13.md`). This review had no hook refusal.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | The new suites call pure functions with in-memory texts; the case helper defines functions only and sets no variable |
| Isolation | ✅ PASS | Each row exercises one rule, wrapper, or stated result |
| Fast execution | ✅ PASS | Full Pester run 600 s over four workers for 41551 tests; the probe-table suite runs 2448 rows per copy in memory |
| Determinism | ✅ PASS | No clock, file, environment, or process in the new cases |
| Readability | ✅ PASS | Row ids are `<wrapper>.<command>.<path>`; stated rows carry a form label |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/`; `remediation-baseline/baseline-citation.2027-01-01T22-19.md` for the cycle |
| No regression on changed lines | ✅ PASS | Parser twins 226 of 226 before the cycle and 223 of 223 after; entry hooks 95.08% to 95.12% and 92.91% to 92.97% (`qa-gates/coverage-delta.2027-01-01T23-45.md`) |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 92.97% among the cycle files (`.codex/hooks/enforce-ux-write-boundary.ps1`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line | ✅ PASS | Scan twins 148 of 148; lowest new file of the branch `.codex/hooks/record-ux-approval.ps1`, 86.08% (68 of 79); PowerShell has no branch gate |
| Repo-wide thresholds | ✅ PASS | PowerShell 97.28% line; Python 96.77% line and 92.94% branch; TypeScript 97.79% line and 95.41% branch, all from the full confirmation pass |
| Coverage exclusions | ✅ PASS | No coverage configuration file is in the diff; no `vendored-coverage-exemptions.json` and no `.push-down-manifest.json` change |
| Every-file comparison | ✅ PASS | Computed for all three suites in `qa-gates/confirmation-comparison.2027-01-02T00-17.md`: no file absent and none lower |
| Fail-before evidence of the cycle | ✅ PASS | Four records under `regression-testing/` with the stamps `22-39`, `22-48`, `22-59`, and `23-02`; the suites that hold those cases report 0 failures in the confirmation run |
| Scenario completeness | ⚠️ PARTIAL | No row places the word `case` as an argument in a quoted body before a later command (F16), a substitution inside a parameter expansion (F17), or an ANSI-C string with an escaped apostrophe (F18). One scan-suite row pins the body text of the defective read of F16 (`the word case without esac`, expected text ends in `)"`) |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.28% lines. Change: +0.10 points (97.1824% to 97.2786%). New/changed-code coverage: 86.08% to 100.00% lines over the new files; parser twins 100.00% (223 of 223); scan twins 100.00% (148 of 148); entry hooks 95.12% and 92.97%. Disposition: PASS. Evidence: `qa-gates/confirmation-pester.2027-01-02T00-01.md`, confirmed from `artifacts/pester/powershell-coverage.xml` (57730 of 59345 lines; 0 missed lines for each parser and scan twin).
- Python: Baseline: 96.74% lines, 92.88% branches -> Post-change: 96.77% lines, 92.94% branches. Change: +0.03 and +0.07 points. New/changed-code coverage: 98.23% lines (111 of 113), 88.89% branches (16 of 18) for the changed file, confirmed from `artifacts/python/lcov.info`. Disposition: PASS. Evidence: `qa-gates/confirmation-pytest.2027-01-02T00-13.md`.
- TypeScript: Baseline: 97.78% lines, 95.39% branches -> Post-change: 97.79% lines, 95.41% branches. Change: +0.01 and +0.02 points. New/changed-code coverage: 98.57% lines, 95.94% branches for the changed file in the confirmation record; the older selection file `extensions/drm-harness/coverage/lcov.info` reads 412 of 420 lines and 62 of 66 branches, also above the thresholds. Disposition: PASS. Evidence: `qa-gates/confirmation-jest-extension.2027-01-02T00-16.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | The full-table case fails with the ids of the differing rows; a named row prints the expected and the observed result |
| Arrange, Act, Assert | ✅ PASS | The three parts are separated in the added tests |
| Documented intent | ✅ PASS | Each new file has a header comment |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | Pure functions only |
| No temporary file, no system clock, no environment variable | ✅ PASS | The new cases are command texts; the scan suite asserts that the scan file performs no I/O and reads no environment variable |
| Test location | ✅ PASS | `tests/scripts/claude-hooks/` mirrors `.claude/hooks/`; the suites run both copies |
| Fixture labeling | ✅ PASS | The added rows use `fixture` names and synthetic paths |
| Existing rows kept | ✅ PASS | The cycle diff of the existing suites adds rows; `ux-write-boundary-command.Tests.ps1` changes its helper call and one dot-source line only (9 changed lines) |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `qa-gates/self-review.2027-01-02T00-19.md` |
| Requirement Test Inventory | ⚠️ PARTIAL | Cycle 3 plan: 37 rows (R-001 to R-036, PF-001). The named `It` texts exist in the probe-table suite (5 cases), the scan suite (19 cases), the two targets suites, the parity suite, the identity suite, and the skill-contract suite, and the JUnit file of the confirmation pass reports 0 failures in each (562, 134, 126, 127, 97, 45, and 299 tests). No inventory row fails. R-002 states "each modelled write command in each position", and the positions of F16 to F18 are absent from the wrapper list, which is a gap of the inventory and the cause of the missed classes |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md`, `user-story.md`, the plan, and three remediation plans; every task of `remediation-plan.2027-01-01T21-39.md` is checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ⚠️ Noted (non-blocking) | `ConvertTo-UxWriteBoundaryCommandText` is a 140-line state machine with five frame kinds; see the code review |
| Reusability | ⚠️ PARTIAL | Three private helpers are duplicated between the two receipt modules (F4, Minor, non-blocking, carried forward) |
| Extensibility | ✅ PASS | The text entry is an optional parameter; `-Segment` callers are unchanged |
| Separation of concerns | ✅ PASS | The lexical pass and the operator scan are pure functions in a file of their own |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 588 logical lines; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines |
| Bundle mirrors and twins | ✅ PASS | One SHA-256 for the four copies of the scan file (`705e45c41598…`, 369 lines), of the parser file (`5819e0a0c0e9…`, 493 lines), and of the policy file; each entry hook equals its bundle copy; the four brief copies have one SHA-256 |
| Parity bound of 500 lines | ✅ PASS | Parser file 493, its suite 493, scan file 369, scan suite 291, probe-table suite 119, case helper 229 (measured in this review) |
| Generated files | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check` reports no drift in `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| Tier classification | ✅ PASS | `check_quality_tiers` exit 0; the cycle adds no folder |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs; comment-based help on each function |
| Limit statements | ⚠️ PARTIAL | The help block of the scan file states the lexical rules. It does not state that a substitution inside a parameter expansion is not read (F17), and the plan's statement that an open `case` body is read fail closed does not hold when a quote follows the body (F16) |
| Spec inventory | ✅ PASS | `spec.md` holds the production row, three test rows, and the three edited-suite rows for the new files (lines 671, 726 to 728, 738, 739). The row estimates 300 lines for the scan file, which has 369; the column is an estimate |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `qa-gates/confirmation-static.2027-01-01T23-49.md`, 0 findings in all three languages. The 13 changed PowerShell files, which lie below dot folders or are test files, were checked by path (format drift 0, analyzer findings 0) |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs of the confirmation pass, 0 failures |
| Contract checks | ✅ PASS | `generate_codex_agent_variants --check`, `check_quality_tiers`, and the generation check exit 0 |
| Integration stage | N/A locally | Runs in integration CI |
| Tested tree equals reviewed head | ✅ PASS | `git diff --name-only 761d3d1fb..HEAD` lists 12 paths, all inside the feature folder (evidence, the plan, and one checkbox line each in `spec.md` and `user-story.md`) |
| One full confirmation pass | ✅ PASS | Every stage exited 0 with no restart (`qa-gates/confirmation-comparison.2027-01-02T00-17.md`) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | Task checks, four fail-before records, two gate records, two probe-table records, the recheck record, and the self-review of the cycle |
| Executor deviations | ⚠️ Noted (non-blocking) | DEV-1 to DEV-3; see `## Process Deviations Recorded for Owner Review` |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1267 files, 0 findings; the 13 cycle files checked by path |
| Suppressions | ✅ PASS | The cycle added none |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, `OutputType` |
| Dependency guard | ✅ PASS | Each entry hook loads the scan file with `try { . (Join-Path $PSScriptRoot 'ux-write-boundary-command-scan.ps1') } catch { Add-HookDependencyFailure ... }`, the single-statement form of the neighbouring lines, placed after the scanner and before the parser file; `hook-dependency-guard-completeness.Tests.ps1` reports 852 tests, 0 failures |
| Correctness | ❌ FAIL | F16 (regression), F17, and F18 in the lexical pass; see the code review |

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
| Pack manifests | ✅ PASS | Each `core.json` gains one line for the scan file, directly after the parser file, with no reorder (`git diff e57ab81a3..HEAD`); the manifest closure and completeness tests passed in the confirmation pass |
| Registration files | ✅ PASS | Unchanged |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, mirrored location, `*.Tests.ps1` | ✅ PASS | Two new suites and one case helper under `tests/scripts/claude-hooks`; six existing suites edited |
| Python: pytest, mirrored location | ✅ PASS | Unchanged |
| TypeScript: Jest, mirrored location | ✅ PASS | Unchanged |
| Twin parity | ✅ PASS | The probe-table, scan, and parser suites run every case against the `.claude/hooks` and `.codex/hooks` copies; the parity suite compares the bytes of three twin files in four locations |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `ux-write-boundary-command.ps1` (both twins) | 100.00% each (223 of 223) | not measured by Pester |
| `ux-write-boundary-command-scan.ps1` (both twins) | 100.00% each (148 of 148) | not measured by Pester |
| `ux-write-boundary-policy.ps1` (both twins) | 100.00% each (171 of 171) | not measured by Pester |
| `enforce-orchestration-preimplementation-gate-ux-records.ps1` (both twins) | 100.00% (3 of 3) | not measured by Pester |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 95.12% (117 of 123) | not measured by Pester |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 92.97% (119 of 128) | not measured by Pester |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 94.44% (34 of 36) | not measured by Pester |
| `.claude/hooks/record-ux-approval.ps1` | 90.41% (66 of 73) | not measured by Pester |
| `.codex/hooks/record-ux-approval.ps1` | 86.08% (68 of 79) | not measured by Pester |
| `push_down_codex_and_agents_customizations.py` | 98.23% (111 of 113) | 88.89% (16 of 18) |
| `codex-agents-customizations.ts` | 98.57% (414 of 420) | 95.94% (71 of 74) |

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS. The PowerShell rows were parsed in this review from `artifacts/pester/powershell-coverage.xml`, which is the file of the full confirmation run (its total, 57730 of 59345, equals the recorded repo-wide figure). Files that cycle 3 did not change keep the figures of the third review. Full line coverage of the parser and the scan file did not reveal F16 to F18, because the missing cases are inputs and not lines.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full (confirmation pass on the tree of `761d3d1fb`) | 41532 | 0 | 19 | 600 s |
| pytest, full (confirmation pass) | 17956 | 0 | 7 | 183 s |
| Jest extension, full (confirmation pass) | 7920 | 0 | 1 | 46 s |

Per suite in the JUnit file of the confirmation pass: probe table 562, scan 134, `ux-write-boundary-command.Tests.ps1` 282, Claude targets 126, Codex targets 127, parity 97, identity 45, skill contract 299; 0 failures in each. The file reports 41551 tests, 0 failures, 0 errors.

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| Black, Ruff, Pyright | 0 findings | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| Harness generation check, quality tiers, Codex variants | no drift | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| Copy hashes and line counts | one hash per twin file; bounds met | this review, Appendix B |

The confirmation pass ran on the tree of commit `761d3d1fb`. `git diff --name-only 761d3d1fb..HEAD` lists only paths inside the feature folder, so the tested tree equals the reviewed head outside that folder.

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local evidence of the full confirmation pass. Integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite confirmation artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| `poshqc / PowerShell QC` | pass | 97.28% line, 0 failed of 41551 | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-pester.2027-01-02T00-01.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the hook suites of the full run | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-pester.2027-01-02T00-01.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-static.2027-01-01T23-49.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.77% line, 92.94% branch | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-pytest.2027-01-02T00-13.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.79% line, 95.41% branch | `4aebeeedf756353c4119506ebc44b82103353459` | `qa-gates/confirmation-static.2027-01-01T23-49.md`, `qa-gates/confirmation-jest-extension.2027-01-02T00-16.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F16 (blocking, regression of cycle 3): the word `case` as an argument in a double-quoted substitution hides the later commands of the call (`remediation-inputs.2027-01-02T00-30.md`).
- F17 (blocking): a substitution inside a parameter expansion in a double-quoted span, and a quoted substitution inside an unquoted expansion, are not read.
- F18 (blocking): an ANSI-C quoted string with an escaped apostrophe hides the rest of the call.
- F19 and F20 (non-blocking, new in cycle 3), and F3 to F8, F11, and F15 (carried forward): observations in `code-review.2027-01-02T00-30.md`.
- AC-59 to AC-62 of `spec.md` and the last criterion of `user-story.md` are pending integration CI.
- The two live-session checks of DD-13 are unverified by design; the spec states that they are not a completion condition.
- The probes of this review call the parser function with `-CommandText`, as both entry hooks do (line 157 of the Claude entry and line 161 of the Codex entry). The entry hooks build the Bash targets of a call from that result only, so an input with no target and no unresolvable record gives no decision. The entry hooks were not run on the forms of F16 to F18.
- Not probed: carriage returns in command text, the `$"..."` locale string with a substitution inside, `select` and `coproc` bodies with a quoted substitution, commands longer than a few lines, and the Codex `shell_command` envelope (the same parser function is called).

### Approved Exceptions

None granted by this review.

### Removed/Skipped Tests

No test file and no test row was removed. Skipped counts of the full runs equal the Phase 0 baselines (19 Pester, 7 pytest, 1 Jest).

## 9. Summary of Changes

Cycle 3 adds `ux-write-boundary-command-scan.ps1` (369 lines, four byte-identical copies) with the operator scan moved out of the parser, a lexical pass that blanks comments and returns the bodies of quoted substitutions and of substitutions in expanded heredoc bodies, an operand-text helper, and a helper for text that an unterminated heredoc hides. The parser gains the `-CommandText` entry, reads each returned body as a command text of its own, and reads unterminated bodies fail closed. Both entry hooks load the new file under the dependency guard and pass the command text. Two suites and a case helper are new, and six suites gain rows or pins.

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

| Area | Result |
|---|---|
| F13 forms listed by the third review, F14, F12 | Corrected |
| F13 as a class | Not closed: F16 (regression), F17, F18 |
| General code change policy | PASS, with three correctness findings |
| General unit test policy | PASS, with a scenario gap in the three classes |
| PowerShell, Python, TypeScript policies | PASS apart from the correctness row of section 3A |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |
| Split and distribution of the scan file | Correct |
| Process deviations DEV-1 to DEV-3 | Non-blocking; for owner review |

### Recommendation

Verdict: REMEDIATION_REQUIRED, full path, because the correction changes a hook decision. The three blocking findings are autonomous and contained to `ConvertTo-UxWriteBoundaryCommandText` and the fail-closed read of its caller. F16 alone holds the merge, because it removes denials that the third-review head gave. Whether a fourth remediation attempt is opened is a decision of the orchestration loop and the owner, not of this review.

## Appendix A: Test Inventory

- Pester, new in cycle 3: `ux-write-boundary-command.ProbeTable.Tests.ps1` (562 tests over both copies: the full table of 2448 rows per copy in one case, 261 named rows, 17 stated rows, and two other cases) with its case helper, and `ux-write-boundary-command-scan.Tests.ps1` (134 tests).
- Pester, edited in cycle 3: `ux-write-boundary-command.Tests.ps1` (helper call), both `enforce-ux-write-boundary.Targets.Tests.ps1` suites (109 to 126 and 110 to 127 tests), `ux-write-boundary.Parity.Tests.ps1` (89 to 97), `cross-tree-helper-identity.Tests.ps1`, and `ux-approve-skill-contract.Tests.ps1`.
- Pytest and Jest: unchanged in cycle 3.

## Appendix B: Toolchain Commands Reference

```text
# Review commands (item worktree named by absolute path)
git log --oneline, git diff --stat e57ab81a3..4aebeeedf
git diff --shortstat 1c48c57cf..HEAD ; git diff --name-only --diff-filter=AM 1c48c57cf..HEAD
git diff --name-only 761d3d1fb..HEAD
git diff e57ab81a3..HEAD -- <entry hooks, core.json manifests, brief, spec.md, user-story.md>
git show e57ab81a3:.claude/hooks/<scanner, heredoc, parser>     # pre-cycle copies for comparison, written to the scratch folder
sha256sum <four copies of each twin file, entry hooks, brief>
python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>
python3 <inline readers of powershell-coverage.xml, pester-junit.xml, the two lcov files, and logical line counts>
nice -n 15 pwsh -NoProfile -File <scratch>/probe.ps1 -HookDir .claude/hooks -CaseFile <case file>
nice -n 15 pwsh -NoProfile -File <scratch>/probe-old.ps1 -HookDir <scratch>/old -CaseFile <case file>
```

No test suite was run by this review. At most one probe process ran at a time, at niceness 15. Case texts were written to files with the Write tool.

### Hook refusals in this review

None.

### Parser probes

PowerShell 7; `hook-command-scanner.ps1`, `ux-write-boundary-command-scan.ps1`, and `ux-write-boundary-command.ps1` dot-sourced from `.claude/hooks` of the item worktree; `Get-UxWriteBoundaryCommandTarget -CommandText <text> -Cwd /w -ProfilePath /home/u`, the call of both entry hooks. Paths are synthetic fixtures. 269 texts in four case files. "none" means no target, no unresolvable record, and no uncovered form. `LF` stands for a line feed in the text. A text that holds a pipe character is described in words.

F13 positions, now correct (target or unresolvable record):

| Command text | Result |
|---|---|
| `x="$(touch src/main/a.ts)"`, the `cp`, `mv`, and `sed -i` forms, `echo "$(rm src/a.ts)"`, `echo "a $(rm src/main/a.ts) b" && true`, `echo "out: $(echo y > src/main/a.ts)"` and its `>>` form, a quoted body that pipes `echo y` into `tee src/main/a.ts` | exact target |
| `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"` | target `src/main/n` |
| ``x="`touch src/main/a.ts`"``, ``echo "a `rm src/main/a.ts` b"``, `cat <<< "$(touch src/main/a.ts)"`, `cat <<< $(rm src/a.ts)` | exact target |
| `x=$(touch src/main/a.ts)`, `echo $(rm src/a.ts) done`, `diff <(rm src/a.ts) <(cat b)`, `tee >(rm src/a.ts)` after a pipe | exact target (the last with the wrapper's own unresolvable records) |
| ``echo `rm src/a.ts` ``, ``x=`touch src/a.ts` `` | unresolvable, command `rm` or `touch` |
| `echo "$(echo "$(echo "$(rm src/a.ts)")")"`, `x=$(echo "$(echo $(touch src/a.ts))")` | exact target |
| `echo x > "$(touch src/a.ts)"`, `echo x > $(touch src/a.ts)`, `echo x >> "out-$(rm src/a.ts).log"` | target `src/a.ts` and one unresolvable redirection record |
| `cat <<EOF LF $(touch src/main/a.ts) LF EOF`, the backtick form, the `<<-` form with tabs, a heredoc body with a double-quoted span that holds `$(rm src/a.ts)` | exact target |
| `git commit -m "$(cat <<X LF fix $(rm src/a.ts) thing LF X LF )"` (unquoted delimiter) | target `src/a.ts` |
| `export X="$(touch src/a.ts)"`, `local y="$(rm src/a.ts)"`, two quoted bodies in one command, `arr=("$(rm src/a.ts)" b)`, `[[ -n "$(rm src/a.ts)" ]] && echo y`, an `if [ "$(...)" = 1 ]` condition, `for f in "$(rm src/a.ts)"; do echo; done` | exact target |
| A body with a line continuation, with `')'`, with `\)`, with a nested quoted `')'`, with two process substitutions, with `case a in (a) rm src/a.ts;; esac`, with two case arms | exact target |
| `x="$( (cd src && rm a.ts) )"` | unresolvable, `relative-after-cd` |
| `x="$(echo case; rm src/a.ts)"`, `echo "$(echo case) $(rm src/a.ts)"`, `x="$(rm src/a.ts` (no closer), the backtick form with no closer | unresolvable, command `rm` |
| `echo "$(rm -rf ~/.drm-harness/ux-approval)"` | target `~/.drm-harness/ux-approval` |
| `echo "$(( $(rm src/a.ts; echo 1) + 1 ))"` and its unquoted form | exact target |

Results that must not change (all none): `x="$(cat src/main/a.ts)"`, `x="$(git rev-parse HEAD)"`, `x="$(sed s/a/b/ src/main/a.ts)"`, `git commit -m "$(cat <<'X' LF rm src/main/a.ts LF X LF )"`, the same with a body that holds backticks, an apostrophe, a double quote, an open parenthesis, and `>`, `echo '$(rm src/main/a.ts)'`, `echo "\$(rm src/main/a.ts)"`, an escaped backtick pair in double quotes, a heredoc with `'EOF'` and with `"EOF"` whose body holds `$(rm src/a.ts)`, `# $(rm src/a.ts)`, `true # rm src/a.ts > src/b.ts`, `echo "$(echo rm src/main/a.ts)"`, `echo "count: $(grep -c rm src/main/a.ts)"`, `[ "$(wc -l < src/main/a.ts)" -gt 3 ]`.

F16, the word `case` as an argument in a quoted body (head against the pre-cycle commit `e57ab81a3`):

| Command text | Head | Pre-cycle |
|---|---|---|
| `x="$(echo case)"; touch src/a.ts` | none | target `src/a.ts` |
| `x="$(grep -c case notes.txt)"; rm src/a.ts`, and the same with `LF` in place of `;` | none | target `src/a.ts` |
| `echo "$(echo test case)" > src/main/a.ts` | none | unresolvable redirection record |
| `msg="$(git log --grep case -1)" && echo "$msg" > src/main/a.ts` | none | target `src/main/a.ts` |
| A quoted body that pipes `ls` into `grep case` and `wc -l`, then `; mkdir -p src/main/n` | none | target `src/main/n` |
| `x="$(echo case)"; rm -rf ~/.drm-harness/ux-approval` | none | target `~/.drm-harness/ux-approval` |
| `cat <<EOF LF $(echo case) LF EOF LF touch src/a.ts` | unresolvable, command `touch` | target `src/a.ts` |
| `x=$(echo case); touch src/a.ts`, `x="$(echo esac)"; ...`, `x="$(echo lowercase)"; ...`, `x="$(echo "case")"; ...`, `x="$(echo case esac)"; ...`, ``x="`echo case`"; ...`` | target `src/a.ts` | target `src/a.ts` |

F17, a substitution inside a parameter expansion (present before the cycle as well):

| Command text | Result |
|---|---|
| `x="${y:-$(rm src/a.ts)}"`, `echo "${y:+$(rm src/a.ts)}"`, `echo "${y:?$(rm src/a.ts)}"`, `echo "${y/$(rm src/a.ts)/z}"`, `echo "${arr[$(rm src/a.ts)]}"`, ``echo "${y:-`rm src/a.ts`}"`` | none |
| `echo "${y:-$(echo z > src/main/a.ts)}"`, `: "${DIR:=$(mkdir -p src/main/n && echo src/main/n)}"`, `OUT="${OUT:-$(mkdir -p src/main/out && echo src/main/out)}"` | none |
| `echo ${y:-"$(rm src/a.ts)"}`, `x="$(echo "${y:-$(rm src/a.ts)}")"` | none |
| `echo "${y:-$(rm -rf ~/.drm-harness/ux-approval)}"` | none |
| For comparison: `x=${y:-$(rm src/a.ts)}`, `x="${y:-"$(rm src/a.ts)"}"`, `x="$(echo ${y:-$(rm src/a.ts)})"`, `cat <<EOF LF ${y:-$(rm src/a.ts)} LF EOF`, `echo "${y:-z} $(rm src/a.ts)"` | target `src/a.ts` |

F18, ANSI-C quoting (present before the cycle as well):

| Command text | Result |
|---|---|
| `echo $'it\'s'; rm src/a.ts`, `x=$'\''; rm src/a.ts`, `echo $'a\'b' $'c\'d'; rm src/a.ts`, `echo "a"$'\''"b"; rm src/a.ts` | none |
| `printf $'a\'b\n' > src/a.ts` | none |
| `git commit -m $'Don\'t break' LF rm src/a.ts` | none |
| For comparison: `echo $'a' ; rm src/a.ts`, `echo $'a\nb'; rm src/a.ts`, `echo $"a b"; rm src/a.ts` | target `src/a.ts` |

Scanner state before a later write command, correct (target `src/a.ts` unless stated): after `"a \" b"`, `'a "b'`, `"a 'b"`, `"a # b"`, `'a # b'`, `a#b`, adjacent quoted spans, `\'`, `"\\"`, `'\'`; after `${x}`, `${x:-y}`, `${#x}`, `${x[@]}`, `${x//\"/}`, `"${x%\"}"`, `${x#*\'}`, `"${x:-"a b"}"`, `${x/#/y}`, `${x:-'a}b'}`, `"${x:-'}"`, `$#`; after `$((1+2))`, `"$((1+2))"`, `"$((1<<2))"` with a line feed; `echo $((1<<2)); rm src/a.ts`, the next-line form, `((x<<2))`, and `if (( 1 << 2 )); then` (unresolvable, command `rm`); `if (( x > 3 )); then rm src/a.ts; fi` and `[[ $a > b ]] && rm src/a.ts` (target, with the comparison word as a second target); `let "x = 1 << 2"`; comments that hold an apostrophe, a double quote, `$(`, or a backtick, before the next line; a comment inside a quoted body; a `#` inside a double-quoted span; here-strings with a single-quoted, a double-quoted, and a variable word; heredocs with an apostrophe in the body, with a redirection on the header line, with a pipe on the header line, two heredocs on one line, two heredocs in sequence, and a Python heredoc before `rm`; case statements on one line and on several lines, with a quoted pattern that holds `)`; function bodies in three spellings; line continuations before `&&`, after `rm`, inside a double-quoted span, after `&&`, and inside a command word; an array assignment, a brace expansion, a group with a redirection, a `while` loop with an input redirection; quoted bodies that hold `"a)b"`, `')'`, `'"'`, and `\"`.

F14 and F12, correct: `echo x >&$(cmd)`, `echo x >& $(cmd)`, ``echo x >&`cmd` `` (one unresolvable redirection record, no target); `echo x >&$(touch src/a.ts)` (target `src/a.ts` and the record); `echo x >&2` (none); `echo x &>src/a.ts`, `echo x >&src/a.ts` (target); `rm src/a\ b.ts` (`src/a b.ts`), `echo x >src/my\ dir/a.ts` and `touch src/my\ dir/a.ts` (`src/my dir/a.ts`), an escaped tab, two operands with an escaped space each, `rm "src/a b.ts"`; `rm src/a\\ b.ts` gives two operands, which is the shell's reading.

Over-blocking, all none unless stated: `git commit -m "fix: rm src/a.ts no longer fails > out"`, `git commit -m "case in point (see docs)"`, a message with escaped backticks, a single-quoted message with backticks and `$( )`, a quoted-delimiter heredoc message with a trailer line, a pull-request body heredoc with a heading, a list line, and a quote line, `git commit -m "docs: don't touch src/a.ts # not a comment"`, `grep -rn "rm -rf" src/main`, `cat` piped into `head`, `git diff -- src/main/a.ts`, `find src/main -name '*.ts'`, `echo "# heading"`, `grep '#' src/main/a.ts`, `awk '{print $1}' src/main/a.ts`, `sed -n '1,5p' src/main/a.ts`, `git log --format='%h %s' # rm src/a.ts`, `test -f src/main/a.ts && echo yes`, `echo "$(echo in case)"; true`, `echo "${x:-$(cat src/main/a.ts)}"`, a `jq` filter with `>` in single quotes, `echo "$(basename "$PWD")"`, `echo "$(git log -1 --format='%s (%h)')"`, expanded heredoc bodies with escaped backticks, with `$5 (approx) > 4`, and with `$(date)`. `touch docs/a.md` and `x="$(touch docs/a.md)"` give the target `docs/a.md`, which the policy file classifies as ungoverned (rows `gives no output for touch in a quoted substitution on an other path` of both targets suites). `ls src/main 2>/dev/null` gives the target `/dev/null`, as before the cycle. `echo "$(date)" > docs/log.md` gives an unresolvable redirection record, as before the cycle.

Other differences from the pre-cycle commit:

| Command text | Head | Pre-cycle | Finding |
|---|---|---|---|
| `echo a\ #b; rm src/a.ts` | none | target `src/a.ts` | F19 |
| `rm src/file\ #1.ts` | target `src/file ` (with a trailing space) | `src/file\` and `#1.ts` | F19 |
| `cat <<\EOF LF rm src/a.ts LF EOF` | unresolvable, command `rm` | none | F20 |

Label limits (the record and the denial are present in each): `rm "$(aa)" "$(bb)"` gives three unresolvable `rm` records whose operand labels are empty or the blank form; `rm "a-$(x)" "b-$(y)"` and `echo x > out"$(x)".log` name the operand as written.
