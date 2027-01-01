Timestamp: 2027-01-01T11-18
Command: Invoke-TestCadence.ps1 baseline -Format evidence -Suite pester
EXIT_CODE: 3
Output Summary:
- merge base: ebae15e6a4d3a0f141dabacf0a19c176ae1ab63e
- pester: source local-fallback; reason CI_BASELINE_UNAVAILABLE; detail BASELINE_NO_GREEN_RUN; run id ; passed ; failed ; repository line ; repository branch 
Result JSON: {"schema_version":1,"command":"baseline","exit_code":3,"errors":[],"merge_base":"ebae15e6a4d3a0f141dabacf0a19c176ae1ab63e","suites":[{"suite":"pester","source":"local-fallback","reason":"CI_BASELINE_UNAVAILABLE","detail":"BASELINE_NO_GREEN_RUN","run_id":null,"tests_passed":null,"tests_failed":null,"repo_line_coverage":null,"repo_branch_coverage":null,"files":[]}]}

## Local fallback run

- Timestamp: 2027-01-01T11-29
- Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
- EXIT_CODE: 0
- Reason: CI_BASELINE_UNAVAILABLE (BASELINE_NO_GREEN_RUN): the CI run on the merge base had not completed.
- Tests: 36472 run, 36453 passed, 0 failed, 19 skipped.
- Repository line coverage: 53484 of 55052 lines, 97.15%. Pester does not measure branch coverage.
- Duration seconds: 595

| File | Lines covered | Line coverage |
|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` | 217 of 218 | 99.54% |
| `.claude/hooks/enforce-epic-merge-gate.ps1` | 149 of 151 | 98.68% |
| `.codex/hooks/enforce-epic-merge-gate-direct.ps1` | 217 of 218 | 99.54% |
| `.codex/hooks/enforce-epic-merge-gate.ps1` | 189 of 190 | 99.47% |
