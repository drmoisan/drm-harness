# Phase gate P3

Timestamp: 2027-01-01T23-49
Command: sh SCRATCH/g3.sh (static checks, harness generation check, launcher pytest and pester selections)
EXIT_CODE: 0
Output Summary: all stages passed in one clean pass; 0 failed tests; the temporary workflow is removed and the temporary test never existed.

| Stage | Exit code | Result |
|---|---|---|
| Format (repository) | 0 | 0 files reformatted |
| Analyzer (repository) | 0 | 0 findings |
| Leak scan (repository) | 0 | 0 failures (1047 files) |
| Type check, architecture | - | not applicable; no Python or TypeScript file changed |
| Pester union | 0 | 630 tests, 0 failed |
| pytest union | 0 | 28 passed, 0 failed |
| Contract: harness generation | 0 | no drift |

Union: tests/scripts/workflows (all), every PoshQC.Parallel*.Tests.ps1, ShardWeights, RunSettings, Select-PythonTestShard, ProcessReduction*, runtime-tier-ledger, test_poshqc_bundled_parity.py, and test_execution_environment_brief_contracts.py.
Rule: the mirrored tests of each file that Phase 3 changed, and the tests that read a changed workflow, the weights, the ledger, or the brief.
