Timestamp: 2027-01-01T07-12
Command: Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `scripts/harness-generation/sources/rules/orchestrator-state.md` (list introduction and two bullets of the scope section, one sentence of the first `## Enforcement` section; the second `## Enforcement` section is unchanged).
- Format, lint, and type check: N/A - Markdown has no configured tool.
- Selection: the generator check; rule: it is the contract check that reads the changed source. Every other rule contract test reads the generated copies, which this task does not change; they run in [P3-T6] after [P3-T4].
- Result: drift only in the two generated rule copies and the two generated owner-directives copies of [P3-T1], which [P3-T4] writes.
- The source holds both non-blocking statements and 0 occurrences of `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID`.
