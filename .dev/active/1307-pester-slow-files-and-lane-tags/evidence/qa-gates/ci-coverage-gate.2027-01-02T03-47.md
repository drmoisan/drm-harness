Timestamp: 2027-01-02T03-47
Command: Invoke-TestCadence.ps1 compare -Format evidence -BaselineEvidence .dev/active/1307-pester-slow-files-and-lane-tags/evidence/baseline/ci-baseline.2027-01-01T20-28.md -Suite pester,pytest -HeadRunId 53242683843
EXIT_CODE: 0
Output Summary:
- pester: status pass; reason 
- pytest: status pass; reason 
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53242683843,"suites":[{"suite":"pester","status":"pass","reasons":["COMPARE_OK"],"findings":[]},{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}

Note: the command also printed a non-fatal PropertyNotFoundException for the property `reason` in its evidence formatter, so the two `reason` fields above are empty. The result JSON holds the reasons (`COMPARE_OK`), and the exit code is 0. The defect is in the tool on main and is outside this item.
