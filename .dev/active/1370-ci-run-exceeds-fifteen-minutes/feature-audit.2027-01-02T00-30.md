# Feature Audit: CI run exceeds fifteen minutes (#1370)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
**Base Branch:** `origin/main`
**Head Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance audit

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/ci-run-exceeds-fifteen-minutes-1370` (commit `a87dd9e94196526c330ae4cdeb58f7829556e7df`)
- **Merge base:** `33276909de457bf6c5f9412f8905c5af7d8ddaec`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: raw coverage and JUnit reports, a selection run on the reviewed head, and GitHub data of the probe runs
- **Feature folder used:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 69 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (15 criteria)

### Acceptance criteria

- AC1: With `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`, the runner runs only the selected files of that outer shard, and the unchanged manifest is written before the first child starts. Unit tests show both.
- AC2: The runner throws before any work when only some of these parameters are given, or when they are combined with `-TestPath`. Unit tests cover these cases.
- AC3: Without the new parameters, the existing runner tests for behavior and child arguments pass with their assertions unchanged.
- AC4: The shard job calls the runner with the outer shard, an explicit worker count, and a duration limit below the job limit. The Linux job calls it with both hook-suite folders, no coverage, and 3 workers, and its JUnit file keeps its name. Workflow tests check this.
- AC5: Both job kinds print the logs of each child that did not exit 0, exit with the runner's exit code, and upload child logs under a separate name only when the job did not succeed. That name does not match `poshqc-test-results-shard-*`. Workflow tests check this.
- AC6: `config/poshqc-shard-weights.json` holds the per-file medians of the runs named in section 4, and the PoshQC README states how to refresh them.
- AC7: Every job in the scope of section 5 has `timeout-minutes`. The contract test derives the jobs from `ci.yml`, fails for a job without a limit, and names the `harness-*.yml` exception.
- AC8: The documents in section 6 match the new behavior, and the mirror and brief contract tests pass.
- AC9: The full local toolchain passes, and the temporary workflow and the failing probe test are not in the pull request diff.
- AC10 (CI-dependent): The shard matrix, job names, check names, existing artifact names, and the number of jobs in a full run equal those before the change, compared with a full run of the same event type (38 jobs on `main`, 32 to 38 on a pull request, depending on the harness self-test selection).
- AC11 (CI-dependent): The number of discovered tests equals that of the merge-base run, apart from tests that this change adds, and the completeness and count checks pass. The same comparison holds for the Linux job.
- AC12 (CI-dependent): Merged PowerShell line coverage is not below the merge-base run (97.3%), and no changed PowerShell production file is below 85%.
- AC13 (CI-dependent): At least two full CI runs on the pull request each end within 15 minutes of the start of their first job. Queue time is reported separately.
- AC14 (CI-dependent): Each PowerShell job takes about 8 minutes or less on a normal runner.
- AC15 (CI-dependent): The failure probe shows that a shard with a failing test fails, prints the log of the failed child, and uploads it. The run link is recorded under `evidence/`.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC1 | PASS | OS01 and OS02 | selection run on the head; diff read | Passed on the reviewed head |
| 2 | AC2 | PASS | OS03 and OS04 | selection run on the head; diff read | Passed on the reviewed head |
| 3 | AC3 | PARTIAL | PS02, PS07, and the unchanged `PoshQC.ParallelRunner.Tests.ps1`; changed assertions in PS01, CS01, CS04, CS05, and CS09 | selection run on the head; diff read | Met for a full run. Not met for a scoped run, whose child arguments and assertions changed (F1) |
| 4 | AC4 | PASS | PoshQcWorkflow tests and WF07 | selection run on the head; diff read | Commit `1b1ad1111` changed the worker count in this criterion from 4 to 3 after the measurement. The spec text of section 3 and the workflow agree |
| 5 | AC5 | PASS | WF08 and WF09; run 53207536075 | selection run on the head; diff read |  |
| 6 | AC6 | PASS | Reviewer recalculation from both source runs; README | selection run on the head; diff read | 0 differences |
| 7 | AC7 | PASS | TL01 to TL03 | selection run on the head; diff read |  |
| 8 | AC8 | PASS | Parity and brief tests: 28 passed; equal hashes | selection run on the head; diff read |  |
| 9 | AC9 | PASS | Final static and full-suite artifacts; branch diff | selection run on the head; diff read | The full runs are older than the merge of `origin/main`; the reviewer repeated the selection on the merged tree |
| 10 | AC10 | UNVERIFIED | Waits for CI on the pull request | CI run of the pull request | The diff changes no job or artifact name |
| 11 | AC11 | UNVERIFIED | Waits for CI on the pull request | CI run of the pull request | Probe: 37918 tests against 37872, with 46 added tests; Linux 19667 in both |
| 12 | AC12 | UNVERIFIED | Waits for CI on the pull request | CI run of the pull request | Probe: 97.31% |
| 13 | AC13 | UNVERIFIED | Waits for two runs on the pull request | CI run of the pull request | Probe: PowerShell group 11.3 minutes |
| 14 | AC14 | UNVERIFIED | Waits for CI on the pull request | CI run of the pull request | Probe with the old weights: 4.3 to 8.4 minutes for the shards, 8.5 static, 8.3 Linux |
| 15 | AC15 | PASS | `ci-failure-probe.2027-01-01T23-45.md`; job results and artifact list read by the reviewer | selection run on the head; diff read |  |

### Requirement test inventory

The plan has 30 rows. For 27 rows, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds. Three rows do not hold as written (F1):

- R-011: "do not change" is true for a full run only.
- R-012: the README no longer states the command-length limit. The child command now has a constant length, which PS15 tests.
- R-018: the row states 4 workers; the workflow, its test, and the spec have 3.

---

## Summary

**Overall Feature Readiness:** PARTIAL. AC3 needs a correction of its text, and five criteria wait for CI.

**Criteria summary:**
- **PASS:** 9 criteria
- **PARTIAL:** 1 criterion (AC3)
- **UNVERIFIED:** 5 criteria (AC10 to AC14, CI-dependent)
- **FAIL:** 0 criteria

**Recommended follow-up verification steps:**

1. Correct F1, and check AC3 again.
2. Open the pull request, and measure two full runs for AC10 to AC14.

---

## Acceptance Criteria Check-off

AC3 was checked. This review cleared the box, because the criterion is not met as written. No criterion text was changed.

### Acceptance Criteria Status

- Source: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md`
- Total AC items: 15
- Checked off (delivered): 9
- Remaining (unchecked): 6
- Items remaining: AC3 (F1), AC10, AC11, AC12, AC13, and AC14 (CI-dependent)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 15 | 9 | 6 | Five of the unchecked criteria are CI-dependent |
