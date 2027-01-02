# Feature Audit: CI run exceeds fifteen minutes (#1370)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
**Base Branch:** `origin/main`
**Head Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after the CI runs of pull request #1373

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/ci-run-exceeds-fifteen-minutes-1370` (commit `d249a4473275ba045ff22e5e2f3b379a41806f07`)
- **Merge base:** `33276909de457bf6c5f9412f8905c5af7d8ddaec`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: GitHub job data and downloaded JUnit and coverage reports of runs 53217345447, 53226154563, and 53227625574
- **Feature folder used:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` and the caller state `full-bug`.
- **Scope note:** full branch diff, 85 files. Since the last review, only files in the feature folder changed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (15 criteria)

### Acceptance criteria

- AC1: With `-ShardIndex`, `-ShardCount`, and `-ShardFileListPath`, the runner runs only the selected files of that outer shard, and the unchanged manifest is written before the first child starts. Unit tests show both.
- AC2: The runner throws before any work when only some of these parameters are given, or when they are combined with `-TestPath`. Unit tests cover these cases.
- AC3: Without the new parameters, a full run keeps its behavior and child arguments, apart from the registry key named in section 1, and its existing runner tests pass with their assertions unchanged. A scoped run (`-TestPath`) passes its files to the children through `artifacts/pester/parallel/test-files.txt`. Unit tests show both.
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
| 1 | AC1 | PASS | OS01 and OS02 | earlier selection run; diff read | Code and tests unchanged since that run |
| 2 | AC2 | PASS | OS03 and OS04 | earlier selection run; diff read | Code and tests unchanged since that run |
| 3 | AC3 | PASS | Full run: `PoshQC.ParallelRunner.Tests.ps1` unchanged; PS02 and PS07 keep their assertions. Scoped run: PS01, PS03, and PS14. Registry key: TR01 to TR04 | earlier selection run; comparison with the merge base | PS02 names the replaced internal parameter; PS07 gained one assertion |
| 4 | AC4 | PASS | PoshQcWorkflow tests and WF07 | earlier selection run; diff read | Commit `1b1ad1111` changed the worker count in this criterion from 4 to 3 after the measurement. The spec text of section 3 and the workflow agree |
| 5 | AC5 | PASS | WF08 and WF09; run 53207536075 | earlier selection run; diff read |  |
| 6 | AC6 | PASS | Recalculation by the first review from both source runs; file unchanged since; README | earlier selection run; diff read | 0 differences |
| 7 | AC7 | PASS | TL01 to TL03 | earlier selection run; diff read |  |
| 8 | AC8 | PASS | Parity and brief tests: 28 passed at `a87dd9e94`; equal hashes on the reviewed head | earlier selection run; diff read |  |
| 9 | AC9 | PASS | Final static and full-suite artifacts; branch diff | earlier selection run; diff read | The full runs are older than the merge of `origin/main`; two full CI runs passed on the merged tree |
| 10 | AC10 | PASS | 38 jobs in each of the three runs, with identical names (40 entries, of which 2 are always skipped). The 18 artifact names are identical | `gh run view`; artifact list |  |
| 11 | AC11 | PASS | Windows: 38806 tests against 38760. The 46 added tests are in seven files that the branch adds or changes. Linux: 20366 in all runs | Count per test file in the JUnit reports | The completeness check passed: 6 shards, 1023 files, sum equal to discovery. 0 failures |
| 12 | AC12 | PASS | 97.31% before and after; 1527 missed lines in all runs. Changed modules: 97.91%, 99.12%, and 100% | Comparison of the coverage reports for 543 files | Only the three changed modules differ |
| 13 | AC13 | PASS | 12.9 minutes (00:57:04 to 01:10:00) and 12.4 minutes (01:10:37 to 01:23:00) | `gh run view` | Longest queue time 1.9 and 1.4 minutes, reported separately. The second run started from an empty commit and is an independent run |
| 14 | AC14 | PARTIAL | Within about 8 minutes: shards 2 to 6 (4.0 to 7.4), Linux (6.1 and 7.1), merge (2.0 and 2.1). Above: shard 1 (9.9 and 8.7) and static (8.6 and 9.0) | `gh run view` | Stays open and does not block the merge; see below |
| 15 | AC15 | PASS | `ci-failure-probe.2027-01-01T23-45.md`; run 53207536075 | evidence read; job results and artifact list were read by the first review |  |

### Assessment of AC14

Classification: not blocking. Remediability: `external_dependency`. Finding-Scope: `contained`.

Measured facts:

- `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` alone took 513 and 444 seconds of shard 1. The same file took 414 seconds in the merge-base run. One file runs in one process, so no shard change can reduce this time.
- The analyzer step took 196 to 285 seconds in most runs and 399 to 439 seconds in others. Both groups occur on this branch and on other branches (run 53207650655: 429 seconds). On the slow runs, the formatting step is slower too. The branch does not edit these steps. A slow runner type is the likely cause, but this is not proven, because the static job does not print the processor type. Slow runs were more frequent on this branch (5 of 7) than on other branches (1 of 18 with a measured job).

Reasons why the merge is not blocked:

1. The spec states the result of a missed target: it is reported, the criterion stays open, and the target does not change. It does not make the merge depend on the target.
2. The owner's limit is 15 minutes for the run. AC13 measures it, and it is met.
3. The spec puts slow single test files out of scope (#1307) and says that #1370 merges first. A wait for #1307 would contradict this order.
4. Without the merge, a full run keeps taking about 24 minutes.

No change within the scope of this branch would meet the criterion. #1307 (pull request #1372) reduces the time of the slow file; it took 330 seconds in run 53218578094. #1307 does not cover the static job. A follow-up issue is therefore needed (W2 in the code review).

### Requirement test inventory

The plan has 30 rows and the remediation plan has 3. The last review verified each row, and no named test has changed since.

---

## Summary

**Overall Feature Readiness:** ready to merge after CI succeeds on the final head. 14 of 15 criteria pass. AC14 is partly met and stays open.

**Criteria summary:**
- **PASS:** 14 criteria
- **PARTIAL:** 1 criterion (AC14, not blocking)
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Recommended follow-up verification steps:**

1. Push the final head and wait for its CI run.
2. Open a follow-up issue for AC14 that includes the static job.
3. Measure again after #1307 merges.

---

## Acceptance Criteria Check-off

AC10 to AC13 were checked before this review. This review verified each of them independently and keeps the boxes checked. AC14 stays unchecked. This review changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md`
- Total AC items: 15
- Checked off (delivered): 14
- Remaining (unchecked): 1
- Items remaining: AC14 (CI-dependent): Each PowerShell job takes about 8 minutes or less on a normal runner.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 15 | 14 | 1 | AC14 stays open, as the spec requires |
