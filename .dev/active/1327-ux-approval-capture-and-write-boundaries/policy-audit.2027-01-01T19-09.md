# Policy Compliance Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9` of `epic/ux-gated-workflow-integration` and reviewed head `7a58c709d14858ceedfae24dfad1ea4f89e6ab50`; the diff between them lists the changed files (191 files, 21,816 insertions, 391 deletions). This is the review after remediation cycle 1; the previous review set carries the stamp `2027-01-01T18-12`.

Evidence file names below are relative to `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, in `baseline/`, `qa-gates/`, `regression-testing/`, `remediation-baseline/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 63 files (bundle copies included) | 38226 tests (final pass); 1709 tests (remediation gate) | ✅ 38207 pass, 0 fail, 19 skipped; gate 1703 pass, 0 fail, 6 skipped | 97.18% lines (53978 of 55543) | 97.18% lines (55223 of 56823, final pass before the cycle) | 86.08% lines (lowest new file); parser twins 100.00% (195 of 195) after the cycle |
| Python | 2 files | 17823 tests | ✅ 17816 pass, 0 fail, 7 skipped | 96.74% lines, 92.88% branches | 96.74% lines, 92.88% branches | 98.23% lines, 88.89% branches (the one changed production file) |
| TypeScript | 2 files | 7797 tests | ✅ 7796 pass, 0 fail, 1 skipped | 97.78% lines, 95.39% branches | 97.78% lines, 95.39% branches | 98.57% lines, 95.95% branches (the one changed production file) |
| JSON, TOML, YAML | 13 files | N/A | ✅ parsed by the registration, parity, and manifest tests | N/A (configuration files) | N/A (configuration files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T10-21.md`
- PowerShell post-change coverage artifact: `qa-gates/pester-final.2027-01-01T18-02.md` (repository-wide), and `qa-gates/coverage-delta.2027-01-01T19-04.md` with `artifacts/pester/powershell-coverage.xml` of the remediation gate (per-file figures of the cycle)
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T10-21.md`
- Python post-change coverage artifact: `qa-gates/pytest-final.2027-01-01T18-02.md` and `artifacts/python/lcov.info`
- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T10-21.md`
- TypeScript post-change coverage artifact: `qa-gates/jest-extension-final.2027-01-01T18-02.md` and `extensions/drm-harness/coverage/lcov.info` (written by the selection run of the first review)
- Per-language comparison summary: section 1.2.1 of this audit, `qa-gates/coverage-delta.2027-01-01T18-02.md`, and `qa-gates/coverage-delta.2027-01-01T19-04.md`

---

## Executive Summary

Remediation cycle 1 closed findings F1 and F2 of the first review: an attached redirection operator and a modelled command behind a prefix word with options now yield a target or an unresolvable record, the cycle's suites pass, and the parser twins keep 100.00% line coverage. The branch meets the toolchain, coverage, file-size, suppression, evidence-location, mirror, generation, and test-hygiene policies.

Wider probing of the same parser function in this review found two further defects that were also present at the first-review head: a modelled write command that follows a shell reserved word (`then`, `do`, `else`, `if`, `while`, `!`) or a leading redirection is not seen (F9), and an operand with an attached input operator is returned with that operator as part of the path, while `>&` with a file name is skipped (F10). Both contradict acceptance criterion AC-35 and are not stated in the spec, the skill, or the enforcement limits. The overall status is partially compliant.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file

**Review method:** the scope is the full diff against the merge base. Outside the feature folder, the head differs from the first-review head `81b658230` in seven files only: the parser file, its three byte copies, and three test suites. Those were read in full as a difference, and the current parser file was read in full. Findings and verdicts of the first review for the unchanged files were carried forward after confirming that the files are unchanged. The Pester coverage and JUnit files of the remediation gate were parsed directly and reproduce the executor figures. The analyzer and the formatter were run directly over the seven changed PowerShell files. The 29 rows of the remediation plan inventory were searched for in the test sources. More than 130 command forms were passed to the parser in memory (Appendix B).

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the validated review of stamp `2027-01-01T18-12` in the same folder.

**Assumptions:** the review artifact set uses the stamp `2027-01-01T19-09`, read from the host clock with `date -u` at the start of the review. The base ref has advanced to `34cd0027e` since the branch point; the audit uses the merge base that the caller and `artifacts/pr_context.summary.txt` state.

## Rejected Scope Narrowing

None. The caller supplied the base, the head, and the run facts, named this a review after remediation cycle 1, and did not narrow the scope. The review covers the full diff against the merge base.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>` exited 0. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | Fixture factories build new stores and harnesses per test; the suites pass in four parallel workers |
| Isolation | ✅ PASS | Each table row exercises one rule, boundary, or reason code |
| Fast execution | ✅ PASS | The remediation gate union of 1709 tests took 247 s over four workers |
| Determinism | ✅ PASS | Clock, profile path, file existence, byte reader, directory lister, and writer are injected seams; the added rows are pure table rows |
| Readability | ✅ PASS | Test names carry the acceptance-criterion number and match the plan inventories |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/`; `remediation-baseline/baseline-citation.2027-01-01T18-38.md` for the cycle |
| No regression on changed lines | ✅ PASS | Parser twins 138 of 138 before and 195 of 195 after; no changed file is below its baseline figure |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 96.77% (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line | ✅ PASS | Lowest `.codex/hooks/record-ux-approval.ps1`, 86.08% (68 of 79); PowerShell has no branch gate |
| Coverage exclusions | ✅ PASS | No coverage configuration file is in the diff; no `vendored-coverage-exemptions.json` and no `.push-down-manifest.json` change |
| Fail-before evidence of the cycle | ✅ PASS | Four records under `regression-testing/`; every case named there passes in the gate run |
| Scenario completeness | ⚠️ PARTIAL | The cycle added rows for the attached operator and for prefix options. No row places a modelled command after a shell reserved word or a leading redirection, and no row attaches an input operator to an operand (F9, F10) |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.18% lines. Change: +0.0018 points (97.1824% to 97.1842%) at the final pass; the cycle then added 57 executable lines to each parser twin, all covered. New/changed-code coverage: 86.08% to 100.00% lines over 13 new files; parser twins 100.00% (195 of 195) after the cycle; gate hooks 96.77% and 100.00%. Disposition: PASS. Evidence: `qa-gates/pester-final.2027-01-01T18-02.md` for the repository-wide figure and `qa-gates/coverage-delta.2027-01-01T19-04.md` for the cycle, confirmed from `artifacts/pester/powershell-coverage.xml` (0 missed and 195 covered lines for each twin).
- Python: Baseline: 96.74% lines, 92.88% branches -> Post-change: 96.74% lines, 92.88% branches. Change: 0.00 points. New/changed-code coverage: 98.23% lines, 88.89% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/pytest-final.2027-01-01T18-02.md`; no Python file changed in the cycle.
- TypeScript: Baseline: 97.78% lines, 95.39% branches -> Post-change: 97.78% lines, 95.39% branches. Change: 0.00 points. New/changed-code coverage: 98.57% lines, 95.95% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/jest-extension-final.2027-01-01T18-02.md`; no TypeScript file changed in the cycle.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | Exact operands, kinds, statuses, and reason codes are asserted, with `-Because` texts |
| Arrange, Act, Assert | ✅ PASS | The three parts are separated in the added tests |
| Documented intent | ✅ PASS | Each test file has a header comment; row labels state the form under test |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | In-memory stores and envelopes; no child process in the unit suites |
| No temporary file, no system clock, no environment variable | ✅ PASS | A search of the lines that the cycle added to the tests found none |
| Test location | ✅ PASS | Tests mirror the source tree under `tests/scripts/` and `extensions/drm-harness/test/` |
| Fixture labeling | ✅ PASS | The added rows use `fixture` names and synthetic paths |
| Existing rows kept | ✅ PASS | The test diff of the cycle removes no line |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `qa-gates/self-review.2027-01-01T19-07.md` |
| Requirement Test Inventory | ✅ PASS | Remediation plan: 29 rows (R-001 to R-028 and PF-001), every named `It` and row label found in the test sources, and the suites that hold them passed in the gate run. Feature plan: 229 rows verified in the first review; their test files are unchanged except for added rows. The inventories have no row for the forms of F9 and F10, which is a gap of the inventories and not a failing row |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md`, `user-story.md`, `plan.2026-12-30T20-18.md`, and `remediation-plan.2027-01-01T18-12.md` (12 of 12 tasks checked) |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ✅ PASS | The cycle added one table and one function for prefix options and one scan loop; no new file |
| Reusability | ⚠️ PARTIAL | Three private helpers are duplicated between the two receipt modules (F4, Minor, non-blocking, carried forward) |
| Extensibility | ✅ PASS | Prefix options are script-scope data; seams are optional parameters with defaults |
| Separation of concerns | ✅ PASS | The parser reads nothing; it calls one pure scanner function that every caller loads first |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 588 logical lines (67 covered files measured); `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines |
| Bundle mirrors and twins | ✅ PASS | The four copies of the parser file have one SHA-256 (`121a4f8b…`); the other mirror pairs are unchanged since the first review, which compared 21 pairs |
| Generated files | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check` reported no drift in this review |
| Tier classification | ✅ PASS | `quality-tiers.yml` classifies `.claude/lib/ux-approval` as T3; `check_quality_tiers` exit 0 in the gate record |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs; comment-based help on the new function |
| Limit statements | ⚠️ PARTIAL | The notes of the parser file now describe the attached operator and the prefix options correctly. No text states that a command after a reserved word or a leading redirection is not read, or that an attached input operator stays in the operand (F9, F10) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `qa-gates/phase-gate.P1.2027-01-01T19-04.md`, 0 findings in all three languages; the direct analyzer and formatter run of this review over the 7 changed PowerShell files found 0 findings and 0 files needing format |
| Unit tests | ✅ PASS | Remediation gate union: 1709 tests, 0 failures, 6 skipped (existing rows); Python union 23 passed. Full Pester, pytest, and Jest runs of the final pass before the cycle, 0 failures |
| Contract checks | ✅ PASS | `generate_codex_agent_variants --check`, `check_quality_tiers`, and the generation check exit 0 |
| Integration stage | N/A locally | Runs in integration CI; `codex-pretooluse-integration.Tests.ps1` is in the CI-only lane |
| Tested tree equals reviewed head | ✅ PASS | `git diff --name-only 52834a996..HEAD` lists only paths inside the feature folder |
| Full pass after the cycle | ⚠️ Noted (non-blocking) | The full suites were last run at `85b6a6360`, before the cycle. The cycle was verified by its remediation gate over the union selection, as the test cadence defines for a remediation cycle. Integration CI runs the full suites on the merged tree |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | Task checks, two preflight-fix records, four fail-before records, the gate record, and the self-review of the cycle |
| Executor deviation P1-T8 (first execution) | ⚠️ Noted (non-blocking) | Carried forward (F8). The remediation gate of the cycle states that no phase-gate script and no wrapper script started a suite |
| Process-reduction ledger | ✅ PASS | The diff changes no ledger file; the note of the first review on the DD-15 classification stands |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1206 files, 0 findings in the gate record; confirmed directly for the changed parser files, which lie below dot folders |
| Suppressions | ✅ PASS | Two attributes in the branch, each with a specific justification; the cycle added none |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, `OutputType` on the new function |
| Error handling | ✅ PASS | A record without scan text fails closed; an unmodelled prefix option before a modelled command is unresolvable |
| Correctness | ⚠️ PARTIAL | F9 and F10 in `ux-write-boundary-command.ps1` |

### Section 3B: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Black, Ruff, Pyright | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | One typed constant and one tuple entry; no suppression |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Prettier, ESLint, tsc | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | One tuple entry; no `any`, no suppression |
| Dependencies | ✅ PASS | No `package.json` or lock file change |

### Section 3D: Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Registration files | ✅ PASS | Unchanged since the first review, which found them equal to their bundle copies |
| Parity matrix and manifests | ✅ PASS | The registration, matrix, and manifest suites passed in the final pass; the dispatcher parity suite passed in the gate run |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, mirrored location, `*.Tests.ps1` | ✅ PASS | 22 new suites under `tests/scripts/claude-hooks`, `codex-hooks`, `claude-lib/ux-approval`, and `claude-runtime`; the cycle edited three of them |
| Python: pytest, mirrored location | ✅ PASS | Two tests added to `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` |
| TypeScript: Jest, mirrored location | ✅ PASS | One test added to `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` |
| Twin parity | ✅ PASS | The parser suite runs every row against both twin copies (220 tests); the parity suite compares the bytes |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `ux-write-boundary-command.ps1` (both twins), remediation gate | 100.00% each (195 of 195) | not measured by Pester |
| `UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1` | 100.00% each (70 of 70, 145 of 145) | not measured by Pester |
| `ux-write-boundary-policy.ps1` (both twins) | 100.00% each (171 of 171) | not measured by Pester |
| `enforce-orchestration-preimplementation-gate-ux-records.ps1` (both twins) | 100.00% (3 of 3) | not measured by Pester |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 95.08% (116 of 122) | not measured by Pester |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 92.91% (118 of 127) | not measured by Pester |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 94.44% (34 of 36) | not measured by Pester |
| `.claude/hooks/record-ux-approval.ps1` | 90.41% (66 of 73) | not measured by Pester |
| `.codex/hooks/record-ux-approval.ps1` | 86.08% (68 of 79) | not measured by Pester |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.77% (180 of 186) | not measured by Pester |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100.00% (191 of 191) | not measured by Pester |
| `push_down_codex_and_agents_customizations.py` | 98.23% (111 of 113) | 88.89% (16 of 18) |
| `codex-agents-customizations.ts` | 98.57% (414 of 420) | 95.95% (71 of 74) |

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS. The first row was parsed in this review from the coverage file of the remediation gate. The other rows are the figures of the final pass that the first review parsed; their files are unchanged. The coverage file now in the worktree is that of a selection run and is read for per-file figures only. Full line coverage of the parser did not reveal F9 and F10, because the missing cases are inputs and not lines.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, remediation gate union (12 files) | 1703 | 0 | 6 | 247 s |
| pytest, remediation gate union (2 files) | 23 | 0 | 0 | not recorded |
| Pester, full (final pass before the cycle) | 38207 | 0 | 19 | 610 s |
| pytest, full (final pass before the cycle) | 17816 | 0 | 7 | 206 s |
| Jest extension, full (final pass before the cycle) | 7796 | 0 | 1 | 33 s |

Per suite in the gate JUnit file: `ux-write-boundary-command.Tests.ps1` 220 tests, Claude `enforce-ux-write-boundary.Targets.Tests.ps1` 71, Codex 72, Claude `enforce-ux-write-boundary.Tests.ps1` 47, Codex 45, `ux-write-boundary.Parity.Tests.ps1` 89; 0 failures in each.

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| Direct analyzer and formatter, 7 changed PowerShell files | 0 findings, 0 files needing format | this review, Appendix B |
| Black, Ruff, Pyright | 0 findings | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| Harness generation check | no drift | this review, Appendix B |

The remediation gate ran on commit `52834a996`. `git diff --name-only 52834a996..HEAD` lists only paths inside the feature folder, so the tested tree equals the reviewed head outside that folder.

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local evidence: the final QA loop of stamp `18-02` for repository-wide figures, and the remediation gate of cycle 1 for the changed files. Integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite final-QC artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| `poshqc / PowerShell QC` | pass | 97.18% line, 0 failed of 38226 (final pass); 0 failed of 1709 (gate) | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/pester-final.2027-01-01T18-02.md`, `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the hook suites of the gate union | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/phase-gate.P1.2027-01-01T19-04.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.74% line, 92.88% branch | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/pytest-final.2027-01-01T18-02.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.78% line, 95.39% branch | `7a58c709d14858ceedfae24dfad1ea4f89e6ab50` | `qa-gates/final-qc-static-typescript.2027-01-01T18-02.md`, `qa-gates/jest-extension-final.2027-01-01T18-02.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F9 and F10: Bash write forms with a literal target that the parser does not see or reads with a wrong path (remediation required; `remediation-inputs.2027-01-01T19-09.md`).
- F3 to F8, F11, and F12: non-blocking observations in `code-review.2027-01-01T19-09.md`.
- AC-59 to AC-62 of `spec.md` and the last criterion of `user-story.md` are pending integration CI.
- The two live-session checks of DD-13 are unverified by design (`other/live-session-verification.2027-01-01T18-05.md`); the spec states that they are not a completion condition.
- The probes of this review call the parser function. The entry hooks build the Bash targets of a call from that function only (`enforce-ux-write-boundary.ps1`, line 156), so an input with no target and no unresolvable record gives no decision; the entry hooks were not run on the forms of F9 and F10.
- The first review did not probe the forms of F9 and F10, so its statement that AC-35 lacked only the forms of F1 and F2 was incomplete.

### Approved Exceptions

None granted by this review. Owner decision D3 (recorded in `spec.md`) accepted the `UserPromptExpansion` capture event and hand-written registrations.

### Removed/Skipped Tests

No test file and no test row was removed. Skipped counts of the full runs equal the Phase 0 baselines (19 Pester, 7 pytest, 1 Jest). The six skipped rows of the gate union are existing rows of `PreToolUseDispatch.Parity.Tests.ps1`.

## 9. Summary of Changes

The branch adds a receipt library of two PowerShell modules with two stored copies, a capture hook per runtime, a write-boundary entry hook per runtime with a twin policy file and a twin command parser, a Claude hook that denies a model call of the `ux-approve` skill, a record-path helper dot-sourced by both preimplementation gates, the `ux-approve` skill, registrations, parity-matrix and pack-manifest entries, one virtual resource directory in the TypeScript and Python publishers, a tier entry, and 22 new test suites. Remediation cycle 1 changed the parser file (312 to 415 logical lines) and its three copies, and added rows to three suites.

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

| Area | Result |
|---|---|
| Findings F1 and F2 of the first review | Closed |
| General code change policy | PASS, with two correctness gaps (F9, F10) |
| General unit test policy | PASS, with one scenario gap (F9, F10) |
| PowerShell, Python, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |

### Recommendation

Remediate F9 and F10 before the merge into the integration branch, then re-review. Verdict: REMEDIATION_REQUIRED, full path, because the correction changes a hook decision.

## Appendix A: Test Inventory

- Pester, new: `UxApprovalReceipt`, `UxApprovalReceipt.Lookup`, `UxApprovalReceipt.ByHash`, `UxApprovalReceipt.Seam`; `record-ux-approval` and `record-ux-approval.StateAndWorktree` (Claude and Codex); `enforce-ux-write-boundary` and `enforce-ux-write-boundary.Targets` (Claude and Codex); `ux-write-boundary-policy`, `ux-write-boundary-path-match`, `ux-write-boundary-command`, `ux-write-boundary.Parity`; `enforce-ux-approve-typed-invocation`; `ux-hooks.Registration`; `ux-approve-skill-contract`; `enforce-orchestration-preimplementation-gate-ux-records` (Claude, Codex, and Parity).
- Pester, edited by cycle 1: `ux-write-boundary-command` (106 to 220 tests) and both `enforce-ux-write-boundary.Targets` suites (13 added lines each).
- Pester, edited by the first execution: the dispatch parity corpus files, the gate parity cases, the gate suite, the two dependency-failure suites, and three registration or identity suites.
- Pytest: `test_push_down_codex_and_agents_virtual_paths.py` (two tests added).
- Jest: `codex-agents-customizations.test.ts` (one test added).

## Appendix B: Toolchain Commands Reference

```text
# Review commands (item worktree named by absolute path)
git diff --stat ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9..HEAD
git diff --name-only 81b658230..HEAD
git diff --name-only 52834a996..HEAD
python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
Invoke-ScriptAnalyzer -Path <each of 7 changed files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
Invoke-Formatter -ScriptDefinition <text of each of 7 changed files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
sha256sum <the four copies of ux-write-boundary-command.ps1>
```

No test suite was run by this review. The coverage and JUnit files of the remediation gate were present in the item worktree and were parsed.

Parser probes (PowerShell 7; `hook-command-scanner.ps1`, `ux-write-boundary-command.ps1`, and for the last table `ux-write-boundary-policy.ps1` dot-sourced from `.claude/hooks`; `Read-CommandLineSegment` then `Get-UxWriteBoundaryCommandTarget`, working directory `/fixture/root`; no repository file written).

Forms of F1 and F2, now correct:

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `echo x>src/main/a.ts` | `src/main/a.ts` | none | none |
| `echo fixture>>src/main/a.ts` | `src/main/a.ts` | none | none |
| `echo x&>src/main/a.ts`, `echo x 2>src/main/a.ts` | `src/main/a.ts` | none | none |
| `echo "a>b"`, `echo 'a>b'`, `echo a\>b`, `echo x>&2` | none | none | none |
| `echo x>$F` | none | `$F` (variable) | none |
| `rm src/main/a.ts>/dev/null 2>&1` | `/dev/null`, `src/main/a.ts` | none | none |
| `env -u FOO touch src/main/a.ts`, `env -u FOO rm -rf src/main` | the operand | none | none |
| `sudo -u bob rm -rf src/main`, `time -p rm src/main/a.ts` | the operand | none | none |
| `sudo -E env -u X rm src/main/a.ts` | `src/main/a.ts` | none | none |
| `env -C /tmp rm a.ts` | none | `a.ts` (relative-after-cd) | none |
| `env -S "rm src/main/a.ts"`, `sudo -Z rm src/main/a.ts`, `sudo -nu bob rm src/main/a.ts` | none | the option | none |
| `env -u FOO cat src/main/a.ts`, `env -u VIRTUAL_ENV poetry run pytest`, `command -v rm` | none | none | none |
| `env -u FOO bash -c "rm x"` | none | none | inline-program |

Forms of F9 (no output where a target is expected):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `if [ -f x ]; then rm src/main/a.ts; fi` | none | none | none |
| `for f in a; do rm src/main/a.ts; done` | none | none | none |
| `while true; do touch src/main/a.ts; done` | none | none | none |
| `if rm src/main/a.ts; then echo; fi` | none | none | none |
| `! rm src/main/a.ts` | none | none | none |
| `else rm src/main/a.ts`, `elif rm src/main/a.ts`, `until touch src/main/a.ts`, `then mkdir src/main/x`, `do cp a src/main/b`, `do tee src/main/a.ts` | none | none | none |
| `>/dev/null rm -rf src/main`, `2>/dev/null rm -rf src/main` | `/dev/null` only | none | none |
| `if true; then echo x>src/main/a.ts; fi` (for comparison) | `src/main/a.ts` | none | none |
| `{ rm src/main/a.ts; }`, `(rm src/main/a.ts)`, `true && rm src/main/a.ts`, `case x in a) rm src/main/a.ts;; esac` (for comparison) | `src/main/a.ts` | none | none |

Forms of F10 (wrong operand, or no target):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `cat > src/main/a.ts<<EOF` with a body | `src/main/a.ts<<EOF` | none | none |
| `cat>src/main/a.ts<<EOF` with a body | `src/main/a.ts<<EOF` | none | none |
| `cat >src/main/a.ts<in` | `src/main/a.ts<in` | none | none |
| `tee src/main/a.ts<<<x` | `src/main/a.ts<<<x` | none | none |
| `tee src/main/a.ts <<<x` | `src/main/a.ts`, `<<<x` | none | none |
| `echo x >&src/main/a.ts`, `echo x>&src/main/a.ts` | none | none | none |
| `cat > src/main/a.ts <<EOF` with a body (for comparison) | `src/main/a.ts` | none | none |
| `cat <<EOF>src/main/a.ts` with a body (for comparison) | none | `src/main/a.ts` (substitution) | none |

Path match of the wrong operand (`Test-UxWriteBoundaryPathMatch`):

| Pattern | `src/main/a.ts<<EOF` | `src/main/a.ts` |
|---|---|---|
| `src/main/**` | True | True |
| `src/main/*.ts` | False | True |
| `src/main/a.ts` | False | True |
| `**/*.ts` | False | True |

Other observations (F11, F12):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `timeout 5 rm src/main/a.ts`, `nice -n 5 rm src/main/a.ts`, `exec rm src/main/a.ts`, `eval rm src/main/a.ts` | none | none | none |
| `echo x>src/main/a\ b.ts` | `src/main/a\` | none | none |
| `[[ a > b ]]` | `b` | none | none |
| `echo $((1>0))` | `0` | none | none |
| `echo x #>src/main/a.ts` | `src/main/a.ts` | none | none |
