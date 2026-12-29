# Final-QC static artifact: PowerShell (P2-T1)

Timestamp: 2026-12-17T18-27
Command: format check without rewriting (`Invoke-Formatter` output compared with the file text) and `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` on tests/scripts/ci/NpmAuditGate.Tests.ps1; file-size repo gate `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`
EXIT_CODE: 0
Output Summary: All steps exit 0 with 0 findings, equal to the P0-T1 baseline (0 and 0). The worktree had no file rewritten by the format step (`git status` clean before the run). File-size gate: 5 tests, 0 failed; the changed test file is 402 lines. Type check: not applicable to PowerShell.

| Step | Exit code | Finding count |
|---|---|---|
| Format check (no rewrite) | 0 | 0 |
| Invoke-ScriptAnalyzer | 0 | 0 |
| File-size repo gate | 0 | 0 (5 passed) |
| Type check | not applicable | not applicable |
