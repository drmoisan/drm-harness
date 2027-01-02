# python-coverage-shard-pushes-ci-past-15-minutes (Spec)

- **Issue:** #1378
- **Parent (optional):** #1370 (this is its remainder)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T04-45
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug

## Context
- A full CI run on `main` took 15.4 minutes (run 53244560893). The owner's limit is 15 minutes.
- `Python 3.13 coverage shard 2` took 11.5 minutes in that run. The combine job and the gate wait for it and add about 2.5 minutes.
- Hosted runners differ in speed by a factor of about 1.4. The limit is exceeded on slow runners. Severity: medium.

## Repro & Evidence
- Compare the step `Run tests with Pytest and coverage` of shard 2 in the runs 53242683843 and 53244560893: 450 s and 630 s.
- In the slow run, shard 2 was 95% done 254 s before its end. The tests sum to 1,401 s, which is 350 s for each of 4 workers.
- Evidence: `evidence/baseline/python-shard-timing.2027-01-02T04-29.md`, `evidence/baseline/xdist-schedule-simulation.2027-01-02T04-30.md`, `evidence/baseline/ci-baseline.2027-01-02T04-29.md`.
- Research: `research/2027-01-02T04-32-python-shard-scheduling-research.md`.

## Root Cause Analysis
- pytest-xdist uses the mode `load` by default. It gives each worker a large block of consecutive tests and never takes a block back.
- The slow blast-radius tests are consecutive. One worker runs them alone at the end, while the other workers are idle.
- A simulation with the measured test times reproduces this. In shard 2 of the slow run, the last worker ends 189 s after the one before it with `load`, and 28 s after it with `worksteal`.

## Scope & Non-Goals
- In scope: the scheduling mode of the shard job, its contract test, and a check for repeated tests in the combine job.
- Out of scope: a third shard, time weights, the Python 3.11 and 3.12 jobs, Shell Coverage, and the files of #1368 and #1367.

## Proposed Fix
1. `.github/workflows/_quality-checks.yml`, job `python-coverage-shard`, step `Run tests with Pytest and coverage`: add `--dist worksteal` to the pytest command. Add a short comment that gives the reason. A worker that runs out of tests then takes tests from the longest queue.
2. `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`: add one test that pins the flag and its value in the shard step.
3. `scripts/ci/Select-PythonTestShard.ps1`, function `Test-PythonTestShardResult` (Verify mode, combine job): throw when one test id occurs more than once in the JUnit reports of all shards.
   - The test id is `classname` plus `name` of a `testcase` element. The comparison is case-sensitive.
   - The error message names the repeated test. The entry function maps the error to exit code 1, as today.
   - Reports without `testcase` elements stay valid.
   - The existing check already requires that the JUnit counts sum to the collected count. Both checks together show that each test ran exactly once.

### Invariants
- The shard matrix stays `[1, 2]`. Job names, artifact names, thresholds, and time limits do not change.
- The pytest command of the Python 3.11 and 3.12 jobs does not change. `pyproject.toml` gets no xdist flag.
- No test and no check is removed. No new dependency is needed; pytest-xdist 3.8.0 supports the mode.

## Performance Expectation
- All values in this section are estimates, not measurements.
- The 7-minute aim applies to the Python shards only. On a normal runner, shard 2, the longer one, is estimated at 5.8 to 7.3 minutes. It can therefore miss the aim slightly.
- On a slow runner, shard 2 is estimated at 8.3 to 9.9 minutes, and the whole run at 12.2 to 13.8 minutes.
- Shell Coverage does not meet the 7-minute aim: its median is 8.6 minutes and its maximum in 30 runs is 10.5. It has reserve because only the gate follows it, which takes about 0.5 minutes.

## Assumptions & Constraints
- No test id occurs twice in the reports of run 53244560893. Confirm this before the check is added.
- A comparison of test ids and coverage with run 53244560893 needs the same base. If `main` changes before the pull request's run, list the tests and the coverage change that came from `main` separately.
- The mode runs with 4 workers only in CI. A local pass does not prove the time saving.
- Confirmed: the JUnit reports of runs 53242683843 and 53244560893 hold the same 17,713 test ids, and no id occurs twice.

## Test Strategy
- Workflow contract (pytest): the shard step has `--dist` with the value `worksteal`.
- Verify mode (Pester, `tests/scripts/ci/Select-PythonTestShard.Tests.ps1`): a repeated id inside one report and a repeated id across two reports each throw and name the test; ids that differ only in case pass; unique ids pass. Existing tests cover reports without `testcase` elements.
- Toolchain: Black, Ruff, Pyright, and pytest; PoshQC format, analyze, and test; actionlint for the workflow.
- CI: measure full runs of the pull request and store the results under `evidence/qa-gates/`.

## Acceptance Criteria
- [ ] The step `Run tests with Pytest and coverage` of job `python-coverage-shard` runs pytest with `--dist worksteal`, and a comment gives the reason. The matrix, names, artifacts, thresholds, limits, and the other pytest command are unchanged.
- [ ] A contract test in `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` fails when the flag or its value is missing from the shard step, and passes with the change.
- [ ] `Test-PythonTestShardResult` throws and names the test when one test id occurs more than once in the JUnit reports of all shards. The comparison is case-sensitive. Reports without `testcase` elements stay valid.
- [ ] Pester tests cover a repeated id inside one report, a repeated id across reports, ids that differ only in case, and unique ids, and they pass.
- [ ] The local toolchain passes for the changed Python, PowerShell, and workflow files. Line coverage of `scripts/ci/Select-PythonTestShard.ps1` is at least 85% and not below its baseline of 89.86%.
- [ ] CI-dependent: the pull request's run has the same jobs, job names, and artifact names as an earlier run of the same event type.
- [ ] CI-dependent: the set of Python test ids equals that of the merge-base run 53244560893 (8ae47115e), apart from tests that this change adds.
- [ ] CI-dependent: combined Python line and branch coverage are not below run 53244560893 (98.02% and 95.56%), and the thresholds stay at 85 and 75.
- [ ] CI-dependent: two full runs on the pull request each end within 15 minutes of the first job start. For each run, the total, the longest job, and the reserve are reported, with queue time separate.
- [ ] CI-dependent: no Python shard job takes more than 10.5 minutes in either run.
- [ ] CI-dependent: the long tail is gone. In each Python shard job of both runs, the worker use is at least 0.75. Worker use is the sum of the JUnit test times divided by 4 times the seconds from the first test result to the end of pytest in the log. In run 53244560893 it was 0.54 in shard 1 and 0.64 in shard 2.
- [ ] If a CI-dependent target is missed, the measurement is reported, that criterion stays open, and a second measure is decided: time weights if the test times of the shards differ by more than 25% of their sum, otherwise a third shard. If no target is missed, this is recorded.

## Risks & Mitigations
- Tests get new neighbours on a worker, which can expose a hidden dependency between tests. Treat this as a test defect and fix it. Do not repeat the run until it passes.
- One fast run is not proof, because runner speed differs. Report the sum of test times together with the elapsed time.
- Branch coverage can differ slightly between runs. Report any difference with its cause.
- Rollback: remove the flag and its contract test. The check for repeated tests can stay.

## Rollout & Follow-up
- The change takes effect with the merge. It needs no migration.
- A second measure is a separate decision and is not part of this change.
- Link: https://github.com/drmoisan/drm-harness/issues/1378
