# Preflight Fixes - Issue #1337

Timestamp: 2027-01-01T11-57
Plan: .dev/active/1337-parallel-task-and-model-trials/plan.2027-01-01T06-26.md

| Location | Defect class | Change |
|---|---|---|
| Rules for Every Task, PowerShell | Missing constraint | Stated the import order. Loading `BlastRadiusConfig.psm1` or `BlastRadiusConflict.psm1` after `BlastRadiusExtraction.psm1` removed `Get-PathFromLine` from the session in a direct check. |
| P1-T1, PF-003 | Missing test | Stated that `Get-PathFromLine` returns no folder path and no unconfigured root-level file, and added a test row. |
| P2-T3, PF-001 | Missing test | Added `--no-renames` to the diff call and a test row. Without it, a rename hides its old path. |
| P2-T3, PF-002 | Missing test | Added a test row that loads the real modules together. |
| P3-T1, PF-004 | Missing test constraint | Named the checkpoint isolation rules that an existing suite applies to every suite that loads the gate. |
| P3-T2 | Citation correction | Replaced "the two Parity suites" with the suites that read the brief. |
| Size Justification | Size guideline | Added the section, because the added rows take the plan over 250 lines. |
