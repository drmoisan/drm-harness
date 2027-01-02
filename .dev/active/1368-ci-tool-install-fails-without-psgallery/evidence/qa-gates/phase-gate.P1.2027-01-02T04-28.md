# Phase 1 gate (P1-T3), inline

Timestamp: 2027-01-02T04-28
Command: mcp run_poshqc_format and run_poshqc_analyze (scan_folders = tests/scripts/powershell/PoshQC, tests/scripts/workflows); launcher pester -TestPath tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1 tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- format: ok=true; git status --porcelain empty before and after; no file rewritten.
- analyze: ok=true. The tool prints no finding count.
- type check, architecture-boundary, contract stages: not applicable; no stage covers the two new PowerShell test files.
- union (rule: the test selections of P1-T1 and P1-T2): the two new test files.
- unit: 15 failures (shard exit codes 5 and 10), all expected; 7 passed.
- expected failures: IG01, IG02, IG03, IG04, IG05, WF02, WF04, WF05, WF06, WF07, WF08, WF09, WF10, WF11, WF14.
- no other failure.
- Deviation: format and analyze cover the two scan folders of the changed files, not the repository (main-session decision). CI job "poshqc / PowerShell QC static" is the later verification.
