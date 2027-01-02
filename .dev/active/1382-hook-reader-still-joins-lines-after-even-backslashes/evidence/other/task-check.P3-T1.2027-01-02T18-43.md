Timestamp: 2027-01-02T18-43
Command: pwsh -NoProfile -File SCRATCH/exec/check-files.ps1 <4 changed files>; the launcher pester suite with -TestPath <4 files>
EXIT_CODE: 1
Output Summary:
ExpectedExitCode: 1
- Changed files: both `enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` suites, `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`, and `enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1`.
- Format and analyzer: no formatter change, 0 findings.
- Selection rule: the changed test files and the one test file that loads the shared cases; no production file changed.
- Pester: 338 passed, 24 failed. The failures are listed by name in `evidence/regression-testing/fail-before` of this task and equal the expected set.
