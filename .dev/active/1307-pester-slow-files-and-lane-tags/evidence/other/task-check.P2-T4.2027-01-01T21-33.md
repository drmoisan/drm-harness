Timestamp: 2027-01-01T21-33
Command: the launcher pester run over tests/scripts/workflows, PoshQC.RunSettings.Tests.ps1, and PoshQC.ShardWeights.Tests.ps1
EXIT_CODE: 0
Output Summary: 200 cases, 0 failed, including WF07 to WF12 and the two updated rows of PoshQcWorkflow.Tests.ps1 that failed before. CiChangeScopeWorkflow, CiRequiredGateWorkflow, and PoshQC.RunSettings are unedited. Static stages clean on the same tree. The lane job itself has not run: that is CI evidence (AC-9).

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
Invoke-PoshQCParallelTest: workers=4; wall-clock=2.39s; exit code=0
44 0 0.709 workflows/CiChangeScopeWorkflow.Tests.ps1
37 0 0.505 workflows/HarnessSelfTestWorkflow.Tests.ps1
10 0 0.862 powershell/PoshQC/PoshQC.RunSettings.Tests.ps1
7 0 0.087 workflows/NpmAuditGateWorkflow.Tests.ps1
22 0 0.153 workflows/PoshQcWorkflow.Tests.ps1
7 0 0.333 workflows/ProductRenameGuardWorkflow.Tests.ps1
14 0 0.181 workflows/PublishMcpNpmWorkflow.Tests.ps1
9 0 0.080 workflows/VerifyPublishedReleasesWorkflow.Tests.ps1
15 0 0.189 workflows/VsCodeQualityTasks.Tests.ps1
7 0 0.755 powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1
5 0 0.099 workflows/CiRequiredGateWorkflow.Tests.ps1
4 0 0.109 workflows/CiWorkflow.Tests.ps1
19 0 0.123 workflows/PublishExtensionWorkflow.Tests.ps1
total 200 failed 0 skipped 0
```
