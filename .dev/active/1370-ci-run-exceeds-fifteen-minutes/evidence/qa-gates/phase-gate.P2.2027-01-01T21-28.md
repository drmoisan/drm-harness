# Phase gate P2

Timestamp: 2027-01-01T21-28
Command: sh SCRATCH/issue-1370-static.sh; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <union>
EXIT_CODE: 0
Output Summary: all stages passed in one clean pass; 0 failed tests.

| Stage | Exit code | Result |
|---|---|---|
| Format (repository) | 0 | 0 files reformatted |
| Analyzer (repository) | 0 | 0 findings |
| Leak scan (repository) | 0 | 0 failures (1046 files) |
| Type check, architecture | - | not applicable; no Python or TypeScript file changed |
| Pester union | 0 | 2259 passed, 0 failed |
| pytest union (13 files) | 0 | 346 passed, 0 failed |
| Contract: harness generation | 0 | no drift |

The format check compared the whole diff before and after, and reported a difference. The only tracked files that changed during that run are two evidence files, which were renamed to their write time. No PowerShell file changed.

Union: tests/scripts/workflows (all), the PoshQC suites RunSettings, ShardWeights, ParallelMerge, and VendoredCoverage.RepoGate, the ci suites Select-PythonTestShard, HarnessSelfTest, Invoke-HarnessSelfTest, and FileSizePolicy.RepoGate, HarnessGeneration.RepoGate, 16 wording and contract suites that read the brief, two product-rename suites, and two release parity suites. The pytest part holds the suites named in P2-T2 and P2-T4 and the other contract suites that read the workflows or the brief.
Rule: the mirrored tests of each changed file, and every test that reads a changed workflow, the weights, a README, or the brief. Hook suites that only use a workflow name as sample text are not included.
The gate ran inline, because the unit stage took 15 seconds.
