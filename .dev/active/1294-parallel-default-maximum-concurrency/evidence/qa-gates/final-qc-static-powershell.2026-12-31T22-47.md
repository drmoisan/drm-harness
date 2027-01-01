# Final QC Static - PowerShell (P5-T1)

Timestamp: 2026-12-31T22-47
Command: pwsh -NoProfile -File SCRATCH/issue-1294-psqc.ps1 <21 files> (Invoke-Formatter check and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file); pwsh -NoProfile -File SCRATCH/issue-1294-leakscan.ps1 (Invoke-PoshQCLeakScan -Root <worktree>); pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 0
Output Summary:

| Step | Command | Exit | Findings | P0-T1 baseline findings |
|---|---|---|---|---|
| Format | Invoke-Formatter check over the 21 files | 0 | 0 files changed | 0 |
| Lint | Invoke-ScriptAnalyzer over the 21 files | 0 | 0 | 0 |
| Leak scan | Invoke-PoshQCLeakScan -Root <worktree> | 0 | 0 failures (991 files, 81 findings, 79 exempt, 2 allowlisted) | 0 (PASS) |
| Generated drift | Invoke-HarnessGeneration.ps1 -Check | 0 | 0 ("harness-generation: no drift") | n/a |

- The 21 files are every PowerShell production and test file the branch changes since the merge base of `origin/main` and `HEAD` (17 files), plus four files of #1288 that the main merge brought in.
- PowerShell has no type-check step.
- `git status --porcelain` showed no change after the loop, apart from the out-of-scope mode-only changes.
- Restart pass. Restart reason: the first final-QA pass (static artifacts 2026-12-31T22-07) failed one pytest case, fixed in `.claude/skills/parallel-orchestrate/SKILL.md` (task-check.P4-T4.2026-12-31T22-44); the loop restarted from P5-T1 on the fixed tree with the same results.
