# PowerShell static baseline (P0-T1)

Timestamp: 2027-01-02T03-54
Command: Invoke-PoshQCFormat -Root <worktree>; Invoke-PoshQCAnalyze -Root <worktree> (branch-current PoshQC module, script under SCRATCH)
EXIT_CODE: 0
Output Summary:
- format: exit 0, 1242 files reported "Already formatted", 0 files rewritten.
- analyze: exit 0, 0 findings ("PSScriptAnalyzer passed: no findings").
- `git status --porcelain` before the format step: empty.
- `git status --porcelain` after the format step: empty.
