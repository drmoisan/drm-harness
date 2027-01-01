Timestamp: 2027-01-01T07-30
Command: SCRATCH/issue-1291-static.sh -Gen -Leak -Path <the five files below>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1; pwsh -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check
EXIT_CODE: 0
Output Summary:
- Format (Invoke-Formatter with the repository settings): exit 0; all five files are byte-unchanged.
- Lint (Invoke-ScriptAnalyzer with the repository settings): exit 0, 0 findings. A repository-wide `Invoke-PoshQCAnalyze` on the same content also gave 0 findings (phase-gate.P3).
- Type check: N/A for PowerShell.
- Architecture boundary (`Invoke-PoshQCLeakScan`): exit 0, 0 failures.
- Contract (`Invoke-HarnessGeneration.ps1 -Check`): exit 0, no drift.
- File-size gate (`FileSizePolicy.RepoGate.Tests.ps1`): exit 0, 5 passed, 0 failed.
- Phase gates (`Invoke-PhaseGate.ps1 check`): exit 0; the phase 2 result is `passed`.
- Python static stages: N/A - no Python file in the change.
- Text check of the three test files: no drive letter, no backslash path literal, and no temporary-file call. The backslashes that remain are regular-expression escapes and one separator normalization, `Replace('\', '/')`, that the file had before this change.

| File | Logical lines | SHA-256 |
|---|---|---|
| `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | 436 | ee65034b769c095faeedb692a54d740ff1ef3cde8aa3698d6b016d6820343b65 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | 436 | ee65034b769c095faeedb692a54d740ff1ef3cde8aa3698d6b016d6820343b65 |
| `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1` | 429 | a3bc1a73e29bbc39834544c93fa21c047c82aa3a744cb22433d760cb61007871 |
| `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` | 321 | 0d1f00c259a1f5ccde6836ed65d352292c26ace5748d3a49f0a61996c168b00f |
| `tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1` | 101 | d9717ca58d4dc28239426b8fc4c756378ce47c0f236b601baec6875fddd4c112 |
