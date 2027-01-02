Timestamp: 2027-01-02T18-56
Command: Invoke-TestCadence.ps1 compare -Format evidence -Suite pytest -BaselineEvidence .dev/active/1375-codex-publisher-core-pack-omits-library-folders/evidence/baseline/ci-baseline.pytest.2027-01-02T17-55.md -HeadRunId 53340896582
EXIT_CODE: 0
Output Summary:
- pytest: status pass; reason COMPARE_OK; findings none
- PR head 4841797a006ae09a2068b41094f543fdd35dfcc6; CI run 53340896582, completed success, created 2027-01-02T18:41:17Z, last updated 2027-01-02T18:55:15Z
- The evidence formatter also printed a non-terminating PropertyNotFoundException for the property `reason` (Invoke-TestCadence.ps1); the reason above is taken from the Result JSON
Result JSON: {"schema_version":1,"command":"compare","exit_code":0,"errors":[],"head_source":"ci-run","head_run_id":53340896582,"suites":[{"suite":"pytest","status":"pass","reasons":["COMPARE_OK"],"findings":[]}]}
