# ci-run-exceeds-fifteen-minutes (Plan)

- **Issue:** #1370
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T15-56
- **Status:** Ready for preflight
- **Version:** 1.0
- **Work Mode:** full-bug (requirements and acceptance criteria: `spec.md`)
- **Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370`

Conventions:

- `<FEATURE>` is `.dev/active/1370-ci-run-exceeds-fifteen-minutes`.
- `SCRATCH` is `<session scratchpad>/issue-1370/`. Artifacts record the token, not the host path.
- Tool routes, launchers, and command restrictions are in the `execution-environment` skill.
- Runtime tiers: pester=CURRENT pytest=CURRENT jest-extension=CURRENT.
- The test-suite baselines exist: pester and pytest in `<FEATURE>/evidence/baseline/ci-baseline.*.md` (source `ci-merge-base`, run 53187705660), and job durations in `<FEATURE>/evidence/baseline/ci-job-durations-before.*.md`. No suite runs locally in Phase 0.
- Planned changes are PowerShell, YAML, JSON, and Markdown. No Python or TypeScript file changes, so those languages need no static baseline and Jest does not run locally.
- `scripts/powershell/PoshQC/PoshQC.Testing.psm1`, the PoshQC tool install, individual slow test files, and `.claude/settings.json` are not edited.
- If a required evidence artifact is missing, the verdict is BLOCKED or INCOMPLETE, never PASS.

### Phase 0 — Static Baseline

- [x] [P0-T1] Record the PowerShell static baseline (format, analyzer, and leak scan) in `<FEATURE>/evidence/baseline/powershell-static.<timestamp>.md`
  - Acceptance: the artifact records each command, its exit code, and the number of reformatted files, analyzer findings, and leak-scan findings on the unchanged tree.

### Phase 1 — Outer Shard in the Concurrent Runner

- [x] [P1-T1] Add the outer shard to `Invoke-PoshQCParallelTest` in `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` and to `Initialize-PoshQCParallelCoverage` in `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1`, with both bundle copies and unit tests
  - `Initialize-PoshQCParallelCoverage` takes `-ShardIndex` and `-ShardCount` (defaults 1 and 1), returns `TestFile` from the manifest's `selected` list, and also returns the unchanged manifest JSON text.
  - `Invoke-PoshQCParallelTest` takes `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`. Before any seam is called it throws when only some of them are given, when the list path is blank, when the index is outside 1 to the count, or when they are combined with `-TestPath`.
  - With the three parameters it prepares coverage for that shard, writes the manifest text through `WriteText` (a relative path is resolved against `-Root`), and then starts the children. Batch count and worker limit follow the selection, and each child receives the selection as its explicit `-ScanFolders` list.
  - The selection is assigned after the preparation, so the scoped branch (path resolution, the notice for more than 200 files, deletion of old coverage files) does not run. When the preparation fails, no manifest is written and the existing result with `ExitCode` 1 is returned.
  - Without the parameters, child arguments and seam calls do not change. Keep the change small: `PoshQC.Parallel.psm1` stays below 700 lines. Update the comment-based help of both functions.
  - New tests: `tests/scripts/powershell/PoshQC/PoshQC.ParallelOuterShard.Tests.ps1` with cases OS01 to OS08 and, in `PoshQC.ParallelCoverage.Tests.ps1`, CP09 and CP10, as the inventory lists them.
  - Existing tests that assert this behavior: CP02 and CP07 in `PoshQC.ParallelCoverage.Tests.ps1` are updated only in their fake manifests, which need a `selected` list; their assertions stay. CP01 is unchanged and pins the defaults. `PoshQC.ParallelRunner.Tests.ps1`, `PoshQC.ParallelScoped.Tests.ps1`, `PoshQC.ParallelCoverageSwitch.Tests.ps1`, `PoshQC.ParallelLimits.Tests.ps1`, `PoshQC.ParallelMerge.Tests.ps1`, and `COST-WORKERS-MATCH-POSHQC` in `test-execution-admission-cost.Tests.ps1` are unchanged, because they do not use the new parameters.
  - Acceptance: OS01 to OS08, CP01 to CP10, and the listed unchanged suites pass, and `test_poshqc_bundled_module_files_match_repo_root_sources` passes.
- [x] [P1-T2] [phase-gate] Run the phase gate over the Phase 1 test selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Acceptance: every stage passes in one clean pass, with zero failed tests. The pytest part of the union is `test_poshqc_bundled_parity.py`.

### Phase 2 — Workflows, Weights, and Documents

- [x] [P2-T1] Run the shard job and the Linux hook-suite job of `.github/workflows/_poshqc.yml` through `Invoke-PoshQCParallelTest`, and update the workflow tests
  - Shard step `Test PowerShell`: the outer shard from `matrix.shard` and `strategy.job-total`, `-ShardFileListPath artifacts/pester/shard-files.json`, `-WorkerCount 4`, and `-DurationLimitMinutes 12`. The progress limit stays at its default of 10 minutes. The slowest file (`enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`) took 333, 395, 632, and 655 seconds in the four runs of P2-T3, but its tests write to the log; at most about 380 seconds of that time are outside its tests. The limits are starting values that P3-T2 confirms or corrects.
  - Linux step: one call with `-TestPath` for `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks`, `-WorkerCount 4`, `-DurationLimitMinutes 12`, and no `-Coverage`. It copies the merged JUnit file to `artifacts/pester/pester-junit-linux-hooks.xml` only when that file exists.
  - Both steps print `shard.log` and `shard.log.err` of each entry in `Shards` whose `ExitCode` is not 0 (a stopped child has no exit code and is included). A missing log file does not end the step early. The last statement is `exit $result.ExitCode`. The form is repeated in both steps; no script file is added.
  - New upload steps under `if: ${{ !success() }}` store the child logs as `poshqc-shard-logs-<shard>` and `poshqc-linux-hook-logs`.
  - All four jobs of the file get `timeout-minutes: 15` directly after `runs-on`, so that WF07 can compare the limits.
  - The matrix, job names, check names, existing artifact names and paths, and the steps of the merge job do not change.
  - `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`: these tests are updated because they pin the former commands: the `Run.Path` limit test, the Linux fail and no-coverage test, the Linux JUnit upload test, and the shard-parameter test. Each keeps its strictness for the new call (exact folder list, exactly one runner call, exit-code statement, no coverage switch, no `Invoke-PoshQCTest`). WF01 to WF06 and the other tests are unchanged. WF07 to WF09 are new.
  - `tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1`: RS07 pins a direct Pester import in the Linux job. It is updated to require that the job has no direct Pester import and no `Invoke-Pester` call, because the runner's children import Pester in the supported range, which RS06 and RS08 pin.
  - `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1` and the `runs-on` checks are unchanged, because job conditions and runners stay.
  - Acceptance: all tests of the three named suites pass.
- [x] [P2-T2] Add `timeout-minutes: 15` to every job with `runs-on` in `.github/workflows/ci.yml` and in each other `.github/workflows/_*.yml` file that it calls, and add a contract test for it
  - Place the key directly after `runs-on`. The `harness-*.yml` files and jobs that only call another workflow are not changed.
  - New `tests/scripts/workflows/CiJobTimeLimit.Tests.ps1`: TL01 starts from `ci.yml`, follows local `uses:` entries, and requires a whole-number limit from 1 to 15 on each job with `runs-on`. TL02 removes one limit, and adds one job without a limit, in memory and expects a finding for each. TL03 requires that the skipped files are exactly the `harness-*.yml` files reached from `ci.yml` and names the reason.
  - `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1`: rows W06 and W15 are updated, because they pin the exact ordered job keys. W24 is unchanged, because the calling job gets no limit. `CiRequiredGateWorkflow.Tests.ps1`, `CiWorkflow.Tests.ps1`, `NpmAuditGateWorkflow.Tests.ps1`, `ProductRenameGuardWorkflow.Tests.ps1`, `test_quality_checks_workflow_contracts.py`, `test_host_environment_contracts.py`, and `test_ruff_config_alignment.py` are unchanged, because they pin no limit. `extensions/drm-harness/test/package-typecheck-script.test.ts` reads `_drm-harness-extension-tests.yml` but checks only its steps; it is unchanged and runs in CI.
  - Acceptance: TL01 to TL03 and every named suite pass.
- [x] [P2-T3] Write the CI medians to `config/poshqc-shard-weights.json`
  - Source: the JUnit files `SCRATCH/junit/<run>/pester-junit-shard-*.xml` of runs 53187705660, 53183236543, 53182870088, and 53180129551. P3-T2 replaces these values with the medians of runs 53211816674 and 53216604426. A helper under `SCRATCH` calls `ConvertTo-PoshQCShardWeight` once per run with that run's six files.
  - Write only files that run 53187705660 contains. Each value is the median over the runs that contain the file; for an even number of values it is the mean of the two middle values, rounded to whole milliseconds away from zero. The format and ordinal key order stay.
  - `PoshQC.ShardWeights.Tests.ps1` and SH07 in `Select-PythonTestShard.Tests.ps1` are unchanged, because they do not assert committed values.
  - Acceptance: `<FEATURE>/evidence/other/shard-weights.<timestamp>.md` records that `ConvertFrom-PoshQCShardWeightJson` accepts the file, that its keys equal the file set of run 53187705660, that a recalculation of all medians finds zero differences, and the calculated time per shard before and after.
- [x] [P2-T4] Update `scripts/powershell/PoshQC/README.md`, `.github/workflows/README.md`, and the four `execution-environment/SKILL.md` copies
  - PoshQC README (with its bundle copy): the outer-shard parameters, their rules, and the approximate limit of 410 files on Windows; the CI use of the runner; and the median refresh over several full runs in place of the refresh from one run.
  - Workflows README: the runner in both job kinds, the log artifacts, the time limit of every job with the `harness-*.yml` exception, and the fact that a slow runner leads to a clear failure and a repeat.
  - Brief: edit `.agents/skills/execution-environment/SKILL.md` and run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; make the `.claude` copy and both bundle copies byte-identical. Change only the shard command in the PowerShell CI entry of `## CI Shape and Required Checks` and the Pester entry of `## Test Runtime`, which says that CI uses `Invoke-PoshQCTest` directly. Keep the phrases that `test_execution_environment_brief_contracts.py` pins, among them "Files in one shard share a process", which stays true for a child process.
  - Acceptance: `test_execution_environment_brief_contracts.py`, `test_poshqc_bundled_parity.py`, both push-down resource contract suites, `HarnessGeneration.RepoGate.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, and `runtime-tier-wording.Tests.ps1` pass unchanged.
- [x] [P2-T5] [phase-gate] Run the phase gate over the Phase 2 test selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`
  - Acceptance: every stage passes in one clean pass, with zero failed tests.

