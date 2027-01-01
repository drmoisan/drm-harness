# Linux lock probe

Timestamp: 2026-12-31T22-50
Command: `pwsh -NoProfile -File SCRATCH/issue-1339-locktest.ps1 <new directory under SCRATCH> <worktree>`
EXIT_CODE: 0
Output Summary: 13 observations with real files on Linux 6.12 and PowerShell 7.7.1. All agree with AC-14: shared opens coexist, shared and exclusive opens exclude each other in both directions, and a killed holder's lock is released.

The script passes its own new directory to each function. It does not use the machine lock directory, and no repository file changed. Checks 6 to 8 use `Invoke-TestExecutionAdmissionAttempt` with its default file operations.

| Check | Action | Observed | Expected behavior, met |
|---|---|---|---|
| 1 | Shared lock held; another process opens it shared | FREE | shared opens coexist |
| 2 | Shared lock held; another process opens it exclusively | BUSY IOException | shared excludes exclusive |
| 3 | Exclusive lock held; another process opens it shared | BUSY IOException | exclusive excludes shared |
| 4a | A child process holds the lock shared; exclusive open | BUSY IOException | shared excludes exclusive |
| 4b | The same child is killed; exclusive open | FREE | a killed holder's lock is released |
| 5a | Run record held with `FileShare.Read`; another process reads it | `{"suite":"pester"}` | the record is readable |
| 5b | Run record held with `FileShare.Read`; another process opens it exclusively | BUSY IOException | a live record refuses an exclusive open |
| 6a | State directory exists before the first attempt | False | precondition |
| 6b | Default seams: first attempt, cost 60, budget 80 | Free, 1 record | the directory is created and the run admitted |
| 7 | Default seams: second process, cost 60 | Busy (Budget), 1 record | the first record is seen |
| 8a | First process killed; its record still exists | True | precondition |
| 8b | Default seams: next attempt, cost 60 | Free, 1 record | the dead run is not counted |
| 8c | Record of the killed process after that attempt | False | the record is deleted |

This run repeats the probe of `linux-lock-probe.2026-12-31T21-42.md` after the final QA fix routed the file operations of the lock helper through one function. Every observation is unchanged.
