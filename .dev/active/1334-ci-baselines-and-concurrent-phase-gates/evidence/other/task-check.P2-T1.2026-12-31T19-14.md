Timestamp: 2026-12-31T19-14
Command: launcher pester with XDG_STATE_HOME=<W>/artifacts/test-state: run 1 over TestCadenceTier, Invoke-TestCadence, TestCadenceCoverage, runtime-tier-ledger, ProcessReductionChain.Ledger, ProcessReductionLedger.Index, HarnessGeneration.RepoGate; run 2 over Invoke-TestCadence
EXIT_CODE: 0
Output Summary:
- Run 1 (ended 19:10Z): exit 1; 665 passed, 1 failed. The failure was the new case ITC-COMPARE-CURRENT-CI-BASELINE "equal coverage", which expected an empty reason list; the compare command reports COMPARE_OK on a pass. The expectation in the new test was corrected to that exact code. Production code did not change.
- Run 2 (ended 19:14Z): exit 0; Invoke-TestCadence.Tests.ps1 109 passed, 0 failed. Only this test file changed after run 1, so the other files were not run again.
- ITC-COMPARE-CURRENT-CI-BASELINE: equal coverage exits 0; a lower file figure exits 1 with COMPARE_FILE_COVERAGE_DROP. The baseline is CI run 9 and the head is CI run 12 on another commit.
- AC-2 cases passed: ITC-BASELINE-MERGE-BASE, ITC-BASELINE-REJECT (5), ITC-BASELINE-FALLBACK (4), and the TCC-BASELINE-DETAIL cases in TestCadenceCoverage.Tests.ps1. TCT-TRS-CASE passed with the new CURRENT row.
- Generator check: no drift. Format and analyzer: 0 findings. Entry 0018 records both changed regions.
Duration seconds: 367 (run 1); 185 (run 2)
