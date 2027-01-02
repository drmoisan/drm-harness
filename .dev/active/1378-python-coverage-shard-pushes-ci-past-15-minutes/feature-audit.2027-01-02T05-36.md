# Feature Audit: Python coverage shard pushes CI past 15 minutes (#1378)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
**Base Branch:** `origin/main`
**Head Branch:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378`
**Work Mode:** `full-bug`
**Audit Type:** Final review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378` (commit `12bc863fa2979eee707cb7a590673747187c71a0`)
- **Merge base:** `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` (`origin/main` is now at `f9e9681cc`, after #1379)
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: job data, logs, and artifacts of the runs 53244560893, 53242683843, 53251911295, and 53253179078, downloaded again by this review
- **Feature folder used:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `full-bug`.
- **Scope note:** full branch diff, 33 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (12 criteria). The source has no numbers; AC1 to AC12 follow its order. AC6 to AC12 are shortened here.

### Acceptance criteria

- AC1: The step `Run tests with Pytest and coverage` of job `python-coverage-shard` runs pytest with `--dist worksteal`, and a comment gives the reason. The matrix, names, artifacts, thresholds, limits, and the other pytest command are unchanged.
- AC2: A contract test in `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py` fails when the flag or its value is missing from the shard step, and passes with the change.
- AC3: `Test-PythonTestShardResult` throws and names the test when one test id occurs more than once in the JUnit reports of all shards. The comparison is case-sensitive. Reports without `testcase` elements stay valid.
- AC4: Pester tests cover a repeated id inside one report, a repeated id across reports, ids that differ only in case, and unique ids, and they pass.
- AC5: The local toolchain passes for the changed Python, PowerShell, and workflow files. Line coverage of `scripts/ci/Select-PythonTestShard.ps1` is at least 85% and not below its baseline of 89.86%.
- AC6: (CI-dependent) The pull request's run has the same jobs, job names, and artifact names as an earlier run of the same event type.
- AC7: (CI-dependent) The set of Python test ids equals that of the merge-base run 53244560893, apart from tests that this change adds.
- AC8: (CI-dependent) Combined Python line and branch coverage are not below run 53244560893 (98.02% and 95.56%), and the thresholds stay at 85 and 75.
- AC9: (CI-dependent) Two full runs on the pull request each end within 15 minutes of the first job start, with the required figures reported.
- AC10: (CI-dependent) No Python shard job takes more than 10.5 minutes in either run.
- AC11: (CI-dependent) In each Python shard job of both runs, the worker use is at least 0.75.
- AC12: If a CI-dependent target is missed, the measurement is reported and a second measure is decided. If no target is missed, this is recorded.

---

## Acceptance Criteria Evaluation

Run 1 is 53251911295 and run 2 is 53253179078. Both are first attempts, of the event type `pull_request`, and successful.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC1 | PASS | Workflow diff: one changed line, two comment lines; the CI logs show the command | git diff; job logs |  |
| 2 | AC2 | PASS | In-memory mutation of the current test: a missing flag and a wrong value fail | mut.py | The test also rejects an added `--dist` |
| 3 | AC3 | PASS | Diff read; SH13 and SH09 cases; comparison of old and new function in the first review | pester-junit.xml | Unchanged since the first review |
| 4 | AC4 | PASS | Six SH13 cases of the suite have the status Passed | pester-junit.xml |  |
| 5 | AC5 | PASS | Static and full-suite artifacts; 68 of 75 lines, 90.67% | raw coverage report read; Black and Ruff on the later test change | Pyright passed in CI on `b8c9fd7b5` |
| 6 | AC6 | PASS | Run 1 and run 53242683843 have the same 39 job names, the same 33 executed jobs, and the same 13 artifact names | jobs.py | See the note on run 2 below |
| 7 | AC7 | PASS | 17,714 ids in each run, none repeated. Only the new contract test is added; none is missing | use.py |  |
| 8 | AC8 | PASS | 35,901 of 36,625 lines (98.02%) and 13,313 of 13,932 branches (95.56%) in the baseline and both runs; the log shows `--min-line 85 --min-branch 75` | use.py; combine job logs | No file differs from the baseline |
| 9 | AC9 | PASS | Run 1: 10.77 minutes, reserve 4.2. Run 2: 13.43 minutes, reserve 1.6. Longest jobs 9.72 and 8.73. Longest waits 0.88 and 3.55 | jobs.py | The evidence file reports all required figures, with the wait separate |
| 10 | AC10 | PASS | 7.55, 7.90, 8.67, and 4.12 minutes | jobs.py |  |
| 11 | AC11 | PASS | 0.914, 0.893, 0.932, and 0.836; baseline 0.538 and 0.635 | use.py | The result is the same when the time starts at the worker message |
| 12 | AC12 | PASS | `ci-run-measurement.2027-01-02T05-32.md` records that no target was missed | file read |  |

### Note on run 2 and AC6

Run 2 has two more executed jobs (the PowerShell harness self-tests) and their two coverage artifacts. Two displayed names also differ, because GitHub shows a called job under a longer name when it runs than when it is skipped. The cause is not this change: the event had the older base `8ae47115e`, while GitHub merged the head with `f9e9681cc`. The self-test selection therefore saw the change to `harness-powershell.yml` from #1379. The criterion names one run of the pull request, and run 1 satisfies it exactly.

### Requirement test inventory

The plan has 21 rows. For each row, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds.

---

## Summary

**Overall Feature Readiness:** all twelve criteria are met.

**Criteria summary:**
- **PASS:** 12 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Limits of the evidence:** two runs do not cover every runner speed. Shard 1 of run 2 had more test time (1,476 s) than shard 2 of the slow baseline run (1,401 s), and its pytest step took 459 s instead of 633 s. This supports the saving on a slow runner.

**Recommended follow-up verification steps:**

1. Push the final head and wait for the CI gate before the merge.

---

## Acceptance Criteria Check-off

All twelve boxes were already checked. The orchestrator checked AC6 to AC12 after the CI runs. This review verified each criterion independently and keeps all boxes checked. It changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/spec.md`
- Total AC items: 12
- Checked off (delivered): 12
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 12 | 12 | 0 | Every check-off was verified |
