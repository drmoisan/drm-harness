Timestamp: 2027-01-01T10-50
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>, without tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1
EXIT_CODE: 0
Output Summary:
- Non-blocking deviation. P1-T3 selects every test file under `tests/scripts/` that matches its search, which includes `codex-pretooluse-integration.Tests.ps1`.
- The file name matches the integration-lane suffix `integration.tests.ps1` of `config/test-execution-policy.json`, so it does not run locally.
- CI evidence for the file: the jobs `poshqc / PowerShell QC shard 1` to `shard 6` and `poshqc / PowerShell hook suites (Linux)` on the pull request head.
