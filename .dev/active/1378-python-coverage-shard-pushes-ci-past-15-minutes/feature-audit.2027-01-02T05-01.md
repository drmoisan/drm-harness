# Feature Audit: Python coverage shard pushes CI past 15 minutes (#1378)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
**Base Branch:** `origin/main`
**Head Branch:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378`
**Work Mode:** `full-bug`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/python-coverage-shard-pushes-ci-past-15-minutes-1378` (commit `a9b76cfec08e9a0cf874e2572034420036a4aba6`)
- **Merge base:** `8ae47115e8fe1efee44c4d5d14f26d2abc15383d` (also the current head of `origin/main`)
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, stored reports of two CI runs, and the probes of this review
- **Feature folder used:** `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 25 files.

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

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC1 | PASS | Workflow diff: one changed line, two comment lines | git diff; contract tests | Thresholds and limits are not in the diff |
| 2 | AC2 | PASS | Recorded failing runs; in-memory mutation by this review | mutation script; full pytest run | M1: an additional overriding form is not detected. The criterion names only a missing flag or value |
| 3 | AC3 | PASS | Old and new function compared on 13 forms and on the real reports | probe script | All conditions confirmed |
| 4 | AC4 | PASS | Six SH13 cases have the status Passed in `artifacts/pester/pester-junit.xml` | JUnit file read |  |
| 5 | AC5 | PASS | Static and full-suite artifacts; 68 of 75 lines, 90.67% | raw coverage report read |  |
| 6 | AC6 | UNVERIFIED | Waits for CI | CI run of the pull request | The diff changes no name |
| 7 | AC7 | UNVERIFIED | Waits for CI | CI run of the pull request | Baseline has 17713 unique ids; the branch adds one test |
| 8 | AC8 | UNVERIFIED | Waits for CI | CI run of the pull request | Local totals are equal to the baseline |
| 9 | AC9 | UNVERIFIED | Waits for two CI runs | CI runs of the pull request | Estimate: 12.2 to 13.8 minutes on a slow runner |
| 10 | AC10 | UNVERIFIED | Waits for two CI runs | CI runs of the pull request | Estimate for shard 2 on a slow runner: 8.3 to 9.9, maximum 10.6 |
| 11 | AC11 | UNVERIFIED | Waits for two CI runs | CI runs of the pull request | The baseline values 0.54 and 0.64 follow from the recorded figures |
| 12 | AC12 | UNVERIFIED | Depends on AC6 to AC11 | CI runs of the pull request |  |

### Requirement test inventory

The plan has 21 rows. For each row, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds.

---

## Summary

**Overall Feature Readiness:** all five criteria that can be verified before the pull request pass. Seven criteria wait for CI.

**Criteria summary:**
- **PASS:** 5 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 7 criteria (AC6 to AC12, which need CI results)
- **FAIL:** 0 criteria

**Recommended follow-up verification steps:**

1. Push the reviewed head and open the pull request.
2. Measure two full runs for AC6 to AC11, and record the result for AC12.

---

## Acceptance Criteria Check-off

AC1 to AC5 were already checked. This review verified them independently and keeps the boxes checked. It changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/spec.md`
- Total AC items: 12
- Checked off (delivered): 5
- Remaining (unchecked): 7
- Items remaining: AC6 to AC12, which need CI results

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 12 | 5 | 7 | All unchecked criteria need CI results |
