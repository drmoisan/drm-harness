# Task Check P1-T4

Timestamp: 2027-01-02T14-12
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six tests/scripts/dev-tools/Invoke-FullReleaseFlow*.Tests.ps1 files>
EXIT_CODE: 0
Output Summary: passed 104 failed 0.

- Second command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py; exit code 0; 35 passed.
- Changed file: scripts/dev-tools/Invoke-FullReleaseFlow.ps1.
- Selection rule: the mirrored suites of the changed script and the pytest module that reads its text.
- Format: unchanged. Analyzer: 0 findings.
