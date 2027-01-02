Timestamp: 2027-01-01T21-53
Command: git -c core.longpaths=true worktree remove <path> in a throwaway repository created under SCRATCH (R-311)
EXIT_CODE: 0
Output Summary:

| Row | Result | Detail |
|---|---|---|
| R-310 | NOT VERIFIED, non-blocking deviation | Removal of a worktree whose paths exceed the Windows limit needs a Windows host; this host is Debian. The Pester jobs of .github/workflows/_poshqc.yml run on windows-latest and verify the argument form and the gate decisions there, not a real over-long path deletion. |
| R-311 | PERFORMED | Git 2.47.3 on Linux accepted the option, removed the throwaway worktree with exit 0, and wrote no core.longpaths value to the repository configuration. |
| R-312 | NOT PERFORMED, non-blocking deviation | Observing that the live hook chain admits git worktree unlock needs a live unlock in this repository, which the delegation prohibits. |

No worktree, branch, or lock of this repository was removed or released. No cleanup script was run in apply mode, and the unlock helper was not run.
