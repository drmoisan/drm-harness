# Phase gate P1

Timestamp: 2027-01-01T21-25
Command: sh SCRATCH/issue-1370-static.sh; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_poshqc_bundled_parity.py
EXIT_CODE: 0
Output Summary: all stages passed in one clean pass; 0 failed tests.

| Stage | Exit code | Result |
|---|---|---|
| Format (repository) | 0 | 0 files reformatted |
| Analyzer (repository) | 0 | 0 findings |
| Leak scan (repository) | 0 | 0 failures (1045 files) |
| Type check, architecture | - | not applicable to PowerShell |
| Pester union (16 files) | 0 | 819 passed, 0 failed |
| Contract: test_poshqc_bundled_parity.py | 0 | 1 passed |

Union: the selection of P1-T1. The first Pester start ended with a queue timeout (exit 75) and was repeated.
The gate ran inline, because the unit stage took 5 seconds.