### Phase 3 — CI Probe

The executor commits and pushes, then ends its run. The orchestrator reads the CI runs, decides, and resumes the executor with a new delegation. Task state stays unchecked until its acceptance condition holds.

- [x] [P3-T1] Add the temporary workflow `.github/workflows/ci-time-probe-1370.yml`, commit, push, and stop
  - It runs on push to `bug/ci-run-exceeds-fifteen-minutes-1370` only, has read-only contents permission, and has one job that calls `_poshqc.yml` with `run-heavy: true`.
  - **Stop point 1.** The executor ends its run and reports the full head commit and the workflow name. It does not wait for CI.
  - Acceptance: the pushed head contains the workflow and is reported.
- [x] [P3-T2] Apply the orchestrator's probe decision in `.github/workflows/_poshqc.yml` and record the comparison in `<FEATURE>/evidence/regression-testing/ci-probe-comparison.<timestamp>.md`
  - Input: the orchestrator's delegation with the run result, the decided worker count, and the decided limits. The decision on the limits uses the slowest recorded time of the slowest file (655 seconds) plus the measured preparation time, not only the time of the probe, because one fast probe does not show that a slower runner stays within 12 minutes. The first probe uses 4 workers. A probe with 3 workers runs only when the orchestrator requests it. Windows-only failures are fixed in the test or the runner, never by an exclusion; a repair outside the Write Set needs the orchestrator's approval in that delegation.
  - Each further change is committed and pushed, and the executor stops again (**stop point 2**, repeated until the normal-suite probe is green). When nothing changes, the first run is the evidence and no push is made.
  - The evidence compares the accepted run with run 53187705660: discovered and executed tests, and the Linux test count, with tests added by this change listed; covered and missed lines; per-file line coverage; time per job; coverage preparation time; the slowest file; and the run link.
  - Acceptance: the normal-suite probe is green, every listed figure has a value from a run artifact or log, and each count or coverage difference has a stated cause.
