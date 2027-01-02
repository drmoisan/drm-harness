Timestamp: 2027-01-02T18-39
Command: pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <changed files>; the launcher pester suite with -TestPath <26 files>
EXIT_CODE: 0
Output Summary:
- Changed files: `.claude/hooks/invoke-pretooluse-dispatch.ps1` (235 lines) and its bundle copy, both with SHA-256 4022c82704b61215ddc9030a3eff4968c2901eca6fd140d1e186667018ce2141, and the new file `tests/scripts/claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (178 lines).
- Format and analyzer: no formatter change, 0 findings, no suppression.
- Selection rule: every test file that names the dispatcher, a hook-dispatch module, or the shell-reading helper, plus `HarnessHookParity.RepoGate.Tests.ps1`. Integration files run in CI.
- First launcher call: exit 2, refused before any test, because the list held one local integration file. That file was removed from the list.
- First test run: exit 1, 6 failed. Cause: a defect of the new test helper, which converted an absent decision to a null value instead of an empty string. The helper now joins the output lines.
- Final run: exit 0, 1374 passed, 0 failed, 2 skipped. The existing dispatcher, parity, and dependency-guard files are unchanged. The dependency-guard file has the derived row for the new helper.
