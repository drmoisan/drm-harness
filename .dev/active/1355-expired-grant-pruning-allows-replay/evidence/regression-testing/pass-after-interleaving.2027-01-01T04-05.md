# Pass-after run of the interleaving tests (P1-T3)

Timestamp: 2027-01-01T04-04
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/discovery-root-grant.interleaving.test.ts test/discovery-root-grant.scan.test.ts test/discovery-root-grant.test.ts
EXIT_CODE: 0
Output Summary: 3 suites and 75 tests passed, 0 failed. T1 to T14 pass.

The test file `discovery-root-grant.interleaving.test.ts` is the one of the failing run; only the source changed.

T14 visits 1680 distinct states, 39 of them with all four processes finished, in 110 ms. The figures come from a separate run with one temporary output line, which was removed afterwards.
