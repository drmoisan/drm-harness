Timestamp: 2027-01-02T01-24
Command: Invoke-TestCadence.ps1 compare -BaselineEvidence .dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md -Suite pester -Runtime claude -HeadRunId 53227625574 -Format evidence
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53227625574,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Timestamp: 2027-01-02T01-24
Command: Invoke-TestCadence.ps1 compare -Suite pytest -Runtime claude -BaselineEvidence .dev/active/1370-ci-run-exceeds-fifteen-minutes/evidence/baseline/ci-baseline.2027-01-02T01-24.md -HeadRunId 53227625574 -Format evidence
EXIT_CODE: 0
Output Summary:
- pytest: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53227625574,"suites":[{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

The reason field is blank because the evidence writer of `compare` raises PropertyNotFoundException for a missing `reason` property. The result JSON carries the reason.
