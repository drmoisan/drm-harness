# Code Review: CI run exceeds fifteen minutes (#1370)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1370-ci-run-exceeds-fifteen-minutes`
**Base Branch:** `origin/main` (merge base `33276909de457bf6c5f9412f8905c5af7d8ddaec`)
**Head Branch:** `bug/ci-run-exceeds-fifteen-minutes-1370` (`77cd42e769ffaefcea4eb64c25a07173cda5c8fd`)
**Review Type:** Re-audit after remediation cycle 1, full branch diff

---

## Executive Summary

The branch changes 78 files. Both PowerShell test jobs use the concurrent runner, which gains an outer shard, a batch-size parameter, and a list file that the child processes read. Every CI job gets a 15-minute limit.

The code, the workflows, the tests, and the documents have no blocking defect. The changes since the first review (`a87dd9e94`) are Markdown only, and they resolve F1 and M1. F2, the missing CI run for the head, is the only blocking finding.

**Top 3 risks:**
1. The slowest recorded file time plus the preparation is 688 seconds, and the run limit is 720 seconds. A slow runner can stop a shard. The spec accepts this, and the failure is clear.
2. No CI run has used the new weights.
3. After a failed test, no merged JUnit file exists for that job; the child logs hold the details. The spec accepts this.

**PR readiness recommendation:** **Go for opening the pull request.** It supplies the run that F2 needs. Merge only after CI passes.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.github/workflows/_poshqc.yml` and 11 other workflow files | Whole files | F2. No successful run exists for the reviewed head. | Open the pull request and wait for `ci.yml`. | Rule `modified-workflow-needs-green-run`. | Run list of the branch; newest success 53216604426 at `74acabe22` |
| Info | `.github/workflows/_poshqc.yml` | Both test steps | When the runner fails although each child exited 0 (for example in the completeness check), no child log is printed. The runner still logs the reason, and the logs are uploaded. | No action. | The behavior agrees with AC5. | Diff read |
| Info | `config/poshqc-shard-weights.json` | Whole file | The merge of `origin/main` added test files of #1298 that have no weight. They use the median. | Refresh with the next measurement. | The README states this behavior; only the time is affected. | 16 tracked test files below `tests/scripts/` without an entry |
| Info | `.dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md` | `## Write Set` | The list does not name files that Phase 3 added to the change, for example `PoshQC.ParallelSchedule.psm1` and its bundle copy. | No action. | Task P3-T2 permits such repairs with the approval of the orchestrator, and the list has no effect on behavior. | Comparison of the list with the branch diff |

No covered file reaches the 700-line tier.

### Findings of the first review

| Finding | Status | Evidence |
|---|---|---|
| F1 | Resolved | The corrected texts agree with `Invoke-PoshQCParallelTest`, PS07, PS14, PS15, TR01, and the Linux step of `_poshqc.yml`. `PoshQC.ParallelRunner.Tests.ps1` has no difference from the merge base. No other statement in the spec contradicts the code. |
| M1 | Resolved | The entry under `### Added` names the four parameters, the default batch size, and the list file correctly. |
| F2 | Open | No run exists for the reviewed head. |

---

## Implementation Audit

### Runner

- All invalid combinations throw before the first seam is called, including an explicit index of 0.
- The manifest is written before the registry key, the list file, and the first child.
- The list file is written once, after the folder of batch 1 exists. Its path is quoted in the child command.
- The registry key is created with one call, so a mock of `Test-Path` cannot affect it. It does nothing outside Windows.
- A full run has the same child command as before, and it writes no list file (PS02 and PS07).
- `Get-PoshQCParallelShardArgument`, whose parameter was replaced, is internal and has one caller.

### Workflows

- The matrix, job names, check names, and existing artifact names are unchanged.
- Both steps end with the runner's exit code. The log artifacts do not match the download pattern of the merge job.
- The run limit (12 minutes) is below the job limit (15 minutes). Outside the PowerShell jobs, the longest job in five earlier runs took 10.9 minutes.
- The contract test starts at `ci.yml` and detects a missing, too large, or fractional limit, and a new job.

### Shard weights

The first review recalculated all 1008 medians from the source runs: no difference above 1 ms. The file has not changed since.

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

No correction is needed. F2 waits for CI.
