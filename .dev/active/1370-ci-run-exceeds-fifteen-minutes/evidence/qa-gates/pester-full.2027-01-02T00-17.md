# Full Pester suite

Timestamp: 2027-01-02T00-17
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary: 37876 tests in 1004 files: 37857 passed, 0 failed, 19 skipped. Line coverage 97.23% (54873 covered, 1566 missed).
Pass type: full
Tier: CURRENT
Restart reason: none (queue timeouts with exit 75 before the run; no test ran in them)
Trigger files: none
Duration seconds: 526

| Changed module | Covered / missed lines | Line coverage |
|---|---|---|
| PoshQC.Parallel.psm1 | 234 / 5 | 97.91% |
| PoshQC.ParallelCoverage.psm1 | 111 / 2 | 98.23% |
| PoshQC.ParallelSchedule.psm1 | 65 / 0 | 100% |

CI baseline (run 53187705660, Windows): 37853 passed, 0 failed, 97.3% of lines.

Compared with the accepted probe run on the same test files (37918 tests, 1521 missed lines): the 42 missing tests are the four integration-lane files, which run only in CI. The coverage differs in 11 files that depend on the platform or on these tests. CI makes the coverage comparison.
