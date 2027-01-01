# Task check: P6-T16

Timestamp: 2027-01-01T15-59
Command: PoshQC format and `Invoke-ScriptAnalyzer` (repository settings) on the changed PowerShell files; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (and the launcher `pytest` suite on the selected Python tests when listed)
EXIT_CODE: 1

Output Summary:

- Changed files: tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1 (new)
- Selection and rule: Pester: every suite under tests/scripts/claude-hooks and tests/scripts/codex-hooks whose file name starts with enforce-orchestration-preimplementation-gate (including the three new ux-records suites), legacy-codex-hook-contracts, hook-dependency-guard-completeness, the three hook-dependency-failure suites, owner-directive-pass-down.Registration, PreToolUseDispatch.Parity, codex-bundle-hook-probe, the two enforce-ux-write-boundary suites, and the two scans; Python: manifest closure, two manifest completeness, and two resource contract files. Rule: every suite that loads or pins the gate files, plus the mirrored-file contracts.
- Note: One launcher run per suite is shared by P6-T12 to P6-T16. Pester totals from the shard logs: 5811 passed, 40 failed, 6 skipped (existing NoEnvelope rows); the 40 failures are exactly the rows 'states <Statement> in brief copy <Copy>' of enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1 (ten statements in each of the four brief copies), tag expect-fail, open until P6-T17; launcher exit 1 is by design. Python: see the result lines. Expect-fail task: every row except the brief rows passes; the brief rows are listed below as confirmed failing.
- Result lines of the run (START and END are UTC clock and epoch seconds; EXIT is the launcher exit code; exit 75 is a queue timeout that was retried):

```text
CLOCK 2027-01-01T15-48
== static
files 6; formatted 0; analyzer findings 0
STATIC_EXIT 0
== selected ps tests
START 2027-01-01T15-48 1798818525
END 2027-01-01T15-50 1798818616 EXIT 75
START 2027-01-01T15-50 1798818616
END 2027-01-01T15-51 1798818707 EXIT 75
START 2027-01-01T15-51 1798818707
END 2027-01-01T15-53 1798818798 EXIT 75
START 2027-01-01T15-53 1798818798
Invoke-PoshQCParallelTest: workers=4; wall-clock=239.05s; exit code=1
END 2027-01-01T15-57 1798819074 EXIT 1
QUEUE_TIMEOUTS 3
tests=91 failures=0 errors=0 skipped=0 passed=91
repo line 1607/56819 = 2.83%
== selected py tests
START 2027-01-01T15-57 1798819075
END 2027-01-01T15-59 1798819165 EXIT 75
START 2027-01-01T15-59 1798819165
============================== 45 passed in 1.24s ==============================
END 2027-01-01T15-59 1798819173 EXIT 0
QUEUE_TIMEOUTS 1
CLOCK 2027-01-01T15-59
```

## Expected failures, confirmed failing (40)

- UX record path leg parity contracts (issue #1327).states that a .. segment is never exempt in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states that a .. segment is never exempt in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states that a .. segment is never exempt in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states that a .. segment is never exempt in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states that git add and git commit are not exempted in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states that git add and git commit are not exempted in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states that git add and git commit are not exempted in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states that git add and git commit are not exempted in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states that the exemption gives no approval authority in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states that the exemption gives no approval authority in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states that the exemption gives no approval authority in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states that the exemption gives no approval authority in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the approval manifest path form in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the approval manifest path form in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the approval manifest path form in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the approval manifest path form in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the approval record path form in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the approval record path form in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the approval record path form in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the approval record path form in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the Claude gate suite line in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the Claude gate suite line in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the Claude gate suite line in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the Claude gate suite line in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the Codex gate suite line in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the Codex gate suite line in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the Codex gate suite line in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the Codex gate suite line in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the helper file name in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the helper file name in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the helper file name in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the helper file name in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the helper parity suite line in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the helper parity suite line in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the helper parity suite line in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the helper parity suite line in brief copy the Codex bundle brief copy
- UX record path leg parity contracts (issue #1327).states the profile selection path form in brief copy the brief source
- UX record path leg parity contracts (issue #1327).states the profile selection path form in brief copy the Claude brief copy
- UX record path leg parity contracts (issue #1327).states the profile selection path form in brief copy the Claude bundle brief copy
- UX record path leg parity contracts (issue #1327).states the profile selection path form in brief copy the Codex bundle brief copy
