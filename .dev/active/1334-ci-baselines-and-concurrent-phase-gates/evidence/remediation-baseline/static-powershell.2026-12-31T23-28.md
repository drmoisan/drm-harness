Timestamp: 2026-12-31T23-26
Command: pwsh -NoProfile -File SCRATCH/issue-1334-ps-static.ps1 (Invoke-PoshQCFormat -Root <W>, Invoke-PoshQCAnalyze -Root <W>, Invoke-PoshQCLeakScan -Root <W>, repository-wide)
EXIT_CODE: 0
Output Summary:
- Tree: unchanged, at 43300765c. No test suite ran.
- Invoke-PoshQCFormat: exit 0; findings 0 (no file rewritten; the working-tree diff is identical before and after)
- Invoke-PoshQCAnalyze: exit 0; findings 0 (one transient engine error was retried by the tool)
- Invoke-PoshQCLeakScan: exit 0; failures 0 (990 files, 81 findings: 79 exempt, 2 allowlisted)
- Invoke-HarnessGeneration.ps1 -Check: exit 0; findings 0 (no drift)
- generate_codex_agent_variants --check: exit 0; findings 0

Citations:
- Phase 0 baseline, pester: `evidence/baseline/ci-baseline.pester.2026-12-31T22-40.md`, merge base 9aec8aca0, repository line 97.15 percent, 34512 passed, 0 failed.
- Phase 0 baseline, pytest: `evidence/baseline/ci-baseline.pytest.2026-12-31T22-40.md`, merge base 9aec8aca0, repository line 98 percent, 17158 passed, 0 failed.
- Note for S9: the current merge base of `origin/main` and `HEAD` is 4b22c27b7, so both baselines name an earlier one. The orchestrator refreshes them before `compare`. This is not a failure.
- Starting coverage of the script: `evidence/other/task-check.cycle1.P0-T1.2026-12-31T22-31.md`, 173 of 190 lines.
