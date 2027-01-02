# ci-tool-install-fails-without-psgallery (Plan)

- **Issue:** #1368
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T14-28
- **Status:** Ready for preflight
- **Version:** 1.0

## Scope and Constraints

- Work mode full-bug: `spec.md` is the only acceptance-criteria source. Edit details: research file sections 3, 4, 6, and 7 under `research/`.
- Runtime tiers: pester=CURRENT, pytest=CURRENT. Only PowerShell and one workflow file change. No Python or TypeScript file is written, so no Python or TypeScript static baseline, suite baseline, or coverage gate applies; pytest and Jest run only as selected contract tests.
- `<FEATURE>` is `.dev/active/1368-ci-tool-install-fails-without-psgallery`. `SCRATCH` resolves to `<session scratchpad>/issue-1368/`.
- Tool routes, the test-execution launcher, and the worktree Python setup are those of the `execution-environment` skill. Task checks and phase gates follow `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill.
- Module test selection: `tests/scripts/powershell/PoshQC`, plus `Invoke-PesterSuite.Tests.ps1` and `Invoke-TestSuite.Tests.ps1` under `tests/scripts/claude-skills/test-execution-policy`, `Invoke-ParallelAdmission.Tests.ps1` and `ParallelAdmission.Tests.ps1` under `tests/scripts/claude-lib/parallel-admission`, `tests/scripts/claude-hooks/test-execution-admission.Tests.ps1`, and the pytest files `test_poshqc_bundled_parity.py` and `test_quality_tiers_contract.py` under `tests/scripts/dev_tools` (each names the module).
- Workflow test selection: the new workflow test file, `tests/scripts/ci/HarnessSelfTest.Tests.ps1`, `tests/scripts/workflows/CiJobTimeLimit.Tests.ps1`, `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1`, and in `extensions/drm-harness/test/lib/push-down` the files `push-down-ci-*.test.ts`, `push-down-harness.ci-workflows.test.ts`, `push-down-integration-needed.test.ts`, and `push-down-legacy-conversion.test.ts`, plus the pytest file `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` (it reads every YAML file under `.github`).
- The changed workflow is the source of the gitignored folder `extensions/drm-harness/resources/ci-workflows/workflows/`. No derived file is committed. Run `npm run sync:ci-workflows` in `extensions/drm-harness` before a local Jest run of the push-down suites; when `extensions/drm-harness/node_modules` is absent, run `npm ci` for that folder first.

## Windows-Only Verification

Only a Windows runner can confirm that `Register-PSRepository -Default` yields a usable PSGallery despite the NuGet error, that `nuget.exe` discovery reproduces the native exit there, and that the step ends green under `pwsh -command` after the exit code is restored or reset. An ordinary green run takes the registered-gallery path, so it shows no regression and does not prove the fix; the proof is the fail-before and pass-after unit runs. The pull request states this limit. The `modified-workflow-needs-green-run` rule is satisfied by the pull request's own CI run, in which `harness-self-test` runs `powershell-reference` and `powershell-copy`.

## Pre-Mortem

- Review checklists: a warning path could appear to hide an install failure, and the module restores rather than resets the exit code; tests IG06 to IG08 and WF08 to WF11 and WF14 prove failure, and the spec Risks section records the restore rationale.
- Coverage: new catch branches in `PoshQC.psm1` each have a case in [P1-T1]; [P3-T3] reads per-file coverage. Inline workflow text is not measured.
- Mirror parity: [P2-T1] edits both `PoshQC.psm1` copies and runs the parity test. No fact in the execution-environment brief changes, so the brief is not edited.
- File size: not applicable; every touched and new file is far below 500 lines.
- Test isolation: both new files save and restore `$global:LASTEXITCODE`, define no global function, and write no environment variable; the leak scan runs in [P3-T1]. The parallel gate is one `Invoke-PoshQCParallelTest` run; one `pytest -n auto` selection and Jest parallel workers run the contract tests, each re-run only after a fix.
- CI-only behavior: a fresh runner can leave `$LASTEXITCODE` unset (IG03), the workflow test must not depend on PowerShellGet metadata or path separators, and the limits in `## Windows-Only Verification` remain.
- Evidence: artifacts go under `<FEATURE>/evidence/`, each command-step artifact has `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, and no absolute path.

### Phase 0 — Baseline

- [x] [P0-T1] Capture the PowerShell static baseline (PoshQC format, then PSScriptAnalyzer) into `<FEATURE>/evidence/baseline/powershell-static.<timestamp>.md`. Acceptance: the artifact holds each step's command, exit code, and finding count, and `git status --porcelain` output from before and after the format step.
- [x] [P0-T2] Capture the Pester `Phase 0 baseline` with `Invoke-TestCadence.ps1 baseline -Suite pester` (evidence format, run from a script under `SCRATCH`) into `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md`. On source `ci-merge-base` that evidence is the baseline; on `local-fallback` make one full launcher `pester` run and record its result and the reason code in `<FEATURE>/evidence/baseline/pester-local.<timestamp>.md`. Acceptance: the artifact records the source, pass and fail counts, repository-wide line coverage, `scripts/powershell/PoshQC/PoshQC.psm1` line coverage, and `Duration seconds:`.

### Phase 1 — Tests First

- [x] [P1-T1] [expect-fail] Create `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1`, driving `Install-PoshQCTool` only through its seams, saving and restoring `$global:LASTEXITCODE`, and starting no process. Fail before the fix: `IG01 restores exit code 0 after a non-zero registration`, `IG02 preserves a non-zero entry exit code` (the registration seam leaves a different non-zero code), `IG03 yields 0 under strict mode when the exit code is unset` (the global variable is removed, no seam assigns it, and the function is invoked inside the module scope with strict mode set), `IG04 warns and succeeds when registration throws` (also asserts one gallery query and one registration call), `IG05 warns with the error text when an install throws and the module is present`. Pass already: `IG06 names the missing PSScriptAnalyzer and keeps the failing exit code`, `IG07 names the missing PSScriptAnalyzer with the install error`, `IG08 names the missing Pester and keeps the failing exit code`. In IG06 to IG08 the install seam sets a non-zero `$global:LASTEXITCODE` that differs from the entry value, and each asserts the thrown message and that value. Run the task check. Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.module.<timestamp>.md` shows IG01 to IG05 failing and IG06 to IG08 passing, with the observed non-zero `EXIT_CODE:` also recorded as `ExpectedExitCode:`.
- [x] [P1-T2] [expect-fail] Create `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1`. It dot-sources `HarnessSelfTestWorkflow.Helpers.ps1`, extracts the run block of step `Install Pester and PSScriptAnalyzer` in job `powershell`, asserts the step was found, and runs that text as a script block under `$ErrorActionPreference = 'Stop'` with test-scope stubs or mocks for `Get-PSRepository`, `Register-PSRepository`, `Set-PSRepository`, `Install-Module`, and `Get-Module`, so it never reaches the network. It saves and restores `$global:LASTEXITCODE` and defines no global function. WF02 and WF04 to WF07 start from a non-zero exit code and assert 0 afterwards (in WF02 the registration stub also leaves a non-zero code); WF08 to WF11 and WF14 assert the thrown message names the module and `$global:LASTEXITCODE` keeps its non-zero value. Unless a case name states otherwise, a module that is present is reported at exactly Pester 6.2.0 or PSScriptAnalyzer 1.25.0. WF05 runs with the gallery reported as present, so that it also proves the trust change is attempted for a registered gallery.
  - Fail before the fix: `WF02 registers an absent gallery, trusts it, and resets the exit code`, `WF04 warns and succeeds when registration throws`, `WF05 warns and succeeds when the trust change fails`, `WF06 warns with the error text when the Pester install throws` (also asserts `-ErrorAction Stop` on both installs), `WF07 warns with the error text when the PSScriptAnalyzer install throws`, `WF08 throws naming a missing PSScriptAnalyzer`, `WF09 throws naming a missing Pester`, `WF10 throws naming Pester when only 7.0.0 is present`, `WF11 throws naming PSScriptAnalyzer when only 1.24.0 is present`, `WF14 throws naming Pester when only 6.1.0 is present`.
  - Pass already: `WF01 finds the install step in job powershell`, `WF03 does not register a gallery that is present` (asserts only the absence of the call), `WF12 contains no exit statement` (parsed syntax tree), `WF13 accepts newer supported versions and requests the pinned versions` (1.26.0 and 6.9.0 present; asserts no error and both `-RequiredVersion` requests, not the exit code).
  - Run the task check. Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.workflow.<timestamp>.md` shows exactly the ten named cases failing and the four named cases passing, with `EXIT_CODE:` and `ExpectedExitCode:` as in [P1-T1].
- [x] [P1-T3] [phase-gate] Run the Phase 1 gate; the unit union is the two new test files. Expected failures, each confirmed failing: IG01, IG02, IG03, IG04, IG05, WF02, WF04, WF05, WF06, WF07, WF08, WF09, WF10, WF11, WF14. Acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records one clean static pass, the union, those expected failures by name, and no other failure.

### Phase 2 — Fix

- [x] [P2-T1] In `Install-PoshQCTool` of `scripts/powershell/PoshQC/PoshQC.psm1`, apply research section 3: capture the entry exit code, guard the registration with a warning, let the post-install version check decide the outcome of an install error, and restore `$global:LASTEXITCODE` after both modules are verified. Keep the signature, seams, versions, and both failure message formats. Copy the file byte-identically to `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1`. Existing tests, all unchanged because their asserted behavior is preserved: `Describe 'Install-PoshQCTool'` in `PoshQC.Tests.ps1`, `PoshQC.EntryPoints.Tests.ps1`, and `PoshQC.Comprehensive.Tests.ps1`; `MC01` to `MC05` in `PoshQC.ModuleCoverage.Tests.ps1`; `Install-PoshQCTool Pester minimum (issue #953)`, `RS09`, and `RS10` in `PoshQC.RunSettings.Tests.ps1`; `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`; `test_poshqc_bundled_module_files_match_repo_root_sources`. Run the task check with the module test selection. Acceptance: IG01 to IG08 and the selection pass, and `<FEATURE>/evidence/other/task-check.P2-T1.<timestamp>.md` records it.
- [ ] [P2-T2] Replace the run block of step `Install Pester and PSScriptAnalyzer` in `.github/workflows/harness-powershell.yml` with the inline text of research section 4: conditional registration, best-effort `Trusted` policy, both pinned installs with `-ErrorAction Stop` and warnings, both version checks that throw naming the module, then `$global:LASTEXITCODE = 0`, with no `exit`. No existing test asserts the current step text; `HarnessSelfTest.Tests.ps1` and the push-down Jest suites are unchanged. `TL03-HARNESS-EXCEPTION` in `CiJobTimeLimit.Tests.ps1` is unchanged and unaffected, because it skips every `harness-*.yml` file by name; add no `timeout-minutes` to `harness-powershell.yml`, since a limit there changes destination CI. Run the task check with the workflow test selection. Acceptance: WF01 to WF14 and the selection pass, recorded in `<FEATURE>/evidence/other/task-check.P2-T2.<timestamp>.md`, and `git status --porcelain` shows no path under `extensions/drm-harness/resources/ci-workflows/`.
- [ ] [P2-T3] [phase-gate] Run the Phase 2 gate; the unit union is the module and workflow test selections. Acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md` records one clean pass with zero failures, including the fifteen tests that failed in Phase 1.

### Phase 3 — Final QA

A failure or an auto-fix in [P3-T1] to [P3-T3] restarts at [P3-T1].

- [ ] [P3-T1] Run PoshQC format, PSScriptAnalyzer, and `Invoke-PoshQCLeakScan` over the repository; type checking does not apply to PowerShell and no architecture-boundary stage exists for it. Acceptance: `<FEATURE>/evidence/qa-gates/final-qc.powershell-static.<timestamp>.md` records each command, exit code, and finding count, zero findings, and an unchanged `git status --porcelain` across the format step.
- [ ] [P3-T2] Run the contract checks: the two pytest files of the module selection and the pytest file of the workflow selection through the launcher `pytest` suite, and the Jest files of the workflow selection through the `jest-extension` suite after `sync:ci-workflows`. The full pytest gate does not run, because the item writes no Python file. Acceptance: `<FEATURE>/evidence/qa-gates/final-qc.contract-checks.<timestamp>.md` records both commands with exit code 0 and their pass counts.
- [ ] [P3-T3] Run the full Pester gate once through the launcher `pester` suite. Acceptance: `<FEATURE>/evidence/qa-gates/final-qc.pester.<timestamp>.md` records `Pass type:`, `Tier: CURRENT`, `Restart reason:`, `Trigger files:`, `Duration seconds:`, zero failures, pass count, repository-wide line coverage, `PoshQC.psm1` line coverage at or above 85 percent, and the hit state of the changed statements. With a local baseline it also records no new failing test and no repository-wide or `PoshQC.psm1` coverage drop. With a `ci-merge-base` baseline it records that the drop comparison is made CI against CI at S9.
- [ ] [P3-T4] Check off acceptance criteria in `<FEATURE>/spec.md`: AC-1 to AC-15 and AC-17 from the evidence above (AC-15: `git diff --name-status` against the merge base of `origin/main` and `HEAD`, with `git status --porcelain`, shows no existing test modified). Check AC-16 only with a local baseline; with a CI baseline leave it unchecked for the orchestrator, which at S9 runs `Invoke-TestCadence.ps1 compare` on the pull-request head, records `<FEATURE>/evidence/qa-gates/ci-coverage-gate.<timestamp>.md`, and checks AC-16 when that comparison passes. Leave AC-18 unchecked: it is CI-dependent, and the orchestrator checks it after the pull request's CI run shows the Windows `poshqc` jobs, `powershell-reference`, and `powershell-copy` succeeded. Acceptance: the checkbox states match this rule.
- [ ] [P3-T5] Self-review the diff from the merge base against the `template`, `code-review-template`, and `feature-audit-template` assets resolved with `resolve_policy_audit_template_asset`, including the rows `Superseded statements` and `Multi-runtime edge values` (the latter is N/A: both rules are implemented only in PowerShell). Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` has one PASS, FAIL, or N/A row per item and no FAIL row; a FAIL is fixed, the loop re-run, and the artifact rewritten.

## Requirement Test Inventory

- R-001 | Entry exit code is captured; unset becomes 0 without a strict-mode error | P1-T1, P2-T1 | TEST: IG03 yields 0 under strict mode when the exit code is unset
- R-002 | Registration failure is caught and logged as a warning | P1-T1, P2-T1 | TEST: IG04 warns and succeeds when registration throws
- R-003 | Absent module after an install error throws with the error text, message format unchanged | P1-T1, P2-T1 | TEST: IG07 names the missing PSScriptAnalyzer with the install error
- R-004 | Install error with a supported version present succeeds with a warning carrying the text | P1-T1, P2-T1 | TEST: IG05 warns with the error text when an install throws and the module is present
- R-005 | Exit code from the registration is removed after both modules are verified | P1-T1, P2-T1 | TEST: IG01 restores exit code 0 after a non-zero registration
- R-006 | A non-zero entry exit code is preserved | P1-T1, P2-T1 | TEST: IG02 preserves a non-zero entry exit code
- R-007 | Step registers an absent PSGallery, sets it Trusted, and ends at 0 | P1-T2, P2-T2 | TEST: WF02 registers an absent gallery, trusts it, and resets the exit code
- R-008 | Step does not register a present PSGallery | P1-T2, P2-T2 | TEST: WF03 does not register a gallery that is present
- R-009 | Step registration failure is a warning | P1-T2, P2-T2 | TEST: WF04 warns and succeeds when registration throws
- R-010 | Step trust-policy failure is a warning | P1-T2, P2-T2 | TEST: WF05 warns and succeeds when the trust change fails
- R-011 | Step runs both installs with the pinned versions even when modules are present | P1-T2, P2-T2 | TEST: WF13 accepts newer supported versions and requests the pinned versions
- R-012 | Each install uses ErrorAction Stop and a Pester install failure is a warning | P1-T2, P2-T2 | TEST: WF06 warns with the error text when the Pester install throws
- R-013 | A PSScriptAnalyzer install failure is a warning | P1-T2, P2-T2 | TEST: WF07 warns with the error text when the PSScriptAnalyzer install throws
- R-014 | Missing PSScriptAnalyzer throws by name without resetting the exit code | P1-T2, P2-T2 | TEST: WF08 throws naming a missing PSScriptAnalyzer
- R-015 | Missing Pester throws by name without resetting the exit code | P1-T2, P2-T2 | TEST: WF09 throws naming a missing Pester
- R-016 | Pester 7.x alone is rejected | P1-T2, P2-T2 | TEST: WF10 throws naming Pester when only 7.0.0 is present
- R-017 | Pester below 6.2.0 is rejected | P1-T2, P2-T2 | TEST: WF14 throws naming Pester when only 6.1.0 is present
- R-018 | PSScriptAnalyzer below 1.25.0 is rejected | P1-T2, P2-T2 | TEST: WF11 throws naming PSScriptAnalyzer when only 1.24.0 is present
- R-019 | Step contains no exit statement | P1-T2, P2-T2 | TEST: WF12 contains no exit statement
- R-020 | Step is found by name and runs inline without PoshQC | P1-T2, P2-T2 | TEST: WF01 finds the install step in job powershell
- R-021 | A missing module always fails and the exit code is not restored | P1-T1, P2-T1 | TEST: IG06 names the missing PSScriptAnalyzer and keeps the failing exit code
- R-022 | Missing Pester on the module path fails by name | P1-T1, P2-T1 | TEST: IG08 names the missing Pester and keeps the failing exit code
- R-023 | Signature, seams, and required versions are unchanged | P2-T1 | TEST: Install-PoshQCTool Pester minimum (issue #953)
- R-024 | Root and bundle module copies are byte-identical | P2-T1, P3-T2 | TEST: test_poshqc_bundled_module_files_match_repo_root_sources
- R-025 | No retry and no separate post-registration check | P1-T1, P2-T1 | TEST: IG04 warns and succeeds when registration throws
- R-026 | No new dependency, source, or lowered version; no documentation edit | P3-T5 | NO-TEST: property of the diff, checked by the self-review and the Write Set
- R-027 | Listed callers and install sites are unchanged | P3-T4, P3-T5 | NO-TEST: absence of change, observed in the name-status diff against the merge base
- R-028 | Tests use mocks only, with no network, install, temporary file, or process, and restore the exit code | P1-T1, P1-T2, P3-T1 | NO-TEST: property of the test files, checked by the leak scan and self-review
- R-029 | Accepted limit: copy mode still fails if only a later 6.x is present | P3-T5 | NO-TEST: the copy-mode test step is not changed and needs a real module import
- R-030 | Existing tests are unchanged and pass | P3-T3, P3-T4 | NO-TEST: established by the full gate and the name-status diff
- R-031 | PoshQC.psm1 line coverage at or above 85 percent with no drop | P0-T2, P3-T3, P3-T4 | NO-TEST: measured by the coverage report
- R-032 | Toolchain completes clean in a single pass | P3-T1, P3-T2, P3-T3 | NO-TEST: established by the final QA artifacts
- R-033 | Windows jobs and both harness PowerShell jobs succeed | P3-T4 | NO-TEST: observable only on the pull request CI run
- R-034 | The Windows-only verification gap is stated in the pull request | P3-T5 | NO-TEST: pull request text, authored after execution from the Windows-Only Verification section
- PF-001 | Step attempts the Trusted policy for a gallery that is already registered | P1-T2, P2-T2 | TEST: WF05 warns and succeeds when the trust change fails
- PF-002 | Step version checks accept exactly Pester 6.2.0 and PSScriptAnalyzer 1.25.0 | P1-T2, P2-T2 | TEST: WF02 registers an absent gallery, trusts it, and resets the exit code
- PF-003 | Workflow inputs are unchanged | P2-T2 | TEST: harness workflow inputs (table I)

## Write Set

- `scripts/powershell/PoshQC/PoshQC.psm1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` (modify)
- `.github/workflows/harness-powershell.yml` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1` (create)
- `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1` (create)
- `.dev/active/1368-ci-tool-install-fails-without-psgallery/**` (modify)
