Timestamp: 2027-01-02T14-55
Command: Invoke-TestCadence.ps1 compare -Format evidence -HeadRunId 53311938473 -Suite pester,pytest -BaselineEvidence .dev/active/1387-release-flow-selects-major-or-minor-bump/evidence/baseline/ci-baseline.2027-01-02T14-06.md
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
- pytest: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53311938473,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]},{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}
