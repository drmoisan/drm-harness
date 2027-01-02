Timestamp: 2027-01-01T21-33
Command: the launcher pester run over tests/scripts/powershell/PoshQC and the launcher pytest run over tests/scripts/dev_tools/test_poshqc_bundled_parity.py
EXIT_CODE: 0
Output Summary: 610 cases, 0 failed, 7 skipped; the pytest parity test passes. The selection includes both new suites and every suite the task names. Static stages clean. The first static run reported PSReviewUnusedParameter in PoshQC.Lane.psm1 and its bundle copy; New-PoshQCLaneManifest was changed to use the parameter directly and the whole check was run again, with the results below.

## Static stages

```text
FORMAT tree unchanged: True
PSScriptAnalyzer passed: no findings under .
ANALYZE exit 0
Leak scan: 1048 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
LEAKSCAN exit 0
== exit 0: pwsh -NoProfile -File SCRATCH/x-static.ps1
All done!
1086 files would be left unchanged.
== exit 0: env -u VIRTUAL_ENV poetry run black --check .
All checks passed!
== exit 0: env -u VIRTUAL_ENV poetry run ruff check .
== exit 0: env -u VIRTUAL_ENV poetry run pyright
harness-generation: no drift
== exit 0: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
== exit 0: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
2027-01-01T21-32
```

## Selection (testsuite: cases, failures, seconds)

```text
exit=0
Wrote the merged JUnit report under W/artifacts/pester.
Invoke-PoshQCParallelTest: workers=4; wall-clock=5.82s; exit code=0
9 0 0.547 powershell/PoshQC/PoshQC.CoverageMerge.Tests.ps1
24 0 1.788 powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1
11 0 0.922 powershell/PoshQC/PoshQC.ParallelRunner.Tests.ps1
12 0 0.329 powershell/PoshQC/PoshQC.ParallelScoped.Tests.ps1
16 0 0.216 powershell/PoshQC/PoshQC.Shard.Tests.ps1
5 0 0.091 powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1
4 0 0.096 powershell/PoshQC/PoshQC.TestingOutputPath.Tests.ps1
7 0 0.108 powershell/PoshQC/PoshQC.TestingShard.Tests.ps1
33 0 2.269 powershell/PoshQC/PoshQC.Comprehensive.Tests.ps1
13 0 0.485 powershell/PoshQC/PoshQC.Coverage.Tests.ps1
5 0 0.122 powershell/PoshQC/PoshQC.ModuleCoverage.Tests.ps1
43 0 0.827 powershell/PoshQC/PoshQC.ParallelSchedule.Tests.ps1
7 0 0.144 powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1
13 0 0.179 powershell/PoshQC/PoshQC.TestingCommands.Tests.ps1
3 0 0.055 powershell/PoshQC/PoshQC.TestingInvokeSummary.Tests.ps1
21 0 0.158 powershell/PoshQC/PoshQC.Tests.ps1
39 0 0.228 powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1
1 0 0.346 powershell/PoshQC/Get-PoshQCFileList.Excludes.Tests.ps1
5 0 0.358 powershell/PoshQC/PoshQC.EntryPoints.Tests.ps1
35 0 0.796 powershell/PoshQC/PoshQC.LeakAllowlist.Tests.ps1
69 0 0.768 powershell/PoshQC/PoshQC.LeakScan.Tests.ps1
16 0 0.448 powershell/PoshQC/PoshQC.ParallelCoverageReport.Tests.ps1
20 0 0.733 powershell/PoshQC/PoshQC.ParallelLimits.Tests.ps1
14 0 0.085 powershell/PoshQC/PoshQC.ScanConfig.Tests.ps1
4 0 0.174 powershell/PoshQC/PoshQC.TestingCoveragePruning.Tests.ps1
5 0 0.087 powershell/PoshQC/PoshQC.TestingInvokeConfigPaths.Tests.ps1
10 0 0.173 powershell/PoshQC/PoshQC.TestingLaneExclusion.Tests.ps1
5 0 0.116 powershell/PoshQC/PoshQC.TestingVendoredReport.Tests.ps1
27 0 1.089 powershell/PoshQC/PoshQC.CoverageConfig.Tests.ps1
10 0 0.318 powershell/PoshQC/PoshQC.Lane.Tests.ps1
19 0 0.530 powershell/PoshQC/PoshQC.ParallelCoverage.Tests.ps1
12 0 0.444 powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1
12 0 0.179 powershell/PoshQC/PoshQC.ParallelMerge.Tests.ps1
10 0 0.227 powershell/PoshQC/PoshQC.RunSettings.Tests.ps1
17 0 0.390 powershell/PoshQC/PoshQC.ScanFolders.Tests.ps1
5 0 0.086 powershell/PoshQC/PoshQC.TestingDisableCoverage.Tests.ps1
4 0 0.143 powershell/PoshQC/PoshQC.TestingSeamDefaults.Tests.ps1
45 0 0.436 powershell/PoshQC/PoshQC.VendoredCoverage.Tests.ps1
total 610 failed 0 skipped 7
pytest exit=0
============================== 1 passed in 0.47s ===============================
```
