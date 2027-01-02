# Phase Gate P1 (P1-T8)

Timestamp: 2027-01-02T14-15
Command: Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root .; run-test-suite.sh pester -TestPath <union>; run-test-suite.sh pytest <union>
EXIT_CODE: 0
Output Summary: one clean pass. Pester 271 passed, 0 failed; pytest 45 passed, 0 failed. No expected failure remains.

| Stage | Result |
|---|---|
| 1 Format | exit 0; 1253 files already formatted, 0 rewritten; `git status --porcelain` empty before and after |
| 2 Analyze | exit 0; 0 findings |
| 3 Type check | not applicable to PowerShell |
| 4 Architecture boundary | no separate PowerShell command; the leak scan exits 0 with 0 failures, and the repository gate suites are in the union |
| 5 Unit stage | pester exit 0; pytest exit 0 |
| 6 Contract checks | the contract suites are in the union; no separate command |

The gate ran inline, because the next phase is final. It measured no coverage.

## Union

Rule: the union of the test selections of P1-T1 to P1-T6, plus the suites that the plan names for this gate.

- tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.CheckHelpers.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.ChecksWait.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.MergeWait.Tests.ps1
- tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1
- tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1
- tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1
- tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
- tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
- tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
- tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py
- tests/scripts/dev_tools/test_push_down_claude_config_carriage.py
