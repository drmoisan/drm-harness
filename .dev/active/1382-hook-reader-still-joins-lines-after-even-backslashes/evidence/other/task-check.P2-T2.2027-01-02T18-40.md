Timestamp: 2027-01-02T18-40
Command: pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <changed files>; the launcher pester suite with -TestPath <27 files>
EXIT_CODE: 0
Output Summary:
- Changed files: `.codex/hooks/invoke-pretooluse-dispatch.ps1` (220 lines) and its bundle copy, both with SHA-256 74311c8d9b999d6e515ac827f18e084819bdeced42dd60b745099dea3fd545ca, and the new file `tests/scripts/codex-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (175 lines).
- Format and analyzer: no formatter change, 0 findings, no suppression.
- Selection rule: every test file that names either dispatcher, a hook-dispatch module or script, or the shell-reading helper, plus `HarnessHookParity.RepoGate.Tests.ps1`. Integration files run in CI.
- Pester: exit 0, 1402 passed, 0 failed, 2 skipped. Both skips are the Codex-only member row of `test-execution-policy.Registration.Tests.ps1` for the two Claude registries; they are not new.
- The tests show a second run for `Bash` and `shell_command` and none for `apply_patch`. The two standard-input readers did not change.
