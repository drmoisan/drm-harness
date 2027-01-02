Timestamp: 2027-01-02T03-04
Command: SCRATCH/c2/issue-1307-mergecheck.py (index against both parents); pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; launcher selections of [P2-T2] and [P2-T4]
EXIT_CODE: 0
Output Summary: every merge check passes. 237 files change against the branch, no conflict marker is left, no file of a parent is lost, and no assertion is lost without a replacement.

| Check | Result |
|---|---|
| Unmerged paths, conflict markers | none, none |
| Files that only main changed | all equal main |
| Files that only this branch changed | all equal the branch, except `PoshQC.TestingLaneInclusion.Tests.ps1`, which has the case of [P2-T3] |
| `PoshQC.Parallel.psm1`, `PoshQC.ParallelSchedule.psm1`, `PoshQC.ParallelCoverage.psm1`, and bundle copies | equal main |
| Function `Install-PoshQCTool` and the lines of its alias `Install-PoshQCTools`, both copies | equal main |
| Weights | main without 4 keys: 1008 to 1004 entries, no number changed, no key without a file |
| Generator with `-Check` | no drift, exit 0 |
| Brief, four copies | one SHA-256 value, `e6828bb8346ca011abe1a17e1887e1ea389c5028eb81da69fcb99bd472651f1f` |
| [P2-T2] selection, 4 suites | 83 passed, 0 failed |
| [P2-T4] selection, 4 suites, and the brief contract test | 710 and 28 passed, 0 failed |

Removed weight keys: `DocsCompleteIntegration`, `DocsReferenceIntegration`, `Invoke-ParallelAdmission.Integration`, `codex-pretooluse-integration`.

Order: the first [P2-T2] selection ended with exit 1 before any test, because the runner reads the weights file, which still had conflict markers. The weights were then resolved as [P2-T4] states, and the selection passed.

Files that differ from both parents: the four brief copies, ledger 0016, `.github/workflows/README.md`, `_poshqc.yml`, the weights, both `PoshQC/README.md` copies, `PoshQC.CoverageMerge.Tests.ps1`, `PoshQC.TestingLaneInclusion.Tests.ps1`, and `PoshQcWorkflow.Tests.ps1`. All are in the `## Write Set`.

### Lines of `PoshQcWorkflow.Tests.ps1` that the merged file does not have

Compared: each `Should`, case title, and data row of both parents (104 lines of the branch, 98 of main). No other suite loses a line.

| Parent | Line or case | Replaced by |
|---|---|---|
| branch | `Run.Path` case title and count; `Run.Exit`, `CodeCoverage.Enabled`, `Invoke-Pester`, and `TestResult.OutputPath` of the Linux job | the #1370 cases for the Linux job, which replaced this step on main |
| branch | title and two lines of the shard case for the earlier command | the #1370 case for the concurrent runner |
| branch | titles WF07, WF08, WF09 of the lane | WF13, WF14, WF15, with the same text |
| branch | pattern of the shard call in WF07 | the same pattern for the concurrent runner in WF13 |
| main | job-list title and value with four jobs | five jobs |
| main | merge-job title and `needs` pattern with two jobs | three jobs |
| main | `Test-PoshQCShardCompleteness` in the merge job | `Test-PoshQCLaneCompleteness -ShardManifest`, which calls the earlier function |

### Later correction

Commit e4543f76a changed the Pester item of the four brief copies back to the text of `origin/main`, because ledger entries 0001 and 0011 quote it (remediation2-final-pester). The common SHA-256 value is now `d79a1819514b8129c7d4a5168ca05bd5b64ae8b5fea81ead4c3742141a113b15`. The generator with `-Check` exits 0, and the [P2-T4] selection with `ProcessReductionChain.Ledger.Tests.ps1` passes (715 cases).
