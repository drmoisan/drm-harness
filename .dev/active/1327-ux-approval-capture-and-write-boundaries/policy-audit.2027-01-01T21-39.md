# Policy Compliance Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f` of `origin/epic/ux-gated-workflow-integration` and reviewed head `b1a4652fa032ae81b19752e8589db5599ce4c26b`; the diff between them lists the changed files (219 files, 24,078 insertions, 395 deletions; 90 files outside the feature folder). This is the third review, after remediation cycle 2; the previous review sets carry the stamps `2027-01-01T18-12` and `2027-01-01T19-09`.

Evidence file names below are relative to `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, in `baseline/`, `qa-gates/`, `regression-testing/`, `remediation-baseline/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 63 files (bundle copies included) | 40768 tests (confirmation pass on `68a0ce773`) | ✅ 40749 pass, 0 fail, 19 skipped | 97.18% lines (53978 of 55543) | 97.27% lines (57438 of 59053) | 86.08% lines (lowest new file); parser twins 100.00% (226 of 226) |
| Python | 2 files | 17963 tests | ✅ 17956 pass, 0 fail, 7 skipped | 96.74% lines, 92.88% branches | 96.77% lines, 92.94% branches | 98.23% lines, 88.89% branches (the one changed production file) |
| TypeScript | 2 files | 7921 tests | ✅ 7920 pass, 0 fail, 1 skipped | 97.78% lines, 95.39% branches | 97.79% lines, 95.41% branches | 98.57% lines, 95.94% branches (the one changed production file) |
| JSON, TOML, YAML | 13 files | N/A | ✅ parsed by the registration, parity, and manifest tests | N/A (configuration files) | N/A (configuration files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T10-21.md`
- PowerShell post-change coverage artifact: `qa-gates/confirmation-pester.2027-01-01T21-26.md` and `artifacts/pester/powershell-coverage.xml` of that full run (parsed in this review)
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T10-21.md`
- Python post-change coverage artifact: `qa-gates/confirmation-pytest.2027-01-01T21-26.md` and `artifacts/python/lcov.info`
- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T10-21.md`
- TypeScript post-change coverage artifact: `qa-gates/confirmation-jest-extension.2027-01-01T21-26.md` and `extensions/drm-harness/coverage/lcov.info` (written by the selection run of the first review)
- Per-language comparison summary: section 1.2.1 of this audit and `qa-gates/confirmation-comparison.2027-01-01T21-26.md`

---

## Executive Summary

Remediation cycle 2 closed findings F9 and F10 of the second review. A modelled write command after a shell reserved word or a leading redirection is read, an input operator ends an operand, and `>&` with a file name yields its target. The full confirmation pass on `68a0ce773` reports 0 failures in the three suites, repo-wide coverage above the Phase 0 baseline in every language, and 100.00% line coverage of the parser twins. The branch meets the toolchain, coverage, file-size, suppression, evidence-location, mirror, generation, and test-hygiene policies. The merge of the integration branch (`a92222af0`) and the cherry-picked comment change (`fc4a29d38`) were reviewed and are correct.

This review probed the parser by input class with about 250 command texts (Appendix B). One class that no earlier review and no executor probe covered returns no result: a modelled write command with a literal operand inside a double-quoted command substitution, for example `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"` or an `echo` whose quoted substitution pipes into `tee src/main/a.ts`. The parser returns no target, no unresolvable record, and no uncovered form, so the boundary hook gives no output and the write proceeds before its gate. The unquoted spelling of the same commands is read. Neither the spec, the skill, nor the hook help lists this form as a limit. It is recorded as finding F13 against acceptance criterion AC-35. The overall status is partially compliant.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file

**Review method:** the scope is the full diff against the merge base. Outside the feature folder, the head differs from the second-review head `7a58c709d` in 18 files: the parser file and its three copies, three test suites, the two Codex gate copies (`fc4a29d38`), and nine files that the merge `a92222af0` changed on the integration side (both `core.json` manifests, `quality-tiers.yml`, the four brief copies, and the two Claude gate copies). The changed-file set outside the feature folder is the same 90 paths as in the second review. The current parser file was read in full. Findings and verdicts of the earlier reviews for unchanged files were carried forward after confirming that the files are unchanged. The Pester coverage and JUnit files of the confirmation pass were parsed directly and reproduce the executor figures. The 27 rows of the cycle 2 inventory and the four rows of the extra probes were searched for in the test sources.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the validated review of stamp `2027-01-01T19-09` in the same folder.

**Assumptions:** the review artifact set uses the stamp `2027-01-01T21-39`, read from the host clock with `date -u`. The integration branch has advanced to `76cdf2157` since the merge `a92222af0`; the audit uses the merge base `1c48c57cf` that `artifacts/pr_context.summary.txt` states.

## Rejected Scope Narrowing

None. The caller supplied the base, the head, and six review tasks, asked that no test suite be run, and did not narrow the scope. Coverage artifacts of the full confirmation pass exist for all three languages, so no re-run was needed. The review covers the full diff against the merge base.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>` exited 0. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

## Process Deviations Recorded for Owner Review

Source: `other/orchestrator-deviations.2027-01-01T20-59.md`. None of the three was approved by the coordinator or the owner.

| Id | Deviation | Effect on branch content or evidence | Disposition in this review |
|---|---|---|---|
| DEV-1 | First execution run: the Phase 1 gate unit stage was started through a wrapper script after the preimplementation gate refused the direct command | None on the reviewed head. The full suites were run through the launcher in the final pass at `85b6a6360` and again in the confirmation pass at `68a0ce773` | Non-blocking; for owner review |
| DEV-2 | First execution run: two commit subjects were re-issued without test-tool words after a refusal | None. The committed content is the same | Non-blocking; for owner review |
| DEV-3 | Cycle 2: the executor delivered a second report in which a matched word of two quoted refusal codes was respelled after the stop hook refused the first report | None on the branch content. This review checked the content independently: `git diff 7a58c709d HEAD` outside the feature folder lists the 18 files named in the review method and nothing else; the four parser copies have one SHA-256; the JUnit and coverage files of the confirmation pass reproduce the recorded figures | Non-blocking; for owner review. The respelling is a departure from the rule on refused actions and is a matter for the owner, not a defect of the branch |

The confirmation pass records three further hook refusals and states for each that the refused action was not repeated in another form (`qa-gates/confirmation-comparison.2027-01-01T21-26.md`, `## Hook refusals in this pass`). The branch content and its evidence are reliable for this review.

Hook refusals in this review are listed in Appendix B.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | Fixture factories build new stores and harnesses per test; the suites pass in four parallel workers |
| Isolation | ✅ PASS | Each table row exercises one rule, boundary, or reason code |
| Fast execution | ✅ PASS | Full Pester run 655 s over four workers for 40768 tests |
| Determinism | ✅ PASS | Clock, profile path, file existence, byte reader, directory lister, and writer are injected seams; the rows of the cycle are pure table rows |
| Readability | ✅ PASS | Test names carry the acceptance-criterion number and match the plan inventories |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/`; `remediation-baseline/baseline-citation.2027-01-01T19-43.md` for the cycle |
| No regression on changed lines | ✅ PASS | Parser twins 195 of 195 before the cycle and 226 of 226 after; no changed file is below its baseline figure |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 96.83% (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line | ✅ PASS | Lowest `.codex/hooks/record-ux-approval.ps1`, 86.08% (68 of 79); PowerShell has no branch gate |
| Repo-wide thresholds | ✅ PASS | PowerShell 97.27% line; Python 96.77% line and 92.94% branch; TypeScript 97.79% line and 95.41% branch, all from the full confirmation pass |
| Coverage exclusions | ✅ PASS | No coverage configuration file is in the diff; no `vendored-coverage-exemptions.json` and no `.push-down-manifest.json` change |
| Every-file comparison for Pester and Jest | ⚠️ Noted (non-blocking) | Not computed in the confirmation pass (`qa-gates/confirmation-comparison.2027-01-01T21-26.md`, `## Limits`). See the paragraph after this table |
| Fail-before evidence of the cycle | ✅ PASS | Three records under `regression-testing/` with the stamps `19-47`, `19-51`, and `19-54`; every case named there passes in the confirmation run |
| Scenario completeness | ⚠️ PARTIAL | The cycle added rows for every class of its class table. No row places a modelled command inside a double-quoted command substitution (F13) |

Every-file comparison: the coverage policy sets three obligations, namely the repo-wide threshold per language, the threshold for each new and each modified file, and no regression on changed lines. All three are met and recorded: the repo-wide figures of each language, the per-file figures of all 15 changed PowerShell production files, of the one changed Python file, and of the one changed TypeScript file. A comparison of files that the branch does not change is not a policy obligation. It was made over every file at the previous final pass (`85b6a6360`), the cycle changed only the parser copies among production files, the pytest comparison over every file was computed again, and the repo-wide figures rose. The gap is therefore not a finding.

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.27% lines. Change: +0.08 points (97.1824% to 97.2652%). New/changed-code coverage: 86.08% to 100.00% lines over 13 new files; parser twins 100.00% (226 of 226); gate hooks 96.83% and 100.00%. Disposition: PASS. Evidence: `qa-gates/confirmation-pester.2027-01-01T21-26.md`, confirmed from `artifacts/pester/powershell-coverage.xml` (57438 of 59053 lines; 0 missed and 226 covered lines for each twin).
- Python: Baseline: 96.74% lines, 92.88% branches -> Post-change: 96.77% lines, 92.94% branches. Change: +0.03 and +0.07 points. New/changed-code coverage: 98.23% lines, 88.89% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/confirmation-pytest.2027-01-01T21-26.md`.
- TypeScript: Baseline: 97.78% lines, 95.39% branches -> Post-change: 97.79% lines, 95.41% branches. Change: +0.01 and +0.02 points. New/changed-code coverage: 98.57% lines, 95.94% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/confirmation-jest-extension.2027-01-01T21-26.md`.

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
| No temporary file, no system clock, no environment variable | ✅ PASS | The rows of the cycle are command texts passed to pure functions |
| Test location | ✅ PASS | Tests mirror the source tree under `tests/scripts/` and `extensions/drm-harness/test/` |
| Fixture labeling | ✅ PASS | The added rows use `fixture` names and synthetic paths |
| Existing rows kept | ✅ PASS | The test diff since `7a58c709d` adds 130 lines and removes none |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `qa-gates/self-review.2027-01-01T20-47.md` |
| Requirement Test Inventory | ✅ PASS | Cycle 2 plan: 27 rows (R-001 to R-027). Every `It` name and every row label of the inventory, and the four rows of `other/extra-probes.2027-01-01T20-15.md`, were found in the test sources (74 strings searched, none missing). The four suites that hold them report 0 failures in the JUnit file of the confirmation pass (282, 109, 110, and 89 tests). The inventories have no row for the form of F13, which is a gap of the inventories and not a failing row |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md`, `user-story.md`, `plan.2026-12-30T20-18.md`, `remediation-plan.2027-01-01T18-12.md`, and `remediation-plan.2027-01-01T19-09.md` (every task checked) |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ⚠️ Noted (non-blocking) | The parser is correct for the forms probed, but `Get-UxWriteBoundaryCommandTarget` is now 186 lines with dense regular expressions; see the code review |
| Reusability | ⚠️ PARTIAL | Three private helpers are duplicated between the two receipt modules (F4, Minor, non-blocking, carried forward) |
| Extensibility | ✅ PASS | Prefix words, reserved words, and option tables are script-scope data |
| Separation of concerns | ✅ PASS | The parser reads nothing; it calls one pure scanner function that every caller loads first |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 588 logical lines; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines |
| Bundle mirrors and twins | ✅ PASS | The four copies of the parser file have one SHA-256 (`e291895e0009…`), 479 logical lines each; the four brief copies have one SHA-256; each preimplementation-gate file equals its bundle copy |
| Generated files | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check` reports no drift in `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| Tier classification | ✅ PASS | `quality-tiers.yml` classifies `.claude/lib/ux-approval` as T3 and keeps the `.claude/lib/ux-evidence` entry of the integration side; `check_quality_tiers` exit 0 (44 entries) |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs; comment-based help on each function |
| Limit statements | ⚠️ PARTIAL | The notes of the parser file describe the rules of cycle 2 correctly. No text states that a command inside a double-quoted command substitution is not read (F13) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `qa-gates/confirmation-static.2027-01-01T21-26.md`, 0 findings in all three languages on `68a0ce773`. The seven cycle files, which lie below dot folders or are test files, were checked by path after each task (`qa-gates/self-review.2027-01-01T20-47.md`, `other/extra-probes.2027-01-01T20-15.md`). A direct analyzer run of this review was refused by a hook and was not repeated (Appendix B) |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs of the confirmation pass, 0 failures |
| Contract checks | ✅ PASS | `generate_codex_agent_variants --check`, `check_quality_tiers`, and the generation check exit 0 |
| Integration stage | N/A locally | Runs in integration CI |
| Tested tree equals reviewed head | ✅ PASS | `git diff --name-only 68a0ce773..HEAD` lists only paths inside the feature folder |
| One full confirmation pass | ✅ PASS | Every stage exited 0 on the first attempt on `68a0ce773`, after the merge `a92222af0` and commit `fc4a29d38` |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | Task checks, fail-before records, the gate record, the extra-probe record, the integration-sync record, the deviation record, and the self-review of the cycle |
| Executor deviations | ⚠️ Noted (non-blocking) | DEV-1 to DEV-3; see `## Process Deviations Recorded for Owner Review` |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1264 files, 0 findings in the confirmation record; the cycle files were checked by path |
| Suppressions | ✅ PASS | The cycle added none |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, `OutputType` |
| Error handling | ✅ PASS | An unmodelled prefix option, a directory option, the clobber operator, a group or a brace beside a modelled command, and a record without scan text fail closed |
| Correctness | ⚠️ PARTIAL | F13 in `ux-write-boundary-command.ps1` |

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
| Parity matrix and manifests | ✅ PASS | Both `core.json` files parse, hold no duplicate path, and keep the entries of both merge sides; the registration, matrix, and manifest suites passed in the confirmation pass |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, mirrored location, `*.Tests.ps1` | ✅ PASS | 22 new suites under `tests/scripts/claude-hooks`, `codex-hooks`, `claude-lib/ux-approval`, and `claude-runtime`; the cycle edited three of them |
| Python: pytest, mirrored location | ✅ PASS | Two tests added to `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` |
| TypeScript: Jest, mirrored location | ✅ PASS | One test added to `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` |
| Twin parity | ✅ PASS | The parser suite runs every row against both twin copies (282 tests); the parity suite compares the bytes |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `ux-write-boundary-command.ps1` (both twins) | 100.00% each (226 of 226) | not measured by Pester |
| `UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1` | 100.00% each (70 of 70, 145 of 145) | not measured by Pester |
| `ux-write-boundary-policy.ps1` (both twins) | 100.00% each (171 of 171) | not measured by Pester |
| `enforce-orchestration-preimplementation-gate-ux-records.ps1` (both twins) | 100.00% (3 of 3) | not measured by Pester |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 95.08% (116 of 122) | not measured by Pester |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 92.91% (118 of 127) | not measured by Pester |
| `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | 94.44% (34 of 36) | not measured by Pester |
| `.claude/hooks/record-ux-approval.ps1` | 90.41% (66 of 73) | not measured by Pester |
| `.codex/hooks/record-ux-approval.ps1` | 86.08% (68 of 79) | not measured by Pester |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 96.83% (183 of 189) | not measured by Pester |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | 100.00% (192 of 192) | not measured by Pester |
| `push_down_codex_and_agents_customizations.py` | 98.23% (111 of 113) | 88.89% (16 of 18) |
| `codex-agents-customizations.ts` | 98.57% (414 of 420) | 95.94% (71 of 74) |

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS. The PowerShell rows were parsed in this review from `artifacts/pester/powershell-coverage.xml`, which is the file of the full confirmation run (its total, 57438 of 59053, equals the recorded repo-wide figure). The Python and TypeScript rows are the figures of the confirmation records. Full line coverage of the parser did not reveal F13, because the missing case is an input and not a line.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full (confirmation pass on `68a0ce773`) | 40749 | 0 | 19 | 655 s |
| pytest, full (confirmation pass) | 17956 | 0 | 7 | 136 s |
| Jest extension, full (confirmation pass) | 7920 | 0 | 1 | 74 s |

Per suite in the JUnit file of the confirmation pass: `ux-write-boundary-command.Tests.ps1` 282 tests, Claude `enforce-ux-write-boundary.Targets.Tests.ps1` 109, Codex 110, `ux-write-boundary.Parity.Tests.ps1` 89; 0 failures in each. The file reports 40768 tests, 0 failures, 0 errors.

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| Black, Ruff, Pyright | 0 findings | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| Harness generation check, quality tiers, Codex variants | no drift | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| Parse check of the Codex gate file after `fc4a29d38` | 0 parse errors | this review, Appendix B |

The confirmation pass ran on commit `68a0ce773`. `git diff --name-only 68a0ce773..HEAD` lists only paths inside the feature folder, so the tested tree equals the reviewed head outside that folder.

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local evidence of the full confirmation pass. Integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite confirmation artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| `poshqc / PowerShell QC` | pass | 97.27% line, 0 failed of 40768 | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-pester.2027-01-01T21-26.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the hook suites of the full run | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-pester.2027-01-01T21-26.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-static.2027-01-01T21-26.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.77% line, 92.94% branch | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-pytest.2027-01-01T21-26.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.79% line, 95.41% branch | `b1a4652fa032ae81b19752e8589db5599ce4c26b` | `qa-gates/confirmation-static.2027-01-01T21-26.md`, `qa-gates/confirmation-jest-extension.2027-01-01T21-26.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F13: a modelled write command with a literal operand inside a double-quoted command substitution is not seen (remediation required; `remediation-inputs.2027-01-01T21-39.md`).
- F3 to F8, F11 (narrowed), F12 (narrowed), F14, and F15: non-blocking observations in `code-review.2027-01-01T21-39.md`.
- AC-59 to AC-62 of `spec.md` and the last criterion of `user-story.md` are pending integration CI.
- The two live-session checks of DD-13 are unverified by design (`other/live-session-verification.2027-01-01T18-05.md`); the spec states that they are not a completion condition.
- The probes of this review call the parser function. The entry hooks build the Bash targets of a call from that function only (`enforce-ux-write-boundary.ps1`, line 156), so an input with no target and no unresolvable record gives no decision; the entry hooks were not run on the form of F13.
- The first and second reviews did not probe a command inside a quoted substitution, so their statements on AC-35 were incomplete in that class.
- Not probed in this review: a second batch of about 100 forms (scanner state after quoted text, parameter expansions, and arithmetic before a later command; four wrapper-option rows) was refused by hooks and was not repeated (Appendix B). The group-redirection rows of that batch were probed in a later, smaller call.

### Approved Exceptions

None granted by this review. Owner decision D3 (recorded in `spec.md`) accepted the `UserPromptExpansion` capture event and hand-written registrations.

### Removed/Skipped Tests

No test file and no test row was removed. Skipped counts of the full runs equal the Phase 0 baselines (19 Pester, 7 pytest, 1 Jest).

## 9. Summary of Changes

The branch adds a receipt library of two PowerShell modules with two stored copies, a capture hook per runtime, a write-boundary entry hook per runtime with a twin policy file and a twin command parser, a Claude hook that denies a model call of the `ux-approve` skill, a record-path helper dot-sourced by both preimplementation gates, the `ux-approve` skill, registrations, parity-matrix and pack-manifest entries, one virtual resource directory in the TypeScript and Python publishers, a tier entry, and 22 new test suites. Remediation cycle 2 changed the parser file (415 to 479 logical lines) and its three copies and added rows to three suites. The branch also holds a merge of the integration branch and one cherry-picked comment change to the Codex preimplementation gate.

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

| Area | Result |
|---|---|
| Findings F9 and F10 of the second review | Closed |
| General code change policy | PASS, with one correctness gap (F13) |
| General unit test policy | PASS, with one scenario gap (F13) |
| PowerShell, Python, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |
| Merge `a92222af0` and commit `fc4a29d38` | Correct |
| Process deviations DEV-1 to DEV-3 | Non-blocking; for owner review |

### Recommendation

Remediate F13 before the merge into the integration branch, then re-review. Verdict: REMEDIATION_REQUIRED, full path, because the correction changes a hook decision. This is the third review; one remediation attempt remains.

## Appendix A: Test Inventory

- Pester, new: `UxApprovalReceipt`, `UxApprovalReceipt.Lookup`, `UxApprovalReceipt.ByHash`, `UxApprovalReceipt.Seam`; `record-ux-approval` and `record-ux-approval.StateAndWorktree` (Claude and Codex); `enforce-ux-write-boundary` and `enforce-ux-write-boundary.Targets` (Claude and Codex); `ux-write-boundary-policy`, `ux-write-boundary-path-match`, `ux-write-boundary-command`, `ux-write-boundary.Parity`; `enforce-ux-approve-typed-invocation`; `ux-hooks.Registration`; `ux-approve-skill-contract`; `enforce-orchestration-preimplementation-gate-ux-records` (Claude, Codex, and Parity).
- Pester, edited by cycle 2: `ux-write-boundary-command` (220 to 282 tests) and both `enforce-ux-write-boundary.Targets` suites (71 to 109 and 72 to 110 tests).
- Pytest: `test_push_down_codex_and_agents_virtual_paths.py` (two tests added).
- Jest: `codex-agents-customizations.test.ts` (one test added).

## Appendix B: Toolchain Commands Reference

```text
# Review commands (item worktree named by absolute path)
git diff --shortstat 1c48c57cf..HEAD
git diff --name-status 1c48c57cf..HEAD
git diff --stat 7a58c709d HEAD -- <the 90 changed paths outside the feature folder>
git show --remerge-diff a92222af0
git diff --stat 1c48c57cf a92222af0 -- <named files>     # result against the integration side
git diff --stat f8c1ac23e a92222af0 -- <named files>     # result against the branch side
git show fc4a29d38
python3 -m scripts.dev_tools.validate_evidence_locations --root <item worktree>
sha256sum <the four parser copies, the four brief copies, each gate file and its bundle copy>
@(Get-Content -LiteralPath <file>).Count                  # logical line counts
[System.Management.Automation.Language.Parser]::ParseFile(<Codex gate file>)
pwsh -NoProfile -File <scratch>/probe.ps1 -HookDir .claude/hooks -CaseFile <case file>
```

No test suite was run by this review. The coverage and JUnit files of the confirmation pass were present in the item worktree and were parsed.

### Hook refusals in this review

1. A Bash call that wrote a second probe case file of about 100 command texts through a heredoc and ran the probe was refused with `PROMOTION_MCP_ONLY_BLOCKED`, `PR_AUTHOR_SKILL_BLOCKED`, `PREIMPLEMENTATION_GATE_BLOCKED`, `EPIC_MERGE_GATE_BLOCKED`, `EPIC_WORKTREE_REMOVAL_BLOCKED`, and `PARALLEL_WORKTREE_REMOVAL_BLOCKED` (the case text held unbalanced quotes and command words that the gates read as commands). The call was not repeated in another form. Those forms are listed under Identified Gaps as not probed.
2. A Bash call with a directory change before a file print was refused by the command-shape hook. The same command was run without the directory change, which is the form the refusal names.
3. A Bash call that printed the five confirmation records in a loop was refused with `PREIMPLEMENTATION_GATE_BLOCKED`. The five files were then read with the Read tool, which is the form that `.claude/rules/bash-command-shape.md` names for reading a file.
4. A Bash call that ran `Invoke-ScriptAnalyzer` and `Invoke-Formatter` over six cycle files was refused with the same six codes as item 1 (`TARGET_WORKTREE_NOT_DERIVABLE`). The call was not repeated. The static result for those files rests on the executor records named in section 2.5.

### Parser probes

PowerShell 7; `hook-command-scanner.ps1` and `ux-write-boundary-command.ps1` dot-sourced from `.claude/hooks` of the item worktree; `Read-CommandLineSegment -CommandText <text>` passed to `Get-UxWriteBoundaryCommandTarget -Cwd /w -ProfilePath /home/u`. Paths are synthetic fixtures. About 250 texts in five groups. "none" means no target, no unresolvable record, and no uncovered form.

Forms of F9 and F10, now correct:

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `if [ -f x ]; then rm src/a.ts; fi`, `for f in a; do rm src/a.ts; done`, `while :; do touch src/a.ts; done`, `until rm src/a.ts; do :; done` | `src/a.ts` | none | none |
| `if ! rm src/a.ts; then echo; fi`, `! rm src/a.ts`, the `else` and `elif` forms, `select x in a; do rm src/a.ts; done` | `src/a.ts` | none | none |
| `then sudo rm src/a.ts`, `do env -u N rm src/a.ts`, `sudo -E env A=1 nice rm src/a.ts` | `src/a.ts` | none | none |
| `>/dev/null rm -rf src/main`, `2>/dev/null rm -rf src/main` | `/dev/null`, `src/main` | none | none |
| `</dev/null rm src/a.ts` | `src/a.ts` | none | none |
| `cat > src/a.ts<<EOF` with a body, `cat >src/a.ts<in`, `cat<in>src/a.ts`, `tee src/a.ts<<<x`, `tee src/a.ts <<<x`, `tee src/a.ts <<< "x y"` | `src/a.ts` | none | none |
| `echo x >&src/a.ts`, `echo x >& src/a.ts`, `echo x>&src/a.ts` | `src/a.ts` | none | none |
| `echo x >&2`, `echo x 1>&2`, `echo x >&-`, `echo x >&3` | none | none | none |
| `for f in rm src/a.ts; do :; done`, `command -v rm`, `ls`, `cat`, `grep rm src/a.ts` | none | none | none |

Command position, other rows:

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `{ rm src/a.ts; }`, `(rm src/a.ts)`, `f() { rm src/a.ts; }`, `function f { rm src/a.ts; }`, `time { rm src/a.ts; }`, `coproc rm src/a.ts` | `src/a.ts` | none | none |
| `case x in a) rm src/a.ts;; esac`; a `case` with `(a)` and two-pattern branches | each operand | none | none |
| `true && rm src/a.ts`, `rm` after the or-list operator, `[[ -f x ]] && rm`, `((x)) && rm`, `true;rm src/a.ts`, `if true;then rm src/a.ts;fi` | `src/a.ts` | none | none |
| `tee src/a.ts` after a pipe, after the both-streams pipe, and after a pipe with no space | `src/a.ts` | none | none |
| `sleep 1 & rm src/a.ts`, `rm src/a.ts &`, `cmd >&2 & rm src/a.ts`, `cmd 2>&1 & rm src/a.ts`, `nohup rm src/a.ts &` | `src/a.ts` | none | none |
| `"rm" src/a.ts`, `'rm' src/a.ts`, `r\m src/a.ts`, `\rm src/a.ts`, `/bin/rm src/a.ts`, `./rm src/a.ts`, a tab after `rm` | `src/a.ts` | none | none |
| `time`, `time -p`, `command`, `command -p`, `exec`, `nice`, `nice -n 5`, `env FOO=1`, `env -i`, `env -u X`, `sudo -u root`, `sudo --`, `A=1 B=2` before `rm src/a.ts` | `src/a.ts` | none | none |
| `x=$(rm src/a.ts)`, `echo $(echo y >src/a.ts)`, `echo <(rm src/main/a.ts)`, `echo ${x:-$(rm src/main/a.ts)}` | the operand | none | none |
| ``echo `rm src/a.ts` `` | none | `rm` operand (substitution) | none |
| `bash -c 'rm src/a.ts'`, `sudo sh -c "rm src/a.ts"` | none | none | inline-program |
| `xargs rm src/a.ts` | none | none | xargs |
| a line feed between commands; `if x`, `then`, `rm src/a.ts`, `fi` on four lines; a line continuation after `rm`, inside `rm`, and between operands | each operand | none | none |
| a heredoc body that holds `rm src/zzz` and `body > src/yyy` after `cat > src/a.ts <<EOF` | `src/a.ts` only | none | none |
| `python3 - <<'PY'` with a body | none | none | script-file |
| `# rm src/a.ts`, `echo "rm src/a.ts"`, `echo 'x > src/a.ts'`, `then`, `fi` | none | none | none |

Form of F13 (no output where a target or an unresolvable record is expected):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `echo "$(rm src/a.ts)"` | none | none | none |
| `x="$(touch src/a.ts)"` | none | none | none |
| `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"` | none | none | none |
| `x="$(cp a.ts src/main/a.ts)"`, `x="$(mv src/main/a.ts b.ts)"`, `x="$(sed -i s/a/b/ src/main/a.ts)"` | none | none | none |
| `echo "out: $(...)"` whose substitution pipes `echo y` into `tee src/main/a.ts` | none | none | none |
| `echo "out: $(echo y > src/main/a.ts)"` | none | none | none |
| `echo "a $(rm src/main/a.ts) b" && true` | none | none | none |
| ``echo "`rm src/main/a.ts`"``, ``x="`touch src/main/a.ts`"`` | none | none | none |
| `cat <<< "$(touch src/main/a.ts)"` | none | none | none |
| `x=$(mkdir -p src/main/n && cd src/main/n && pwd)` (unquoted, for comparison) | `src/main/n` | none | none |
| `echo "$(date)" > src/main/a.ts` (for comparison) | none | `src/main/a.ts` (substitution) | none |
| `echo "$(date)"` piped into `tee src/main/a.ts` (for comparison) | `src/main/a.ts` | none | none |
| `rm "src/main/$(basename x)"`, `rm "$(echo src/main/a.ts)"` (for comparison) | none | the operand (substitution) | none |
| `x="$(cat src/main/a.ts)"` (read-only; no record is correct) | none | none | none |
| `git commit -m "$(cat <<'X'` with a body that names `rm src/main/a.ts` (no record is correct) | none | none | none |

Operators and operand termination, other rows:

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `echo x>src/a.ts`, `>>`, `2>`, `1> `, `2>>`, `10>`, `&>`, `&>>`, `&> `, `<>`, `exec 3>`, `exec 3<>`, `{fd}>`, `: >`, a bare `>src/a.ts`, `A=1 >src/a.ts`, `exec >src/a.ts` | `src/a.ts` | none | none |
| `echo x 2>&1 >src/a.ts`, `echo x >src/a.ts 2>&1`, `echo x 2>&1>src/a.ts`, `echo x >src/a.ts >&2` | `src/a.ts` | none | none |
| the clobber operator before `src/a.ts`, attached and spaced | none | redirection (substitution) | none |
| `echo x > "src/a b.ts"`, `echo x >'src/a b.ts'`, `rm "src/a b.ts"`, `rm 'src/my dir/a.ts'`, `sed -i "s/a/b/" "src/a b.ts"` | the full operand | none | none |
| `echo x >src/"a".ts`, `echo x>"src/a.ts"`, `echo x>'src/a.ts'` | `src/a.ts` | none | none |
| `echo >$F`, `echo >"$F/a.ts"`, `echo x >&$F`, `echo x &>$F` | none | the operand (variable) | none |
| `echo >$(x)`, `echo >"$(x)"`, `echo x &>$(cmd)` | none | redirection (substitution) | none |
| `echo > src/*.ts`, `sed -i s/a/b/g src/*.ts` | none | the operand (glob) | none |
| `rm src/{a,b}.ts`, `tee >(cat) src/a.ts` | none | the command (substitution) | none |
| `rm $'src/a.ts'`, `rm "$HOME/x"` | none | the operand (variable) | none |
| `cd src && rm a.ts`, `cd src; touch a.ts`, `(cd src && rm a.ts)` | none | `a.ts` (relative-after-cd) | none |
| `cd src && rm /abs/a.ts` | `/abs/a.ts` | none | none |
| `rm ~/x`, `echo x >~/a.ts`, `rm ~/.claude/ux-approval/x.json` | the path under the profile | none | none |
| `rm src/a.ts>/dev/null`, `rm src/a.ts 2>/dev/null`, `rm src/a.ts &>/dev/null`, `rm src/a.ts` before an attached pipe, `rm src/a.ts&&echo ok`, `rm src/a.ts;`, `rm src/a.ts <<< x` | `src/a.ts` (and `/dev/null`) | none | none |
| `{ echo a; echo b; } > src/main/a.ts`, `( echo a ) >src/main/a.ts`, `for i in 1; do echo $i; done > src/main/a.ts`, `if true; then echo a; fi >> src/main/a.ts`, `while read l; do echo $l >> src/a.ts; done < in` | the operand | none | none |
| `echo "a > b"`, `echo a \> src/a.ts` | none | none | none |
| `echo x >&$(cmd)`, `echo x >& $(cmd)` | `cmd` | none | none |
| `echo x >src/a\ b.ts`, `echo x >src/my\ dir/a.ts` | `src/a\`, `src/my\` | none | none |
| `rm src/a\ b.ts`, `touch src/my\ dir/a.ts` | `src/a\` and `b.ts`; `src/my\` and `dir/a.ts` | none | none |
| `[[ a > b ]]`, `echo $((1>2))`, `rm src/a.ts # note` | `b`; `2`; `src/a.ts`, `#`, `note` | none | none |

Option-carried targets: 84 rows for `cp`, `mv`, `rm`, `touch`, `mkdir`, `tee`, and `sed`, all with the expected result. Examples: every `-t` and `--target-directory` spelling; `cp -S.tmp a src/a.ts` gives `src/a.ts`; `mv src/a.ts /tmp/x` gives both operands; `sed -i` in the separate, attached, clustered (`-ni`, `-Ei`, `-ie`), long, and abbreviated spellings with the script before or after the option gives the file only; `sed` without an in-place option (`-n '/i/p'`, `-e 's/-i/x/'`, `--posix`, `--quiet`, `-s`) gives none.

Outside the modelled set or outside the rule (no record; see the code review):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `timeout 5 rm src/a.ts`, `stdbuf -o0 rm`, `ionice -c3 rm`, `doas rm`, `setsid rm`, `flock x rm`, `busybox rm`, `watch rm`, `chronic rm` | none | none | none |
| `eval rm src/a.ts`, `eval "rm src/a.ts"`, `trap 'rm src/a.ts' EXIT` | none | none | none |
| `RM=rm; $RM src/a.ts` | none | none | none |
| a heredoc with an unquoted delimiter whose body holds `$(touch src/main/a.ts)` | none | none | none |
| `git rm`, `git mv`, `rmdir`, `unlink`, `truncate`, `dd of=`, `ln -sf`, `install`, `curl -o`, `chmod`, `rsync`, `patch`, `gsed -i` | none | none | none |
