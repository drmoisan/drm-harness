# Task Check [P2-T3] (Issue #1376)

Timestamp: 2027-01-02T18-34
Command: nice sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection below>
EXIT_CODE: 0
Output Summary: TOTAL tests 12 failed 0 skipped 0. Format and analyzer on the changed files: 0 files reformatted in the last pass, 0 findings (exit 0).

Selection rule: the weights suite that the plan names, and the test-name uniqueness suite.

Weight check by a script below SCRATCH (exit 0): all 50 paths have the value that the plan states; the file has 1041 entries (1004 at the merge base: 34 new test files, and 3 sources that had no entry); every key names an existing file; the keys are in ordinal order; the values of all other files equal the merge-base values. The values are projections and not measured medians. The queue timeout (exit 75) occurred four times, and the run was repeated.

## Changed files

- `config/poshqc-shard-weights.json`

## Other commands

- Invoke-Formatter and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 on the changed files: exit 0.

## Result for each selected file

| File | Tests | Failed | Skipped | Time |
|---|---|---|---|---|
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` | tests 5 | failed 0 | skipped 0 | 8.643 s |
| `tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1` | tests 7 | failed 0 | skipped 0 | 0.582 s |
