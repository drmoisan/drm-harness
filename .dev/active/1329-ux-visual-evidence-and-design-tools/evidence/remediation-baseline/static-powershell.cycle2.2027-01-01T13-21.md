# Static PowerShell baseline: remediation cycle 2

Timestamp: 2027-01-01T13-20
Command: `Invoke-PoshQCFormat` in check mode (no write) and `Invoke-ScriptAnalyzer` with the repository settings over every PoshQC-scanned file, from a script under SCRATCH
EXIT_CODE: 0
Output Summary: format check 1197 files, 0 would change; PSScriptAnalyzer 1189 files, 0 findings (0 error, 0 warning, 0 information). Both ran before any code or test edit of this cycle. No test suite ran in this task.

Phase 0 baseline of the orchestration, cited and not run again:

- `evidence/baseline/pester.2027-01-01T09-43.md`
- `evidence/baseline/pytest.2027-01-01T09-43.md`
- `evidence/baseline/jest-extension.2027-01-01T09-43.md`

Line coverage of the three Penpot files before this cycle:

| File | Covered lines | Line coverage | Source |
| --- | --- | --- | --- |
| `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | 114 of 114 | 100% | `evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md` |
| `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | 138 of 150 | 92.00% | `evidence/qa-gates/remediation-gate.F1-F3.2027-01-01T13-07.md` |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 100 of 100 | 100% | `evidence/qa-gates/remediation-gate.F1-F3.2027-01-01T13-07.md` |
