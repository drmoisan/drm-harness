Timestamp: 2027-01-02T03-04
Command: git fetch origin main; git merge --no-commit --no-ff origin/main
EXIT_CODE: 1
ExpectedExitCode: expected
Output Summary: the merge stopped with the eight conflicts that the plan names, and no other path conflicted. Exit code 1 is the expected result of a merge with conflicts.

Parents: `66de2644fae0519797eac8c65e0a1d6b253d069c` (branch) and `5435fdaaa661a1fcdec4ca673a41a649bc59a252` (`origin/main`). Merge base: `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`.

| Unmerged path | Resolution rule |
|---|---|
| `.github/workflows/_poshqc.yml` | DD-4: file of main plus the lane exclusion, lane job, and aggregator of this branch |
| `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` | DD-4: file of main plus the lane cases, renumbered where a number was used twice |
| `config/poshqc-shard-weights.json` | DD-6: file of main without four keys |
| `.agents/skills/execution-environment/SKILL.md` and its three copies | DD-7: both changes in the `PowerShell CI` item |
| `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` | DD-7: both quotations take the merged line |

Changed on both sides and merged without a conflict: `.github/workflows/README.md`, `scripts/powershell/PoshQC/README.md`, `extensions/drm-harness/resources/powershell/PoshQC/README.md`.

Statements of DD-4 and DD-5 read in the code of `origin/main`:

- The shard step has one runner call with `-WorkerCount 4 -DurationLimitMinutes 12`, the child-log loop, and `exit $result.ExitCode` as the last line. True.
- `Initialize-PoshQCParallelCoverage` gives the suffixes, shard index, and shard count to one call of the test command and returns the captured manifest unchanged. True.
- The test command removes the suffixed files before it divides the files. True.
- `PoshQC.Parallel.psm1` sums the root counters, including `tests`, of the batch reports. True.
- `Install-PoshQCTools` is an alias. The function is `Install-PoshQCTool`, so [P2-T5] compares the function and the alias lines.
