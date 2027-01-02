Timestamp: 2027-01-02T05-17
Command: Invoke-TestCadence.ps1 compare -Suite pester -Format evidence -BaselineEvidence .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md -HeadRunId 53251911295 -Runtime claude
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53251911295,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Timestamp: 2027-01-02T05-17
Command: Invoke-TestCadence.ps1 compare -BaselineEvidence .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md -HeadRunId 53251911295 -Suite pytest -Runtime claude -Format evidence
EXIT_CODE: 0
Output Summary:
- pytest: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53251911295,"suites":[{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Timestamp: 2027-01-02T05-31
Command: Invoke-TestCadence.ps1 compare -BaselineEvidence .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md -Runtime claude -HeadRunId 53253179078 -Suite pester -Format evidence
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53253179078,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Timestamp: 2027-01-02T05-31
Command: Invoke-TestCadence.ps1 compare -Suite pytest -HeadRunId 53253179078 -Runtime claude -Format evidence -BaselineEvidence .dev/active/1378-python-coverage-shard-pushes-ci-past-15-minutes/evidence/baseline/ci-baseline.2027-01-02T04-29.md
EXIT_CODE: 0
Output Summary:
- pytest: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53253179078,"suites":[{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

The reason field is blank because the evidence writer of `compare` raises PropertyNotFoundException for a missing `reason` property. The result JSON carries the reason. Issue #1370 recorded the same message, so this change did not cause it.
