# Fail-before, module tests (P1-T1), after the lint fix

Timestamp: 2027-01-02T04-26
Command: env -u VIRTUAL_ENV poetry -C <worktree> run sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- passed 3, failed 5, skipped 0; PoshQC.psm1 unchanged from the merge base.
- IG01 failed: expected 0, got 1.
- IG02 failed: expected 3, got 5.
- IG03 failed: expected 0, got $null.
- IG04 failed: the exception "registration failed" was thrown.
- IG05 failed: "Failed to install PSScriptAnalyzer 1.25.0: install error for PSScriptAnalyzer" was thrown.
- IG06, IG07, IG08 passed.
