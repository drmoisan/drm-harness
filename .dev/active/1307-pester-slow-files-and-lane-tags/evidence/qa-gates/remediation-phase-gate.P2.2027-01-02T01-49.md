Timestamp: 2027-01-02T01-49
Command: inline gate: check-only Invoke-Formatter over the Write Set, Invoke-PoshQCAnalyze -Root ., Invoke-PoshQCLeakScan -Root ., then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <all suites of tests/scripts/claude-lib/blast-radius, parallel-admission, and parallel-drift except Invoke-ParallelAdmission.Integration.Tests.ps1, which runs in the CI integration lane; Resolve-MergeableConflict, Invoke-TaskTrial, test-name-uniqueness>`
EXIT_CODE: 0
Output Summary: one clean pass. Format: no file differs, git status equal before and after. Analyze: 0 findings. Leak scan: 0 failures. Unit stage: total 1373 failed 0 skipped 2 (exit 0).

| Stage | Exit code | Result |
|---|---|---|
| Format (check only) | 0 | 10 Write Set files formatted |
| Analyze | 0 | no finding in the repository |
| Leak scan | 0 | Leak scan: 1061 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures. |
| Unit stage | 0 | total 1373 failed 0 skipped 2 |
| Bundle contract: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` | 0 | 14 passed in 0.56s |

## Unit stage by file

| File | Cases | Seconds (local, no coverage) |
|---|---|---|
| BlastRadius.HistoricalRuns.Tests.ps1 | 12 | 18.786 |
| BlastRadius.Tests.ps1 | 51 | 1.508 |
| BlastRadius.TruthTable.Tests.ps1 | 23 | 0.749 |
| BlastRadius.Validation.Tests.ps1 | 31 | 0.910 |
| BlastRadiusAccess.WriteSetReproduction.Tests.ps1 | 3 | 0.949 |
| BlastRadiusExtraction.Path.Tests.ps1 | 61 | 0.425 |
| BlastRadiusExtraction.Tests.ps1 | 21 | 0.169 |
| BlastRadiusScheduling.PairCost.Tests.ps1 | 7 | 0.334 |
| BlastRadiusSpeedFirst.ModuleReadOnly.Tests.ps1 | 13 | 1.161 |
| Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1 | 7 | 1.128 |
| Invoke-ParallelAdmission.SchedulingMode.Tests.ps1 | 20 | 1.379 |
| ParallelAdmission.Manifest.Tests.ps1 | 5 | 0.072 |
| ParallelAdmissionJson.Tests.ps1 | 12 | 0.151 |
| ParallelAdmissionPrecedenceGate.Tests.ps1 | 21 | 0.459 |
| ParallelDrift.Manifest.Tests.ps1 | 5 | 0.053 |
| test-name-uniqueness.Tests.ps1 | 5 | 9.818 |
| BlastRadius.Conflict.Tests.ps1 | 32 | 1.436 |
| BlastRadius.KeyPartition.Tests.ps1 | 6 | 0.144 |
| BlastRadius.Parity.Tests.ps1 | 82 | 3.909 |
| BlastRadiusAggregate.Tests.ps1 | 21 | 1.733 |
| BlastRadiusConflict.OverlappingPairs.Tests.ps1 | 10 | 0.599 |
| BlastRadiusConflict.Tests.ps1 | 13 | 0.604 |
| BlastRadiusGenericContract.Tests.ps1 | 23 | 0.882 |
| BlastRadiusGlob.Tests.ps1 | 49 | 0.343 |
| BlastRadiusNormalization.Tests.ps1 | 15 | 0.665 |
| BlastRadiusScheduling.ContractWeight.Tests.ps1 | 33 | 7.069 |
| BlastRadiusTokenShape.Tests.ps1 | 63 | 0.205 |
| Invoke-ParallelAdmission.FreshStart.Tests.ps1 | 2 | 1.076 |
| Invoke-ParallelDriftDetection.Tests.ps1 | 21 | 0.829 |
| ParallelDriftAccess.Tests.ps1 | 3 | 0.022 |
| Resolve-MergeableConflict.Tests.ps1 | 10 | 0.279 |
| Invoke-TaskTrial.Tests.ps1 | 16 | 1.787 |
| BlastRadius.Manifest.Tests.ps1 | 4 | 0.416 |
| BlastRadius.Regression452.Tests.ps1 | 26 | 1.653 |
| BlastRadiusAccess.Tests.ps1 | 60 | 0.704 |
| BlastRadiusCombination.Tests.ps1 | 22 | 1.776 |
| BlastRadiusConfig.Tests.ps1 | 49 | 0.412 |
| BlastRadiusConflict.MergeableMemo.Tests.ps1 | 10 | 0.330 |
| BlastRadiusConflict.PathOverlap.Tests.ps1 | 21 | 0.635 |
| BlastRadiusGlob.RegexCache.Tests.ps1 | 12 | 0.105 |
| BlastRadiusScheduling.Tests.ps1 | 93 | 16.712 |
| BlastRadiusSpeedFirst.Tests.ps1 | 31 | 1.316 |
| BlastRadiusWriteIntent.Tests.ps1 | 29 | 0.876 |
| Invoke-ParallelAdmission.Tests.ps1 | 90 | 1.655 |
| ParallelAdmission.Tests.ps1 | 56 | 0.313 |
| ParallelAdmissionPrecedence.Tests.ps1 | 61 | 0.201 |
| ParallelSchedulingInput.Tests.ps1 | 24 | 0.441 |
| ParallelDrift.Parity.Tests.ps1 | 24 | 0.578 |
| ParallelDrift.Tests.ps1 | 37 | 0.387 |
| ParallelDriftHalt.Tests.ps1 | 28 | 0.065 |
