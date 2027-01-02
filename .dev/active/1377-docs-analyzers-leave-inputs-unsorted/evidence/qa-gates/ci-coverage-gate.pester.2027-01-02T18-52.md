Timestamp: 2027-01-02T18-52
Command: Invoke-TestCadence.ps1 compare -Format evidence -Suite pester -HeadRunId 53340540663 -BaselineEvidence .dev/active/1377-docs-analyzers-leave-inputs-unsorted/evidence/baseline/ci-baseline.pester.2027-01-02T17-56.md
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53340540663,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Note: the compare result is COMPARE_OK with exit code 0. While it rendered this text, Invoke-TestCadence.ps1 also printed a PropertyNotFoundException for the field `reason`, so the reason in the summary line is blank. The Result JSON line holds the reason.
