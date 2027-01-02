Timestamp: 2027-01-02T18-43
Command: pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <changed file>; the launcher pester suite with -TestPath <7 files>
EXIT_CODE: 1
Output Summary:
ExpectedExitCode: 1
- Changed files: the four copies of `enforce-orchestration-preimplementation-gate-ux-records.ps1`, each with SHA-256 8f40c250d91561977bba7864e5807d001d040113f57317c6a1b3762fcfa42800 (59 lines). The diff holds the pattern and one help-block line. Neither preimplementation gate file changed.
- Format and analyzer: no formatter change, 0 findings.
- Selection rule: every test file that names `ux-records` or loads the shared parity cases, plus `HarnessHookParity.RepoGate.Tests.ps1`.
- Pester: 915 passed, 13 failed. The 11 rows that [P3-T1] assigns to this task pass. The 13 failures are the nine rows of [P3-T3] and the four rows of [P3-T4] in the fail-before table.
