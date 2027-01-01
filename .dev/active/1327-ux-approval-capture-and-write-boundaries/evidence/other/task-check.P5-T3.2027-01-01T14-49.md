# Task check: P5-T3

Timestamp: 2027-01-01T14-47
Command: PoshQC format and `Invoke-ScriptAnalyzer` (repository settings) on the changed PowerShell files; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (and the launcher `pytest` suite on the selected Python tests when listed)
EXIT_CODE: 1

Output Summary:

- Changed files: tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1 (created)
- Selection and rule: the new suite and the two repository scans
- Note: [expect-fail] task. The launcher exit code 1 is the expected outcome: 268 tests passed and 42 failed, and every failing test is a row of the Context 'pending locations', which carries the Pester tag expect-fail. No row of the Context 'present locations' failed, and the two repository scans passed. The 42 rows are listed below by name as confirmed failing; they pass after P6-T1 (the Codex bundle skill copy) and P6-T17 (the four brief copies). The totals come from the three shard logs of the run, because the merged JUnit file is not rewritten for a failing run and the junit line in the result block below is from an earlier run. The launcher returned 21 queue timeouts before the run; they are not failures. Format and analyzer on the file: 0 findings.
- Result lines of the run (START and END are UTC clock and epoch seconds; EXIT is the launcher exit code; exit 75 is a queue timeout that was retried):

```text
CLOCK 2027-01-01T14-13
== static
files 1; formatted 0; analyzer findings 0
STATIC_EXIT 0
== selected ps tests
START 2027-01-01T14-13 1798812813
END 2027-01-01T14-15 1798812904 EXIT 75
START 2027-01-01T14-15 1798812904
END 2027-01-01T14-16 1798812995 EXIT 75
START 2027-01-01T14-16 1798812995
END 2027-01-01T14-18 1798813085 EXIT 75
START 2027-01-01T14-18 1798813085
END 2027-01-01T14-19 1798813176 EXIT 75
START 2027-01-01T14-19 1798813176
END 2027-01-01T14-21 1798813267 EXIT 75
START 2027-01-01T14-21 1798813267
END 2027-01-01T14-22 1798813357 EXIT 75
START 2027-01-01T14-22 1798813357
END 2027-01-01T14-24 1798813448 EXIT 75
START 2027-01-01T14-24 1798813448
END 2027-01-01T14-25 1798813539 EXIT 75
START 2027-01-01T14-25 1798813539
END 2027-01-01T14-27 1798813629 EXIT 75
START 2027-01-01T14-27 1798813629
END 2027-01-01T14-28 1798813720 EXIT 75
START 2027-01-01T14-28 1798813720
END 2027-01-01T14-30 1798813811 EXIT 75
START 2027-01-01T14-30 1798813811
END 2027-01-01T14-31 1798813902 EXIT 75
START 2027-01-01T14-31 1798813902
END 2027-01-01T14-33 1798813992 EXIT 75
START 2027-01-01T14-33 1798813992
END 2027-01-01T14-34 1798814083 EXIT 75
START 2027-01-01T14-34 1798814083
END 2027-01-01T14-36 1798814174 EXIT 75
START 2027-01-01T14-36 1798814174
END 2027-01-01T14-37 1798814264 EXIT 75
START 2027-01-01T14-37 1798814264
END 2027-01-01T14-39 1798814355 EXIT 75
START 2027-01-01T14-39 1798814355
END 2027-01-01T14-40 1798814446 EXIT 75
START 2027-01-01T14-40 1798814446
END 2027-01-01T14-42 1798814537 EXIT 75
START 2027-01-01T14-42 1798814537
END 2027-01-01T14-43 1798814628 EXIT 75
START 2027-01-01T14-43 1798814628
END 2027-01-01T14-45 1798814718 EXIT 75
START 2027-01-01T14-45 1798814718
Invoke-PoshQCParallelTest: workers=3; wall-clock=100.93s; exit code=1
END 2027-01-01T14-47 1798814873 EXIT 1
QUEUE_TIMEOUTS 21
[-] ux-approve skill contract.pending locations.AC-42 carries disable-model-invocation true in the Codex bundle skill copy 14ms
[-] ux-approve skill contract.pending locations.AC-43 states when a receipt was recorded in the Codex bundle skill copy 3ms
[-] ux-approve skill contract.pending locations.AC-43 states that otherwise no receipt was recorded in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-43 states that only the coordinator records an approval in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-50 states that it is not cryptographic authentication in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-50 states that a direct store write is not prevented in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-50 states that the controls are policy-level in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-50 states that the receipt prevents fabrication by assertion in the brief source 7ms
[-] ux-approve skill contract.pending locations.AC-50 states that it is not cryptographic authentication in the brief source 5ms
[-] ux-approve skill contract.pending locations.AC-50 states that a direct store write is not prevented in the brief source 8ms
[-] ux-approve skill contract.pending locations.AC-50 states that the controls are policy-level in the brief source 7ms
[-] ux-approve skill contract.pending locations.AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that it is not cryptographic authentication in the Codex bundle brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that a direct store write is not prevented in the Codex bundle brief copy 5ms
[-] ux-approve skill contract.pending locations.AC-50 states that the controls are policy-level in the Codex bundle brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that the receipt prevents fabrication by assertion in the Claude brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that it is not cryptographic authentication in the Claude brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that a direct store write is not prevented in the Claude brief copy 4ms
[-] ux-approve skill contract.pending locations.AC-50 states that the controls are policy-level in the Claude brief copy 6ms
[-] ux-approve skill contract.pending locations.AC-50 states that the receipt prevents fabrication by assertion in the Claude bundle brief copy 5ms
[-] ux-approve skill contract.pending locations.AC-50 states that it is not cryptographic authentication in the Claude bundle brief copy 5ms
[-] ux-approve skill contract.pending locations.AC-50 states that a direct store write is not prevented in the Claude bundle brief copy 4ms
[-] ux-approve skill contract.pending locations.AC-50 states that the controls are policy-level in the Claude bundle brief copy 5ms
[-] ux-approve skill contract.pending locations.AC-52 states that editing ux-state.json alone can open a boundary in the Codex bundle skill copy 3ms
[-] ux-approve skill contract.pending locations.AC-52 states that receipt-backed gate state is not implemented in the Codex bundle skill copy 3ms
[-] ux-approve skill contract.pending locations.AC-51 lists variables in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists substitutions in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists globs outside modelled commands in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists script files in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists interpreters with inline programs in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists xargs in the Codex bundle skill copy 3ms
[-] ux-approve skill contract.pending locations.AC-51 lists find -exec in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists git checkout and git apply in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists package scripts in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists formatters with a write option in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists MCP tools in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists subprocesses in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists a human edit in the Codex bundle skill copy 2ms
[-] ux-approve skill contract.pending locations.AC-51 lists Copilot in the Codex bundle skill copy 2ms
tests=171 failures=0 errors=0 skipped=0 passed=171
repo line 974/56807 = 1.71%
CLOCK 2027-01-01T14-47
```

