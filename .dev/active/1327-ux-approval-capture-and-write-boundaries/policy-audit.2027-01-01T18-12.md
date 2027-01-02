# Policy Compliance Audit: UX approval capture and write boundaries (#1327)

**Audit Date:** 2027-01-01
**Code Under Test:** merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9` of `origin/epic/ux-gated-workflow-integration` and reviewed head `81b658230ae228e873775acba156303636e1dd5c`; the diff between them lists the changed files (168 files, 19,530 insertions, 391 deletions).

Evidence file names below are relative to `.dev/active/1327-ux-approval-capture-and-write-boundaries/evidence/`, in `baseline/`, `qa-gates/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 63 files (bundle copies included) | 38226 tests | ✅ 38207 pass, 0 fail, 19 skipped | 97.18% lines (53978 of 55543) | 97.18% lines (55223 of 56823) | 86.08% lines (lowest new file) |
| Python | 2 files | 17823 tests | ✅ 17816 pass, 0 fail, 7 skipped | 96.74% lines, 92.88% branches | 96.74% lines, 92.88% branches | 98.23% lines, 88.89% branches (the one changed production file) |
| TypeScript | 2 files | 7797 tests | ✅ 7796 pass, 0 fail, 1 skipped | 97.78% lines, 95.39% branches | 97.78% lines, 95.39% branches | 98.57% lines, 95.95% branches (the one changed production file) |
| JSON, TOML, YAML | 13 files | N/A | ✅ parsed by the registration, parity, and manifest tests | N/A (configuration files) | N/A (configuration files) | N/A |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: `baseline/pester-baseline.2027-01-01T10-21.md`
- PowerShell post-change coverage artifact: `qa-gates/pester-final.2027-01-01T18-02.md` and `artifacts/pester/powershell-coverage.xml`
- Python baseline coverage artifact: `baseline/pytest-baseline.2027-01-01T10-21.md`
- Python post-change coverage artifact: `qa-gates/pytest-final.2027-01-01T18-02.md` and `artifacts/python/lcov.info`
- TypeScript baseline coverage artifact: `baseline/jest-extension-baseline.2027-01-01T10-21.md`
- TypeScript post-change coverage artifact: `qa-gates/jest-extension-final.2027-01-01T18-02.md` and `extensions/drm-harness/coverage/lcov.info` (written by the review selection run, Appendix B)
- Per-language comparison summary: section 1.2.1 of this audit and `qa-gates/coverage-delta.2027-01-01T18-02.md`

---

## Executive Summary

The branch meets the toolchain, coverage, file-size, suppression, evidence-location, mirror, generation, and test-hygiene policies. Two defects in the Bash write-target parser require remediation: a redirection written with no space before the operator, and a modelled write command that follows a prefix word with an option, are neither denied nor reported (findings F1 and F2, `code-review.2027-01-01T18-12.md`). Both contradict acceptance criterion AC-35 and are not stated in the spec, the skill, or the enforcement limits. The overall status is partially compliant.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file

**Review method:** the Claude copies of every new production file were read in full, except `record-ux-approval.ps1` of Codex, which was not read, and `enforce-ux-write-boundary.ps1` of Codex, which was read as a difference from the Claude copy. The Pester and pytest coverage artifacts were parsed directly and reproduce the executor figures. Format, lint, and type results were read from the static artifacts; the analyzer and the formatter were additionally run directly over the 46 changed PowerShell files outside the bundle. The 208 `TEST:` rows of the plan inventory were searched for in the test sources. Thirty-one command forms were passed to the Bash write-target parser in memory (Appendix B).

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from a validated review of issue #1326 in the same tree.

**Assumptions:** the review artifact set uses the stamp `2027-01-01T18-12`, read from the host clock with `date -u` at the start of the review.

## Rejected Scope Narrowing

