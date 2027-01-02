Timestamp: 2027-01-02T00-13
Command: SCRATCH/gate.sh: Invoke-PoshQCFormat (non-writing), Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan; run-test-suite.sh pester -TestPath (the 204 files listed in task-check P1-T7); run-test-suite.sh pytest (the five contract files)
EXIT_CODE: 0
Output Summary:
Gate mode: inline, because the final phase follows. Commit under test: 515d2cc1f.
- Format: exit 0; 1211 files read, 0 would change.
- Analyze: exit 0; 0 findings.
- Leak scan: exit 0; 1050 files, 82 findings (80 exempt, 2 allowlisted), 0 failures.
- Pester selection: exit 0; 204 files, 14596 passed, 0 failed, 141.6 s. Six earlier attempts ended with launcher exit 75 (queue timeout) and ran no test.
- pytest selection: exit 0; 45 passed, 0 failed. One earlier attempt ended with launcher exit 75.
- Expected failures left: none. Every row of the test inventory that names a Pester label passes.
One clean pass of every stage; no file was rewritten.