- [x] [P3-T3] Run the failure probe with the temporary test `tests/scripts/workflows/CiTimeProbeFailure.Tests.ps1`, record it, and remove both temporary files
  - The test fails with a unique message. It is committed and pushed, and the executor stops (**stop point 3**). It can share a run with a worker probe only when the orchestrator states that the timing of that run stays valid.
  - On resumption, `<FEATURE>/evidence/regression-testing/ci-failure-probe.<timestamp>.md` records the run link and that exactly the shard with the test failed, its step printed the unique message from the child log, the log artifact was uploaded, and the merge check failed.
  - Then the workflow and the test are removed in one commit.
  - Acceptance: the evidence states all four observations, and the comparison of the merge base of `origin/main` and `HEAD` with the branch lists neither temporary file.
- [x] [P3-T4] [phase-gate] Run the phase gate over the Phase 3 test selections, which include `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`, and record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`
  - Acceptance: every stage passes in one clean pass, with zero failed tests and without the temporary files.

### Phase 4 — Final QA

Each test suite runs once. It is repeated only after a fix or a launcher queue timeout, because the machine is shared. A failure or a rewritten file restarts the loop at [P4-T1].

- [x] [P4-T1] Run the final static checks and record `<FEATURE>/evidence/qa-gates/powershell-static.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/python-static.<timestamp>.md`
  - PowerShell: format, analyzer, and leak scan. Python: Black in check mode, Ruff, and Pyright.
  - Acceptance: zero reformatted files and zero findings in both artifacts.
- [x] [P4-T2] Run the full Pester suite once through the launcher and record `<FEATURE>/evidence/qa-gates/pester-full.<timestamp>.md`
  - Acceptance: zero failed tests; line coverage is at least 85% for the repository and for both changed PoshQC modules. The artifact records pass type, tier, restart reason, trigger files, duration, counts, and the CI baseline figures. A difference from the CI baseline that comes from the platform is reported, not judged; CI makes that comparison.
- [x] [P4-T3] Run the full pytest suite once through the launcher and record `<FEATURE>/evidence/qa-gates/pytest-full.<timestamp>.md`
  - Acceptance: zero failed tests; line coverage is at least 85% and branch coverage at least 75%. The artifact has the same fields as the Pester artifact.
- [x] [P4-T4] Walk the review templates against the branch and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. Compare with the merge base of `origin/main` and `HEAD`.
  - Include the rows `Superseded statements` and `Multi-runtime edge values` (the latter N/A: the changed rule exists only in PowerShell).
  - Acceptance: every checklist item has a PASS, FAIL, or N/A row, and no FAIL row remains. CI-dependent criteria are marked as open for the orchestrator.

## Orchestrator-Owned Steps

These are not plan tasks: reading the probe runs and deciding worker count and limits; the pull request and its review; AC10 to AC14 on pull request runs (two full runs within 15 minutes, job count and names, test counts, coverage, job times); and the final status of AC15 from the recorded probe. The full Windows coverage comparison for AC12 is repeated on the pull request head. A missed target is reported and its criterion stays open.

No process-reduction ledger entry is needed: no test, check, evidence, or gate is removed.

## Requirement Test Inventory

- R-001 | The runner runs only the `selected` files of the outer shard, as the explicit child list, and batch and worker counts follow them | P1-T1 | TEST: OS01-OUTER-SELECTION
- R-002 | The unchanged manifest text is written before the first child starts; a relative path is resolved against the root | P1-T1 | TEST: OS02-MANIFEST-BEFORE-START
- R-003 | Each of the six incomplete parameter combinations throws before any seam is called | P1-T1 | TEST: OS03-INCOMPLETE-REJECTED
- R-004 | The outer shard combined with `-TestPath` throws before any seam is called | P1-T1 | TEST: OS04-TESTPATH-REJECTED
- R-005 | An index above the count or a blank list path throws before any seam is called | P1-T1 | TEST: OS05-INVALID-VALUE-REJECTED
- R-006 | An outer shard deletes no old coverage file and does not call the path resolver | P1-T1 | TEST: OS06-NO-SCOPED-BRANCH
- R-007 | A failed preparation writes no manifest, starts no child, and returns exit code 1 | P1-T1 | TEST: OS07-PREPARE-FAILURE
- R-008 | A passing outer shard writes the merged JUnit and coverage files, and a failed child gives exit code 1 and its log path | P1-T1 | TEST: OS08-OUTER-RESULT
- R-009 | The preparation uses the given index and count, and the defaults stay 1 and 1 | P1-T1 | TEST: CP09-OUTER-SHARD-PASSED and CP01-PREPARE-ARGUMENTS
- R-010 | The preparation returns `selected`, not `all`, and the unchanged manifest text with its four keys | P1-T1 | TEST: CP10-SELECTED-AND-MANIFEST
- R-011 | Without the new parameters, a full run keeps its behavior and child arguments, apart from the registry key on Windows; a scoped run passes its files through the list file | P1-T1, P3-T2 | TEST: PR01-STARTS-ONE-PROCESS-PER-SHARD, PS07-NO-TESTPATH-NEVER-CALLS-SEAM, CS07-PREPARED-ONCE, TR01-CREATED, and PS14-LIST-FILE-BEFORE-START
- R-012 | The length of the child command does not depend on the number of files | P3-T2 | TEST: PS15-COMMAND-LENGTH-CONSTANT
- R-013 | The matrix, job names, check names, and existing artifact names stay | P2-T1 | TEST: the existing job, matrix, and artifact tests of PoshQcWorkflow.Tests.ps1
- R-014 | The shard job calls the runner with outer shard, explicit worker count, and manifest path | P2-T1 | TEST: the updated shard-parameter test and WF04-SHARD-COUNT-FROM-MATRIX
- R-015 | The duration limit of both job kinds is below the job limit | P2-T1 | TEST: WF07-DURATION-BELOW-JOB-LIMIT
- R-016 | Both job kinds print both logs of each child that did not exit 0 and end with the runner's exit code | P2-T1 | TEST: WF08-FAILURE-LOGS-AND-EXIT
- R-017 | Child logs are uploaded only when the job did not succeed, under names that do not match the download pattern of the merge job | P2-T1 | TEST: WF09-LOG-ARTIFACTS
- R-018 | The Linux job passes exactly both hook folders, 3 workers, and no coverage | P2-T1, P3-T2 | TEST: the updated Linux folder test and Linux fail and no-coverage test
- R-019 | The Linux JUnit file keeps its name, and a missing merged file does not hide the failure | P2-T1 | TEST: the updated Linux JUnit upload test, which requires the existence check before the copy
- R-020 | The Linux job has no direct Pester import or call | P2-T1 | TEST: RS07-WORKFLOW-LINUX-PESTER-RANGE
- R-021 | The weights are the medians of the runs named in spec section 4 for the files of the newest run | P2-T3, P3-T2 | NO-TEST: the source files are not in the repository; the recalculation in the shard-weights evidence shows zero differences
- R-022 | The PoshQC README states the median refresh | P2-T4 | NO-TEST: prose; the self-review checks it, and the parity test checks the bundle copy
- R-023 | Every job reached from `ci.yml` in scope has a limit, and a job without one is reported | P2-T1, P2-T2 | TEST: TL01-EVERY-JOB-HAS-LIMIT and TL02-MISSING-LIMIT-DETECTED
- R-024 | The `harness-*.yml` exception is exact and named | P2-T2 | TEST: TL03-HARNESS-EXCEPTION
- R-025 | The pinned job keys of `select` and `verify` include the limit | P2-T2 | TEST: rows W06 and W15 of HarnessSelfTestWorkflow.Tests.ps1
- R-026 | The brief and module mirrors are equal to their sources | P1-T1, P2-T4 | TEST: test_poshqc_bundled_parity.py and test_execution_environment_brief_contracts.py
- R-027 | The runner works on Windows with equal test counts, equal coverage, and recorded times | P3-T2 | NO-TEST: only a hosted runner can show it; the probe comparison records it
- R-028 | A failing test fails its shard and its log is printed and uploaded | P3-T3 | NO-TEST: only a hosted runner can show it; the failure-probe evidence records it
- R-029 | The temporary workflow and test are not in the pull request | P3-T3 | NO-TEST: a repository comparison shows it; the evidence records the comparison
- R-030 | The full local toolchain passes | P4-T1, P4-T2, P4-T3 | TEST: the full Pester and pytest suites

## Pre-Mortem

- Review checklists: a reviewer may see a weaker workflow assertion or a job without a limit. P2-T1 states the strictness of each updated test, TL01 finds every job, and TL03 names the exception. P4-T4 walks the templates.
- Coverage: child hits could be lost or paths could differ on Windows. CP and OS cases cover the new code, and P3-T2 compares covered and missed lines and per-file figures with the merge-base run.
- Mirror parity: both modules, the PoshQC README, and the brief have copies. P1-T1 and P2-T4 change each copy in the same commit; P2-T4 is the brief-update task, because the brief states the former shard command.
- File size: `PoshQC.Parallel.psm1` has 633 lines and stays below 700. New runner tests go into a new file.
- Test isolation: the tests use seams and create no file or process. The gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each repeated only after a fix; Jest normally uses its parallel workers but is not run here, because no TypeScript file changes. Collisions that the concurrent children show are repaired in the test.
- CI-only behavior: Windows process start, exit codes, artifact names, and times cannot be shown locally. Phase 3 shows them before the pull request, with explicit stop points.
- Evidence: a fast run alone does not prove the target. The plan records both probes with links and leaves the CI-dependent criteria open until the orchestrator has measured them.

## Write Set

- `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` (modify)
- `scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` (modify)
- `scripts/powershell/PoshQC/README.md` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Parallel.psm1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.ParallelCoverage.psm1` (modify)
- `extensions/drm-harness/resources/powershell/PoshQC/README.md` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.ParallelOuterShard.Tests.ps1` (create)
- `tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverage.Tests.ps1` (modify)
- `tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1` (modify)
- `.github/workflows/ci.yml` (modify)
- `.github/workflows/_build-check.yml` (modify)
- `.github/workflows/_docs-validation.yml` (modify)
- `.github/workflows/_drm-harness-extension-tests.yml` (modify)
- `.github/workflows/_harness-self-test.yml` (modify)
- `.github/workflows/_npm-audit-gate.yml` (modify)
- `.github/workflows/_poshqc.yml` (modify)
- `.github/workflows/_product-rename-guard.yml` (modify)
- `.github/workflows/_quality-checks.yml` (modify)
- `.github/workflows/_root-typescript-tests.yml` (modify)
- `.github/workflows/_security-scan.yml` (modify)
- `.github/workflows/_shell-coverage.yml` (modify)
- `.github/workflows/README.md` (modify)
- `.github/workflows/ci-time-probe-1370.yml` (create)
- `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` (modify)
- `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1` (modify)
- `tests/scripts/workflows/CiJobTimeLimit.Tests.ps1` (create)
- `tests/scripts/workflows/CiTimeProbeFailure.Tests.ps1` (create)
- `config/poshqc-shard-weights.json` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
