# ci-run-exceeds-fifteen-minutes (Spec)

- **Issue:** #1370
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Ready for planning
- **Version:** 0.2
- **Work Mode:** full-bug (this file is the only acceptance-criteria source)

## Context
A full CI run takes longer than 15 minutes on every measured run, and one run took 73 minutes. The PowerShell shard jobs are the cause: each runs its test files one after another in one process. The owner set the limit on 2027-01-01: no more than 15 minutes.

- Environment: GitHub-hosted `windows-latest` and `ubuntu-latest` runners.
- Severity: High. Every pull request waits for a full run at least twice: on the branch and on `main`.
- Research: `research/2027-01-01T21-05-ci-shard-concurrency-research.md`. This spec governs where the two differ.

## Repro & Evidence
1. Start a full CI run on `main` or on a pull request that is not records-only.
2. Read the duration of the `poshqc / PowerShell QC shard` jobs.

- Expected: the run ends within 15 minutes, and a hung or very slow job cannot run for an hour.
- Actual: the slowest shard job took 18.5, 73.1, 21.0, 21.3, and 21.9 minutes in runs 53187705660, 53186836659, 53183236543, 53182870088, and 53180129551. Jobs also queue for up to 9 minutes when runs overlap.

## Scope & Non-Goals
In scope: the outer-shard parameters of the concurrent runner, the shard and Linux hook-suite jobs, the shard weights, job time limits, their tests, and the affected documents and mirrors.

