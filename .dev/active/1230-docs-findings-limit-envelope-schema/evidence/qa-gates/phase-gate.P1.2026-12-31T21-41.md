# Phase 1 gate (P1-T7)

Timestamp: 2026-12-31T21-36
Command: env XDG_STATE_HOME=W/artifacts/test-state sh W/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1 tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: PASS as an expect-fail phase. Unit stage: 86 passed, 6 failed, 0 skipped; the 6 failures are exactly the named expect-fail tests. Static stages: 1139 PowerShell files, 0 format differences, 0 PSScriptAnalyzer findings, 0 leak-scan failures. Contract stage: 34 passed, 0 failed.

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format (repository) | `sh SCRATCH/issue-1230-staticrepo.sh` (Invoke-Formatter, check form, repository settings) | 0 | 1139 files, 0 differences |
| 2 Lint (repository) | same script (Invoke-ScriptAnalyzer, repository settings; Invoke-PoshQCLeakScan) | 0 | 0 findings; leak scan 0 failures |
| 3 Type check | none | n/a | not applicable to PowerShell |
| 4 Architecture boundary | none | n/a | the repository defines no PowerShell architecture check |
| 5 Unit | the command above | 1 | 86 passed, 6 expected failures |
| 6 Contract | launcher `pytest` suite over the three push-down contract test files | 0 | 34 passed |

Union rule: the union of the selections of P1-T1 to P1-T6, which is the two edited test files. No Python or TypeScript file changed, so those languages have no selected tests.

## Expected failures, each confirmed failing

- `Get-DocsOrderedFinding.appends a warning FINDINGS_LIMIT marker when every dropped finding is warning or info`
- `Get-DocsOrderedFinding.appends a warning FINDINGS_LIMIT marker when only a kept finding is error`
- `Get-DocsOrderedFinding.preserves Test-DocsFindingHasError across the bound: no error`
- `Get-DocsOrderedFinding.yields no error finding when an already bounded warning-only set is bounded again`
- `New-DocsCommandResult and ConvertTo-DocsEnvelopeText.bounds an exit-0 result of 101 warnings with a warning FINDINGS_LIMIT marker`
- `Bounded command envelopes.accepts the exit-0 envelope of 101 warning findings`

Relative to P0-T1 and P0-T2, the two test files show no format change and no new finding.
