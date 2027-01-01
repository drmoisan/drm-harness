# Static baseline of remediation cycle 1

Timestamp: 2027-01-01T15-40
Command: pwsh -NoProfile -File SCRATCH/issue-1331-r-static.ps1 (Invoke-Formatter compare and Invoke-ScriptAnalyzer with the repository settings, over the 12 PowerShell files of the write set)
EXIT_CODE: 0
Output Summary:
- Format check: exit 0, 0 of 12 files would change.
- Analyzer: exit 0, 0 findings in 12 files.
- No test suite ran in this phase. The existing `Phase 0 baseline` is `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` and `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/evidence/baseline/ci-baseline.pytest.2027-01-01T11-18.md`.