Out of scope:
- Individual slow test files and the integration lane (#1307).
- `Install-PoshQCTools` (#1368).
- More CI jobs.
- `.claude/settings.json`.
- Removal or weakening of any test or check.

## Root Cause Analysis
- Measured: 65 to 68 minutes of Pester file time per run, with one test process in each shard job.
- Measured: the coverage report adds 1.7 to 2.5 minutes to each shard.
- Measured: the shards are uneven (8.2 to 15.2 minutes of tests in one run). The stored weights do not match the CI times.
- Measured: in the 73-minute run no single test hung; the runner was about four times slower. The cause on the runner is not known.
- No job in `ci.yml` or in the workflows it calls has a time limit, so the default of 360 minutes applies.
- CI does not use the concurrent runner from #1364 (`Invoke-PoshQCParallelTest`). It has not been run on Windows.

## Proposed Fix

### 1. Outer shard in the concurrent runner
Files: `PoshQC.Parallel.psm1` and `PoshQC.ParallelCoverage.psm1` in `scripts/powershell/PoshQC/`.

- `Invoke-PoshQCParallelTest` gets `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`. They are used all together and never with `-TestPath`. Any other combination throws before any work.
- `Initialize-PoshQCParallelCoverage` takes the index and count (defaults 1 and 1) and returns the selected files.
- The outer manifest is written unchanged to `-ShardFileListPath` before the first child process starts. Its keys stay `shardIndex`, `shardCount`, `all`, and `selected`.
- Children receive the selected files as the explicit `-ScanFolders` list, which each child reads from `artifacts/pester/parallel/test-files.txt`. The child command has no file names, because the probe showed that a long list in the command text makes every test slower. This replaces the research proposal to read the list from the manifest.
- Without the new parameters, a full run keeps its behavior, child arguments, and test assertions, except that on Windows the runner opens or creates the registry key of Pester before the first child starts. A scoped run (`-TestPath`) now writes its files to the same list file, and its children read that file. The tests of this path are updated.

### 2. Shard job in `_poshqc.yml`
- The matrix, job names, check names, and existing artifact names stay.
- The job calls the runner with coverage, the outer shard, an explicit `-WorkerCount` (4; 3 if the probe shows that it is better), and a `-DurationLimitMinutes` below the job limit (starting value 12).
- On a failure the step prints the log and error log of each child that did not exit 0. This includes a stopped child, which has no exit code. The step always ends with the runner's exit code.
- Child logs are uploaded as a separate artifact only when the job did not succeed. Its name does not match `poshqc-test-results-shard-*`, so the merge job does not read it.

### 3. Linux hook-suite job
- The same runner with `-TestPath` for `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks`, 3 workers with 500 files per batch (the probe showed no gain from 4 workers), no coverage, a duration limit below the job limit, and the same failure form.
- The merged JUnit file is copied to its current name, `pester-junit-linux-hooks.xml`. If no merged file exists after a failure, the copy does not hide the original failure.
- Two effects are accepted: tests run in the PoshQC module session, as the Windows shards do, and a test stops at its first failed assertion.

### 4. Shard weights
- `config/poshqc-shard-weights.json` holds the per-file median of the CI JUnit times of runs 53211816674 and 53216604426. These are the two newest probe runs with concurrent child processes and six passing shards. Times from runs before this change do not fit, because files that start processes take longer when four processes run at the same time.
- The values come from the existing `ConvertTo-PoshQCShardWeight`, run once per CI run. The README states how to refresh them.

### 5. Job time limits
- Every job with `runs-on` in `ci.yml`, and in each `_*.yml` workflow that it calls, gets `timeout-minutes`. The starting value is 15; measurement confirms or corrects it.
- A contract test finds the jobs by starting from `ci.yml`, so a new job without a limit fails the test.
- Exception: the jobs in `harness-*.yml`. These files ship to destination repositories, and a limit would change CI there. The test names this exception.
- A limit applies to one job and does not by itself keep the whole run within 15 minutes. It also does not make a slow runner fast: on a very slow runner the job fails clearly and the run must be repeated.

### 6. Documents and mirrors
- `scripts/powershell/PoshQC/README.md` and `.github/workflows/README.md`.
- The `execution-environment/SKILL.md` copies under `.claude/skills/`, `.agents/skills/`, and the matching bundles in `extensions/drm-harness/resources/`. Change only facts that become false.
- The PoshQC bundle copies under `extensions/drm-harness/resources/powershell/PoshQC/`.

### 7. Measurement before the pull request
- A temporary workflow on the item branch calls `_poshqc.yml` on push to that branch, because the login cannot dispatch runs. It is removed before the pull request.
- One probe includes a deliberately failing test. The test is removed afterwards.
- Compare with the merge-base run: test counts, line coverage, per-file coverage, and time per job. Record preparation time and the slowest file.

## Assumptions, Constraints, Dependencies
- Assumption, not verified: the runner works on Windows. The probe must show it.
- The slowest single file took 333, 395, 632, and 655 seconds in runs 53187705660, 53183236543, 53182870088, and 53180129551. It is the lower bound for its shard until #1307 reduces it. The progress limit of the runner must stay above this time.
- A changed file under `scripts/powershell/PoshQC/` and its bundle copy change in the same commit.
- Overlap with #1307: `_poshqc.yml`, its workflow test, the workflows README, and the execution-environment brief.
- Overlap with #1368: the PoshQC tool install and possibly the install steps in `_poshqc.yml`.
- Merge #1370 first; the other items then update their branches.

## Data / API / Config Impact
- New optional runner parameters; existing calls keep their parameters, result, and merged files; a scoped run also writes its list file.
- New content, same format, in `config/poshqc-shard-weights.json`.
- New log artifacts exist only for jobs that did not succeed.

## Test Strategy
Unit tests use the injected seams of the existing suites: no temporary files and no real processes.

- Runner: the `PoshQC.Parallel*.Tests.ps1` suites cover selection, the order of manifest and first start, each rejected parameter combination, and unchanged arguments.
- Workflow: `PoshQcWorkflow.Tests.ps1` covers both job kinds, the limits, and the log artifact name. Changed assertions stay as strict as before.
- Time limits: the new contract test, and the pinned job keys for `select` and `verify` in `HarnessSelfTestWorkflow.Tests.ps1`.
- Mirrors: `test_poshqc_bundled_parity.py` and `test_execution_environment_brief_contracts.py`.
- Toolchain: PoshQC format, analyze, and test; for changed Python tests also Black, Ruff, Pyright, and Pytest.

## Acceptance Criteria
If a target is missed, the measurement is reported and the criterion stays open. The target does not change. "Merge-base run" is the full CI run on the merge base.

- [x] AC1: With `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`, the runner runs only the selected files of that outer shard, and the unchanged manifest is written before the first child starts. Unit tests show both.
- [x] AC2: The runner throws before any work when only some of these parameters are given, or when they are combined with `-TestPath`. Unit tests cover these cases.
- [x] AC3: Without the new parameters, a full run keeps its behavior and child arguments, apart from the registry key named in section 1, and its existing runner tests pass with their assertions unchanged. A scoped run (`-TestPath`) passes its files to the children through `artifacts/pester/parallel/test-files.txt`. Unit tests show both.
- [x] AC4: The shard job calls the runner with the outer shard, an explicit worker count, and a duration limit below the job limit. The Linux job calls it with both hook-suite folders, no coverage, and 3 workers, and its JUnit file keeps its name. Workflow tests check this.
- [x] AC5: Both job kinds print the logs of each child that did not exit 0, exit with the runner's exit code, and upload child logs under a separate name only when the job did not succeed. That name does not match `poshqc-test-results-shard-*`. Workflow tests check this.
- [x] AC6: `config/poshqc-shard-weights.json` holds the per-file medians of the runs named in section 4, and the PoshQC README states how to refresh them.
- [x] AC7: Every job in the scope of section 5 has `timeout-minutes`. The contract test derives the jobs from `ci.yml`, fails for a job without a limit, and names the `harness-*.yml` exception.
- [x] AC8: The documents in section 6 match the new behavior, and the mirror and brief contract tests pass.
- [x] AC9: The full local toolchain passes, and the temporary workflow and the failing probe test are not in the pull request diff.
- [x] AC10 (CI-dependent): The shard matrix, job names, check names, existing artifact names, and the number of jobs in a full run equal those before the change, compared with a full run of the same event type (38 jobs on `main`, 32 to 38 on a pull request, depending on the harness self-test selection).
- [x] AC11 (CI-dependent): The number of discovered tests equals that of the merge-base run, apart from tests that this change adds, and the completeness and count checks pass. The same comparison holds for the Linux job.
- [x] AC12 (CI-dependent): Merged PowerShell line coverage is not below the merge-base run (97.3%), and no changed PowerShell production file is below 85%.
- [x] AC13 (CI-dependent): At least two full CI runs on the pull request each end within 15 minutes of the start of their first job. Queue time is reported separately.
- [ ] AC14 (CI-dependent): Each PowerShell job takes about 8 minutes or less on a normal runner.
- [x] AC15 (CI-dependent): The failure probe shows that a shard with a failing test fails, prints the log of the failed child, and uploads it. The run link is recorded under `evidence/`.

## Risks & Mitigations
- Tests may collide or exceed their own time limits under load. Repair the test; do not exclude it.
- Four workers may slow the slowest file too much. Compare with three workers in the probe.
- A 15-minute job limit may stop a run on a slow runner. The failure is clear, and the run is repeated.
- Merged coverage may differ from the single-process figure. Compare line counters before the pull request.
- If a job stops before its JUnit files are merged, the usual result file is missing. The printed and uploaded logs hold the failure details.

## Rollout & Follow-up
- Rollback: revert the change; no data migration is needed.
- After merge, compare the next full runs on `main` with the 15-minute target.
- Refresh the weights when #1307 has changed the slow files.
