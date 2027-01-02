Timestamp: 2027-01-02T04-43
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Two failing runs of test_shard_pytest_step_distributes_with_worksteal, both with the same command and both before the change to the workflow was made.
- Run 1, unchanged workflow (flag missing): exit 1; 1 failed, 17 passed. "AssertionError: expected one --dist token, found 0".
- Run 2, flag temporarily set to "--dist load" (value wrong): exit 1; 1 failed, 17 passed. "assert 'load' == 'worksteal'".
- The only failure in each run is the new test. The temporary value is not in the final workflow.
