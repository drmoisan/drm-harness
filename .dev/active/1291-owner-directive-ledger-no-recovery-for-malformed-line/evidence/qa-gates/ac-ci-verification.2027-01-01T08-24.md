Timestamp: 2027-01-01T08-24
Command: gh pr checks 1360; gh run view 53110548967; Invoke-TestCadence.ps1 compare for pester and pytest
EXIT_CODE: 0
Output Summary:
- Head: 46b938902ce40de6b8d8a912574f835669da54d7. CI run 53110548967 (pull_request event): success. Every check passed or was skipped; the skipped checks are the harness-self-test fixture jobs. The jobs "CI full run" and "CI Required Gate" succeeded.
- AC-19: the job "poshqc / PowerShell hook suites (Linux)" passed with 18509 passed, 0 failed, 8 skipped. Its log lists validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1 and validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1 as passing. The job runs only the two hook-suite folders, so it does not run tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1; that file passed in the Windows shard job (29 tests, 0 failures) and locally on a case-sensitive Linux host. The path-form part is in the final-qc-static evidence.
- AC-20: line coverage of .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 in the merged CI report is 94.81% (128 of 135 lines), against the CI baseline of 94.70%. Repository line coverage is 97.23% (53447 of 54968 lines), against 97.23%. The compare command reported COMPARE_OK for pester and for pytest, with no findings.
- CI cross-check: the four checks named in policy-audit.2027-01-01T08-07.md have the claimed outcome "pass" at the same head. No mismatch.
- Tool defect, not caused by this change: with -Format evidence, the compare command writes a PropertyNotFoundException for the property "reason" to stderr and leaves the reason text of the summary line blank. The Result JSON line is complete and the exit code is 0.
