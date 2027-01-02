# Code Review: CI run exceeds fifteen minutes (#1370)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
**Base Branch:** `origin/main` (merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec`)
**Head Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370` (`a87dd9e94196526c330ae4cdeb58f7829556e7df`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch changes 69 files. Both PowerShell test jobs use the concurrent runner, which gains an outer shard, a batch-size parameter, and a list file that the child processes read. Every CI job gets a 15-minute limit.

The code, the workflows, and the tests have no blocking defect. F1 is a set of wrong statements in `spec.md` and the plan. F2 is the missing CI run for the head.

**Top 3 risks:**
1. The slowest recorded file time plus the preparation is 688 seconds, and the run limit is 720 seconds. A slow runner can stop a shard. The spec accepts this, and the failure is clear.
2. No CI run has used the new weights.
3. After a failed test, no merged JUnit file exists for that job; the child logs hold the details. The spec accepts this.

**PR readiness recommendation:** **Go after F1 is corrected.** The pull request supplies the run that F2 needs.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md`, `.dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md` | Spec section 1 (last bullet) and AC3; plan rows R-011, R-012, and R-018 | F1. The spec states that behavior and child arguments do not change without the new parameters, and that existing tests keep their assertions. A scoped run (`-TestPath`) now writes `test-files.txt`, and its child command has `ReadAllLines` in place of the file names. The assertions of PS01, CS01, CS04, CS05, and CS09 changed for it. Plan row R-012 cites a README limit that the README no longer has, and R-018 states 4 Linux workers in place of 3. | Limit the statement to full runs, and describe the changed scoped run. Correct the three rows. Do not change the code. | The change for scoped runs is intended: the Linux job needs it, and it removes a measured slowdown. An accepted criterion must still be true. | `PoshQC.ParallelScoped.Tests.ps1` and `PoshQC.ParallelCoverageSwitch.Tests.ps1` in commit `74acabe22`; `PoshQC.Parallel.psm1`, `$listPath` |
| Blocking | `.github/workflows/_poshqc.yml` and 11 other workflow files | Whole files | F2. No successful run exists for the reviewed head. | Open the pull request and wait for `ci.yml`. | Rule `modified-workflow-needs-green-run`. | Run list of the branch; newest success 53216604426 at `74acabe22` |
| Minor | `extensions/drm-harness/CHANGELOG.md` | `[Unreleased]` | M1. No entry describes the new parameters `-ShardIndex`, `-ShardCount`, `-ShardFileListPath`, and `-FilesPerBatch` of `Invoke-PoshQCParallelTest`. Issue #1364 added one for the same function. | Add one short entry. | The module ships in the extension. | Search for `1370` in the file: no match |
| Info | `.github/workflows/_poshqc.yml` | Both test steps | When the runner fails although each child exited 0 (for example in the completeness check), no child log is printed. The runner still logs the reason, and the logs are uploaded. | No action. | The behavior agrees with AC5. | Diff read |
| Info | `config/poshqc-shard-weights.json` | Whole file | The merge of `origin/main` added test files of #1298 that have no weight. They use the median. | Refresh with the next measurement. | The README states this behavior; only the time is affected. | 16 tracked test files below `tests/scripts/` without an entry |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### Runner

- All invalid combinations throw before the first seam is called, including an explicit index of 0.
- The manifest is written before the registry key, the list file, and the first child.
- The list file is written once, after the folder of batch 1 exists. Its path is quoted in the child command.
- The registry key is created with one call, so a mock of `Test-Path` cannot affect it. It does nothing outside Windows.
- A full run has the same child command as before.

### Workflows

- The matrix, job names, check names, and existing artifact names are unchanged.
- Both steps end with the runner's exit code. The log artifacts do not match the download pattern of the merge job.
- The run limit (12 minutes) is below the job limit (15 minutes). Outside the PowerShell jobs, the longest job in five earlier runs took 10.9 minutes.
- The contract test starts at `ci.yml` and detects a missing, too large, or fractional limit, and a new job.

### Shard weights

The reviewer recalculated all 1008 medians from the source runs: no difference above 1 ms.

---

## Test Quality Audit

- The updated workflow tests keep their strictness: exact folder list, one runner call, and the exit statement as the last line.
- RS07 now forbids a direct Pester import or call. RS06 and RS08 pin the version range for the children.
- PS15 shows that the command length does not depend on the number of files.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Recorded leak scan: 0 failures |
| No unsafe process or command construction | PASS | Quoted list path; no file name in the command |
| Input validation at boundaries | PASS | OS03 to OS05 and SB03 |
| Workflow permissions unchanged | PASS | Diff read |
| No test or check removed | PASS | Probe comparison: 46 added tests, no other difference |

---

## Research Log

No external research was required.

---

## Verdict

F1 needs a correction of document text. F2 waits for CI.
