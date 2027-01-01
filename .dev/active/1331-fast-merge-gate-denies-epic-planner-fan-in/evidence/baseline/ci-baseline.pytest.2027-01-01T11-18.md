Timestamp: 2027-01-01T11-18
Command: Invoke-TestCadence.ps1 baseline -Suite pytest -Format evidence
EXIT_CODE: 3
Output Summary:
- merge base: ebae15e6a4d3a0f141dabacf0a19c176ae1ab63e
- pytest: source local-fallback; reason CI_BASELINE_UNAVAILABLE; detail BASELINE_NO_GREEN_RUN; run id ; passed ; failed ; repository line ; repository branch 
Result JSON: {"schema_version":1,"command":"baseline","exit_code":3,"errors":[],"merge_base":"ebae15e6a4d3a0f141dabacf0a19c176ae1ab63e","suites":[{"suite":"pytest","source":"local-fallback","reason":"CI_BASELINE_UNAVAILABLE","detail":"BASELINE_NO_GREEN_RUN","run_id":null,"tests_passed":null,"tests_failed":null,"repo_line_coverage":null,"repo_branch_coverage":null,"files":[]}]}

## Local fallback run

- Timestamp: 2027-01-01T11-35
- Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
- EXIT_CODE: 0
- Reason: CI_BASELINE_UNAVAILABLE (BASELINE_NO_GREEN_RUN): the CI run on the merge base had not completed.
- Tests: 17548 passed, 0 failed, 7 skipped.
- Repository line coverage: 35744 of 36468 statements, 98.01%.
- Repository branch coverage: 13248 of 13866 branches, 95.54%.
- Duration seconds: 186
