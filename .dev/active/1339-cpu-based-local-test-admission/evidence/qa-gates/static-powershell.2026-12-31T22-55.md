# PowerShell static checks, final QA, second pass (P3-T1)

Timestamp: 2026-12-31T22-55
Command: sh SCRATCH/issue-1339-static-ps.sh (Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan, Invoke-HarnessGeneration.ps1 -Check, each with the worktree root)
EXIT_CODE: 0
Output Summary: all four checks pass; no file was rewritten, and all copies match within each group.

Tree: commit `ff031bff1`. This pass replaces `static-powershell.2026-12-31T22-39.md`: the full Pester run of the first pass found a defect, and its fix changed the two lock helpers.

| Check | Exit code | Finding count | Result line |
|---|---|---|---|
| Invoke-PoshQCFormat | 0 | 0 of 2036 files rewritten (SHA-256 before and after) | every listed file: Already formatted |
| Invoke-PoshQCAnalyze | 0 | 0 | PSScriptAnalyzer passed: no findings |
| Invoke-PoshQCLeakScan | 0 | 0 failures | 994 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| Invoke-HarnessGeneration.ps1 -Check | 0 | 0 | harness-generation: no drift |

Type check: not applicable, because no Python or TypeScript file changed.

## Sync with main

`origin/main` was fetched before this task and has no commit that the branch lacks (`9aec8aca0`). It was merged earlier, before P2-T1, in merge commit `905a04aa0`; `npm ci` then exited 0 in the root and 0 in `extensions/drm-harness`. No lockfile changed since. Issue #1334 has not merged.

## Copies

| Group | Copies | SHA-256 (first 16 digits), equal in all copies |
|---|---|---|
| Helper `test-execution-policy.ps1` | 4 | 5087ef2ac5a4434b |
| Helper `test-execution-lock-decision.ps1` | 4 | 4feb229c1ab2bd08 |
| Helper `test-execution-lock.ps1` | 4 | 5f7231d811f079a7 |
| Claude hook `enforce-test-execution-policy.ps1` | 2 | 962e3ec36efaa9c7 |
| Codex hook `enforce-test-execution-policy.ps1` | 2 | c3a36f74a5a5e292 |
| Launcher `Invoke-TestSuite.ps1` | 4 | 95112feef8361096 |
| Skill `test-execution-policy/SKILL.md` | 4 | fb06932203e02736 |
| Skill `execution-environment/SKILL.md` | 4 | 0f8d389d313055c9 |
