# Task check P3-T2 (repairs after the first probe)

Timestamp: 2027-01-01T22-25
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <selection>
EXIT_CODE: 0
Output Summary: Pester 1869 passed, 0 failed; pytest 28 passed, 0 failed. Formatter: no change pending. Analyzer: 0 findings in the four changed PowerShell source and test files.

Input: GitHub Actions run 53207536075. Decision of the orchestrator: 4 workers, DurationLimitMinutes 12, and timeout-minutes 15 stay. Two defects were repaired.

1. Shard 5, 5 failed tests: the two brief lines that P2-T4 changed are recorded in the ledger entries 0001, 0011, and 0016 and in the stored patch of 0001. Each record carries the new wording in both images. The patch was changed because the log names its hunk of the brief as not found.
2. Shard 3: concurrent children raced in the creation of the Pester registry key. `Initialize-PoshQCParallelTestRegistry` in `PoshQC.ParallelCoverage.psm1` makes sure that the key exists before the first child starts. Both bundle copies are byte-identical.

Changed files: three ledger entries, one stored patch, `PoshQC.Parallel.psm1` and `PoshQC.ParallelCoverage.psm1` with their bundle copies, `PoshQC.ParallelOuterShard.Tests.ps1`, and the new `PoshQC.ParallelTestRegistry.Tests.ps1`.
Selection: every `PoshQC.Parallel*.Tests.ps1`, the other PoshQC and workflow suites that name the runner, the ledger suites (`ProcessReduction*`, `runtime-tier-ledger`), the wording suites that read the ledger or the brief, `test_poshqc_bundled_parity.py`, and `test_execution_environment_brief_contracts.py`.
Added tests (8): TR01 to TR06, OS09, and OS10.

An earlier run of the same selection had 4 failed tests, all in the new test file: its helper returned null in place of an empty text. The helper was corrected and the selection was run again.

Not shown locally: the registry behavior on Windows. The next probe run shows it.

Addition, 2027-01-01T22-33: `_poshqc.yml` sets `DOTNET_TieredPGO: '0'` for all its jobs (new test WF10), and the temporary probe measures the Linux hook suites with 2 and 3 workers. `run-test-suite.sh pester -TestPath tests/scripts/workflows`: EXIT_CODE 0, 190 passed, 0 failed, after one queue timeout (exit 75). Formatter: no change pending. Analyzer: 0 findings in `PoshQcWorkflow.Tests.ps1`. The effect on the CI time is not shown locally.

Addition, 2027-01-01T22-44: run 53209172958, shard 6, failed in CS11-DEFAULT-REMOVE, because its mock of `Test-Path` hid the existing registry key. `Initialize-PoshQCParallelTestRegistry` now opens or creates the key with one `CreateSubKey` call and has no existence check. The tests TR01 to TR06 are replaced by TR01 to TR04. `run-test-suite.sh pester -TestPath <every PoshQC.Parallel*.Tests.ps1>`: EXIT_CODE 0, 170 passed, 0 failed, after queue timeouts (exit 75) and one run with 1 failed test (an error in the new TR04, corrected). `run-test-suite.sh pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py`: EXIT_CODE 0, 1 passed. Formatter: no change pending. Analyzer: 0 findings in the module and the test file. The bundle copy is byte-identical. The behavior on Windows is not shown locally.

Addition, 2027-01-01T22-48: `DOTNET_TieredPGO` and its test WF10 are removed, because the setting gave no gain in CI. `Get-PoshQCParallelBatchCount` and `Invoke-PoshQCParallelTest` have the new parameter `FilesPerBatch` (default 50, so the default result is unchanged). The Linux hook job uses 3 workers and 500 files per batch; the Windows shard job is unchanged. The temporary probe measures 2 and 4 workers with 500 files per batch. Added tests: SB02, SB03, and PS13. `run-test-suite.sh pester -TestPath tests/scripts/workflows <every PoshQC.Parallel*.Tests.ps1>`: EXIT_CODE 0, 366 passed, 0 failed. `run-test-suite.sh pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`: EXIT_CODE 0, 28 passed. Formatter: no change pending. Analyzer: 0 findings in the five changed PowerShell files. The bundle copies are byte-identical. The effect on the CI time is not shown locally.
