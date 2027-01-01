Timestamp: 2027-01-01T06-59
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six files listed below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` (fix) and `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` (stub removed).
- Invoke-Formatter check: exit 0, no change. Invoke-ScriptAnalyzer: exit 0, 0 findings. Type check: N/A for PowerShell.
- Selection: the six files listed below; rule: the mirrored suites of the hook and every test file that names the hook or its symbols.
- NEW-TESTS: 31 of 31 pass without the stub. The three tests that [P2-T2] updates are the only failures.
- Queue timeouts (exit 75) before this run: 6; each was re-run.

{'pass': 195, 'fail': 3} 6 files
| fail | `running-child compliance (AC-32).reports an invalid parent ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: parent-ledger: Ledger line #1 *' to match $null, but it did not match. |
| fail | `item stop (AC-33).reports an invalid item ledger line as OWNER_DIRECTIVE_LEDGER_INVALID` | Expected exactly 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: item-ledger: Ledger line #1 is not a JSON object.', but got $null. |
| fail | `non-ASCII directive text (issue #1187).reports a non-ASCII ledger line with a mismatched digest as OWNER_DIRECTIVE_LEDGER_INVALID` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: item-ledger: *text_sha256*' to match $null, but it did not match. |
tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1: 23
tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1: 61
tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1: 8
tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1: 65
tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1: 31
tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1: 10