## Expected failures, confirmed failing (42)

- AC-42 carries disable-model-invocation true in the Codex bundle skill copy
- AC-43 states that only the coordinator records an approval in the Codex bundle skill copy
- AC-43 states that otherwise no receipt was recorded in the Codex bundle skill copy
- AC-43 states when a receipt was recorded in the Codex bundle skill copy
- AC-50 states that a direct store write is not prevented in the brief source
- AC-50 states that a direct store write is not prevented in the Claude brief copy
- AC-50 states that a direct store write is not prevented in the Claude bundle brief copy
- AC-50 states that a direct store write is not prevented in the Codex bundle brief copy
- AC-50 states that a direct store write is not prevented in the Codex bundle skill copy
- AC-50 states that it is not cryptographic authentication in the brief source
- AC-50 states that it is not cryptographic authentication in the Claude brief copy
- AC-50 states that it is not cryptographic authentication in the Claude bundle brief copy
- AC-50 states that it is not cryptographic authentication in the Codex bundle brief copy
- AC-50 states that it is not cryptographic authentication in the Codex bundle skill copy
- AC-50 states that the controls are policy-level in the brief source
- AC-50 states that the controls are policy-level in the Claude brief copy
- AC-50 states that the controls are policy-level in the Claude bundle brief copy
- AC-50 states that the controls are policy-level in the Codex bundle brief copy
- AC-50 states that the controls are policy-level in the Codex bundle skill copy
- AC-50 states that the receipt prevents fabrication by assertion in the brief source
- AC-50 states that the receipt prevents fabrication by assertion in the Claude brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Claude bundle brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle brief copy
- AC-50 states that the receipt prevents fabrication by assertion in the Codex bundle skill copy
- AC-51 keeps the uncovered section apart from the covered tools in the Codex bundle skill copy
- AC-51 lists a human edit in the Codex bundle skill copy
- AC-51 lists Copilot in the Codex bundle skill copy
- AC-51 lists find -exec in the Codex bundle skill copy
- AC-51 lists formatters with a write option in the Codex bundle skill copy
- AC-51 lists git checkout and git apply in the Codex bundle skill copy
- AC-51 lists globs outside modelled commands in the Codex bundle skill copy
- AC-51 lists interpreters with inline programs in the Codex bundle skill copy
- AC-51 lists MCP tools in the Codex bundle skill copy
- AC-51 lists package scripts in the Codex bundle skill copy
- AC-51 lists script files in the Codex bundle skill copy
- AC-51 lists subprocesses in the Codex bundle skill copy
- AC-51 lists substitutions in the Codex bundle skill copy
- AC-51 lists variables in the Codex bundle skill copy
- AC-51 lists xargs in the Codex bundle skill copy
- AC-51 states the carry contract in the Codex bundle skill copy
- AC-52 states that editing ux-state.json alone can open a boundary in the Codex bundle skill copy
- AC-52 states that receipt-backed gate state is not implemented in the Codex bundle skill copy