None. The caller supplied the base, the head, and the run facts, and did not narrow the scope. The review covers the full diff against the merge base.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root .` exited 0 in the item worktree. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | Fixture factories build new stores and harnesses per test; the suites pass in four parallel workers |
| Isolation | ✅ PASS | Each table row exercises one rule, boundary, or reason code |
| Fast execution | ✅ PASS | The full Pester run of 38226 tests took 610 s over four workers |
| Determinism | ✅ PASS | Clock, profile path, file existence, byte reader, directory lister, and writer are injected seams |
| Readability | ✅ PASS | Test names carry the acceptance-criterion number and match the plan inventory |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/` |
| No regression on changed lines | ✅ PASS | Both added lines of each gate file have a hit count above 0; no changed file is below its baseline figure |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 96.77% (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`); lowest branch 88.89% (`push_down_codex_and_agents_customizations.py`) |
| New files at or above 85% line | ✅ PASS | Lowest `.codex/hooks/record-ux-approval.ps1`, 86.08% (68 of 79); PowerShell has no branch gate |
| Coverage exclusions | ✅ PASS | No coverage configuration file is in the diff; all 13 new PowerShell production files are present in the coverage file |
| Scenario completeness | ⚠️ PARTIAL | Every reason code has a row. The redirection rows use the spaced form only, and no row places an option after a prefix word (F1, F2) |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.18% lines -> Post-change: 97.18% lines. Change: +0.0018 points (97.1824% to 97.1842%). New/changed-code coverage: 86.08% to 100.00% lines over 13 new files; gate hooks 96.77% and 100.00%. Disposition: PASS. Evidence: `qa-gates/pester-final.2027-01-01T18-02.md`, confirmed from `artifacts/pester/powershell-coverage.xml` (55223 of 56823 lines).
- Python: Baseline: 96.74% lines, 92.88% branches -> Post-change: 96.74% lines, 92.88% branches. Change: 0.00 points. New/changed-code coverage: 98.23% lines, 88.89% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/pytest-final.2027-01-01T18-02.md`, confirmed from `artifacts/python/lcov.info` (18347 of 18965 lines, 6468 of 6964 branches).
- TypeScript: Baseline: 97.78% lines, 95.39% branches -> Post-change: 97.78% lines, 95.39% branches. Change: 0.00 points. New/changed-code coverage: 98.57% lines, 95.95% branches for the changed file. Disposition: PASS. Evidence: `qa-gates/jest-extension-final.2027-01-01T18-02.md`; the review selection run of one test file measured 98.10% lines and 93.94% branches for the changed file.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | Exact statuses, reason codes, and `-Because` texts are asserted |
| Arrange, Act, Assert | ✅ PASS | The three parts are separated by blank lines in the tests read |
| Documented intent | ✅ PASS | Each test file has a header comment; split parts name the other part |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | In-memory stores and envelopes; no child process in the unit suites |
| No temporary file, no system clock, no environment variable | ✅ PASS | A search of the changed tests found only the forbidden-token lists of the source-text tests and two mocks that assert no write |
| Test location | ✅ PASS | Tests mirror the source tree under `tests/scripts/` and `extensions/drm-harness/test/` |
| Fixture labeling | ✅ PASS | `qa-gates/isolation-and-size.2027-01-01T18-03.md`; fixture data carry the word `fixture` |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit, plus `qa-gates/self-review.2027-01-01T18-08.md` |
| Requirement Test Inventory | ✅ PASS | 229 rows: 208 `TEST:` rows, each named case found in the test sources or as an existing suite file; 21 `NO-TEST:` rows, each with an evidence check that exists or a stated limit. The inventory has no row for the two forms of F1 and F2, which is a gap of the inventory and not a failing row |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md` Version 0.9, `user-story.md`, `plan.2026-12-30T20-18.md` (67 of 67 tasks checked) |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ✅ PASS | Pure policy and parser files; one decision function per hook |
| Reusability | ⚠️ PARTIAL | Three private helpers are duplicated between the two receipt modules (F4, Minor, non-blocking) |
| Extensibility | ✅ PASS | Seams are optional parameters with defaults; the accepted capture event is one constant |
| Separation of concerns | ✅ PASS | File, clock, and profile access are seams; the policy and parser files read nothing |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 588 logical lines; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines |
| Bundle mirrors and twins | ✅ PASS | 21 byte comparisons equal: hook copies with both bundles, the three twin files across `.claude/hooks` and `.codex/hooks`, the library with both stored copies, `settings.json`, and `config.toml` |
| Generated files | ✅ PASS | `Invoke-HarnessGeneration.ps1 -Check` reported no drift in this review |
| Tier classification | ✅ PASS | `quality-tiers.yml` classifies `.claude/lib/ux-approval` as T3; `check_quality_tiers` exit 0 in the static artifact |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs; comment-based help on every function read |
| Limit statements | ⚠️ PARTIAL | DD-9, DD-10, and DD-12 statements are present in the hook help and the skill. The limit on unspaced redirection is stated only in the notes of `ux-write-boundary-command.ps1`, and the prefix-word limit is stated nowhere (F1, F2) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | `qa-gates/final-qc-static-*.2027-01-01T18-02.md`, 0 findings; the direct analyzer and formatter run of this review over 46 changed PowerShell files found 0 findings and 0 files needing format |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs, 0 failures; the JUnit file holds every new suite with 0 failures |
| Contract checks | ✅ PASS | `generate_codex_agent_variants --check` and `check_quality_tiers` exit 0 |
| Integration stage | N/A locally | Runs in integration CI; `codex-pretooluse-integration.Tests.ps1` is in the CI-only lane |
| Restart discipline | ✅ PASS | Two restarts recorded in `other/final-qa-restart.2027-01-01T17-12.md` and `other/final-qa-restart-2.2027-01-01T17-43.md`; the third pass is the evidence |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes and deviations recorded | ✅ PASS | Two deviation records and two restart records under `other/` |
| Executor deviation P1-T8 | ⚠️ Noted (non-blocking) | `other/deviation.P1-T8-gate-start.2027-01-01T11-53.md`: a phase-gate start that the preimplementation gate refused was started again through a wrapper script. The run was a unit-test run of a fixed commit and changed no branch content. The record asks the coordinator for a decision, which this review cannot give |
| Executor deviation P1-T7 | ✅ Resolved | The suite was renamed `UxApprovalReceipt.Seam.Tests.ps1`; it ran in the final pass (9 tests, 0 failures) |
| Process-reduction ledger | ✅ PASS | The diff changes no ledger file and reduces no evidence, plan task, or review step. The DD-15 record-path classification narrows what the preimplementation gate denies; earlier record-path legs of the same gate (2026-11-13 to 2026-12-10) carry no ledger entry, so it is treated as a classification and not as a ledger reduction. The owner may decide otherwise |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 1206 files, 0 findings in the static artifact; confirmed directly for the changed hook and library files, which lie below dot folders |
| Suppressions | ✅ PASS | Two attributes, each with a specific justification |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, and scriptblock seams with defaults |
| Error handling | ✅ PASS | The catch-all handlers of the capture hooks are stated by DD-6 (the hook never blocks the prompt); the boundary hook denies on an internal error while a run is active |
| Correctness | ⚠️ PARTIAL | F1 and F2 in `ux-write-boundary-command.ps1` |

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
| Registration files | ✅ PASS | `settings.json`, `config.toml`, and both dispatch registries equal their bundle copies; the Codex dispatcher timeout rose from 720 to 750 for one 30-second entry |
| Parity matrix and manifests | ✅ PASS | The registration, matrix, and manifest suites passed in the final run |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, mirrored location, `*.Tests.ps1` | ✅ PASS | 22 new suites under `tests/scripts/claude-hooks`, `codex-hooks`, `claude-lib/ux-approval`, and `claude-runtime` |
| Python: pytest, mirrored location | ✅ PASS | Two tests added to `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` |
| TypeScript: Jest, mirrored location | ✅ PASS | One test added to `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` |
| Twin parity | ✅ PASS | The policy, parser, and gate-helper suites run against both twin copies; three parity suites compare the bytes |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1` | 100.00% each (70 of 70, 145 of 145) | not measured by Pester |
| `ux-write-boundary-policy.ps1`, `ux-write-boundary-command.ps1` (both twins) | 100.00% each (171 of 171, 138 of 138) | not measured by Pester |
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

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS. The uncovered lines of the new hooks are the default file and profile seams, import lines of the Codex entries, and the process tail of each entry; they stay in the denominator. Full line coverage of the parser did not reveal F1 and F2, because the missing cases are inputs and not lines.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full | 38207 | 0 | 19 | 610 s |
| pytest, full | 17816 | 0 | 7 | 206 s |
| Jest extension, full | 7796 | 0 | 1 | 33 s |
| Jest extension, review selection | 17 | 0 | 0 | 1.1 s |

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/final-qc-static-powershell.2027-01-01T18-02.md` |
| Black, Ruff, Pyright | 0 findings | `qa-gates/final-qc-static-python.2027-01-01T18-02.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/final-qc-static-typescript.2027-01-01T18-02.md` |
| Harness generation check | no drift | this review, Appendix B |

The gate runs used commit `85b6a6360`. `git diff --name-only 85b6a6360..HEAD` lists only paths inside the feature folder, so the tested tree equals the reviewed head outside that folder.

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local final-QC evidence; integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite final-QC artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/final-qc-static-powershell.2027-01-01T18-02.md` |
| `poshqc / PowerShell QC` | pass | 97.18% line, 0 failed of 38226 | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/pester-final.2027-01-01T18-02.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the new hook suites | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/pester-final.2027-01-01T18-02.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/final-qc-static-python.2027-01-01T18-02.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 96.74% line, 92.88% branch | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/pytest-final.2027-01-01T18-02.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.78% line, 95.39% branch | `81b658230ae228e873775acba156303636e1dd5c` | `qa-gates/final-qc-static-typescript.2027-01-01T18-02.md`, `qa-gates/jest-extension-final.2027-01-01T18-02.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F1 and F2: Bash write forms with a literal target that the parser does not see (remediation required; `remediation-inputs.2027-01-01T18-12.md`).
- F3 to F8: non-blocking observations in `code-review.2027-01-01T18-12.md`.
- AC-59 to AC-62 of `spec.md` and the last criterion of `user-story.md` are pending integration CI.
- The two live-session checks of DD-13 are unverified by design (`other/live-session-verification.2027-01-01T18-05.md`); the spec states that they are not a completion condition.
- The Codex copy of `record-ux-approval.ps1` was not read line by line; its suites passed and its coverage is 86.08%.

### Approved Exceptions

None granted by this review. Owner decision D3 (recorded in `spec.md`) accepted the `UserPromptExpansion` capture event and hand-written registrations.

### Removed/Skipped Tests

No test file was removed. Skipped counts equal the Phase 0 baselines (19 Pester, 7 pytest, 1 Jest).

## 9. Summary of Changes

The branch adds a receipt library of two PowerShell modules with two stored copies, a capture hook per runtime, a write-boundary entry hook per runtime with a twin policy file and a twin command parser, a Claude hook that denies a model call of the `ux-approve` skill, a record-path helper dot-sourced by both preimplementation gates, the `ux-approve` skill, registrations, parity-matrix and pack-manifest entries, one virtual resource directory in the TypeScript and Python publishers, a tier entry, and 22 new test suites.

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

| Area | Result |
|---|---|
| General code change policy | PASS, with two correctness gaps (F1, F2) |
| General unit test policy | PASS, with one scenario gap (F1, F2) |
| PowerShell, Python, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |

### Recommendation

Remediate F1 and F2 before the merge into the integration branch, then re-review. Verdict: REMEDIATION_REQUIRED, full path, because the correction changes a hook decision.

## Appendix A: Test Inventory

- Pester, new: `UxApprovalReceipt`, `UxApprovalReceipt.Lookup`, `UxApprovalReceipt.ByHash`, `UxApprovalReceipt.Seam`; `record-ux-approval` and `record-ux-approval.StateAndWorktree` (Claude and Codex); `enforce-ux-write-boundary` and `enforce-ux-write-boundary.Targets` (Claude and Codex); `ux-write-boundary-policy`, `ux-write-boundary-path-match`, `ux-write-boundary-command`, `ux-write-boundary.Parity`; `enforce-ux-approve-typed-invocation`; `ux-hooks.Registration`; `ux-approve-skill-contract`; `enforce-orchestration-preimplementation-gate-ux-records` (Claude, Codex, and Parity).
- Pester, edited: the dispatch parity corpus files, the gate parity cases, the gate suite, the two dependency-failure suites, and three registration or identity suites.
- Pytest: `test_push_down_codex_and_agents_virtual_paths.py` (two tests added).
- Jest: `codex-agents-customizations.test.ts` (one test added).

## Appendix B: Toolchain Commands Reference

```text
# Review commands (item worktree)
git diff --stat ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9..HEAD
git diff --name-only 85b6a6360..HEAD
python3 -m scripts.dev_tools.validate_evidence_locations --root .
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/push-down/codex-agents-customizations.test.ts --coverage
Invoke-ScriptAnalyzer -Path <each of 46 changed files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
Invoke-Formatter -ScriptDefinition <text of each of 46 changed files> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1
```

The Jest selection was run because no TypeScript coverage file existed in the worktree. It exited 1 on the per-file thresholds of files that a one-file selection does not execute; its 17 tests passed, and its figures are per-file only. Final-QC commands are recorded in the files of section 7.

Parser probes (PowerShell 7; `Read-CommandLineSegment` and `Get-UxWriteBoundaryCommandTarget` dot-sourced from `.claude/hooks`, working directory `/fixture/root`; no repository file written):

| Command text | Targets | Unresolvable | Uncovered form |
|---|---|---|---|
| `echo x > src/main/a.ts` | `src/main/a.ts` | none | none |
| `echo x >src/main/a.ts` | `src/main/a.ts` | none | none |
| `echo x>src/main/a.ts` | none | none | none |
| `echo fixture>>src/main/a.ts` | none | none | none |
| `env FOO=1 touch src/main/a.ts` | `src/main/a.ts` | none | none |
| `sudo rm src/main/a.ts` | `src/main/a.ts` | none | none |
| `env -u FOO touch src/main/a.ts` | none | none | none |
| `env -u FOO rm -rf src/main` | none | none | none |
| `sudo -u bob rm -rf src/main` | none | none | none |
| `time -p rm src/main/a.ts` | none | none | none |
| `cat > src/main/a.ts <<EOF` with a body and a terminator | `src/main/a.ts` | none | none |
| `dd`, `ln`, `truncate`, `install`, `rsync`, `curl -o`, `git mv`, `git rm` with a literal target | none | none | none |
