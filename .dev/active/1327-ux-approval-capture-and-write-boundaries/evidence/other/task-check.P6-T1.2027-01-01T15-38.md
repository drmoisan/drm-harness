# Task check: P6-T1

Timestamp: 2027-01-01T15-30
Command: PoshQC format and `Invoke-ScriptAnalyzer` (repository settings) on the changed PowerShell files; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (and the launcher `pytest` suite on the selected Python tests when listed)
EXIT_CODE: 1

Output Summary:

- Changed files: fifteen bundle copies (five Claude hooks, four Codex hooks, two library modules in two locations, the skill and its standard); .claude/hooks/enforce-ux-approve-typed-invocation.ps1
- Selection and rule: Pester: enforce-ux-approve-typed-invocation, ux-approve-skill-contract, codex-hooks/cross-tree-helper-identity, hook-dependency-guard-completeness, and the two scans; Python: the virtual-path, ux-workflow directory, manifest closure, two manifest completeness, two resource contract, and Codex core manifest closure files; extension: the four push-down test files of the P6 union. Rule: mirrored-file, publisher, and manifest contracts of the changed files.
- Note: One launcher run per suite is shared by P6-T1 to P6-T4 (Pester 1185 passed and 16 failed, all 16 being the named expect-fail brief rows of P5-T3 that stay open until P6-T17; Python 68 passed; extension tests 28 passed in 4 suites). Launcher exit 1 on the Pester part is by design. Each copy has the SHA-256 hash of its source (15 of 15, compared after placement and again after the run). Before copying, the statements of the typed-invocation hook were split onto separate lines, with no behaviour change, so that line coverage measures each branch (the file measured 76.67 percent in the Phase 4 check); its suite passes unedited and the guard shape probe reports 0 findings.
- Result lines of the run (START and END are UTC clock and epoch seconds; EXIT is the launcher exit code; exit 75 is a queue timeout that was retried):

```text
CLOCK 2027-01-01T15-07
== static
files 1; formatted 0; analyzer findings 0
STATIC_EXIT 0
(first Pester attempt: the selection was passed comma-joined, the launcher found no test file and exited 1 after one second; re-run below with the same six files)
== selected ps tests
START 2027-01-01T15-32 1798817564
Invoke-PoshQCParallelTest: workers=4; wall-clock=141.98s; exit code=1
END 2027-01-01T15-35 1798817712 EXIT 1
QUEUE_TIMEOUTS 0
tests=171 failures=0 errors=0 skipped=0 passed=171
repo line 974/56807 = 1.71%
Pester totals from the shard logs: 1185 passed, 16 failed; the 16 failures are the four AC-50 limit statement rows in each of the four brief copies, Context pending locations, tag expect-fail, open until P6-T17; the 26 Codex bundle skill copy rows now pass
== selected py tests
END 2027-01-01T15-18 1798816703 EXIT 75
START 2027-01-01T15-18 1798816703
END 2027-01-01T15-19 1798816794 EXIT 75
START 2027-01-01T15-19 1798816794
END 2027-01-01T15-21 1798816884 EXIT 75
START 2027-01-01T15-21 1798816884
END 2027-01-01T15-22 1798816975 EXIT 75
START 2027-01-01T15-22 1798816975
END 2027-01-01T15-24 1798817066 EXIT 75
START 2027-01-01T15-24 1798817066
END 2027-01-01T15-25 1798817157 EXIT 75
START 2027-01-01T15-25 1798817157
============================== 68 passed in 1.14s ==============================
END 2027-01-01T15-27 1798817241 EXIT 0
QUEUE_TIMEOUTS 12
CLOCK 2027-01-01T15-27
== selected extension tests
START 2027-01-01T15-27 1798817241
END 2027-01-01T15-28 1798817331 EXIT 75
START 2027-01-01T15-28 1798817331
Test Suites: 4 passed, 4 total
Tests:       28 passed, 28 total
END 2027-01-01T15-30 1798817419 EXIT 0
QUEUE_TIMEOUTS 1
CLOCK 2027-01-01T15-30
```
