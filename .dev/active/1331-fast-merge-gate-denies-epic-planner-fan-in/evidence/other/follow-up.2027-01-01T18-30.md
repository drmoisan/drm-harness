# Further merge-base behavior for the follow-up issue [P2-T3]

Timestamp: 2027-01-01T18-30
Command: N/A (documentation)
EXIT_CODE: 0
Output Summary: five items exist at the merge base and are not changed on this branch. No issue was filed in this cycle.

This file adds to `follow-up.2027-01-01T14-04.md` and `follow-up.2027-01-01T17-21.md`, which stay as written. The follow-up issue takes its text from all three files.

1. Shared lookup and parser. `Get-EpicMergeGateChildCiOrdinalProperty` compares property names with `-ceq`, which ignores invisible characters, and returns the first match. The direct-merge leg and the child CI helper use it, and they parse checkpoints with `ConvertFrom-Json`, which keeps the last value of a repeated name. Execution-time decisions can therefore read an ambiguous checkpoint as a clear one. The planning route no longer uses either. Move the strict lookup and parser of the planner helper to a shared place and use them in both.
2. Target selection. The leg takes no decision for an integration worktree with a detached HEAD, or for a `-C` path that the worktree list does not contain. See item 5 of both earlier files.
3. Prunable worktrees. The leg drops a worktree that git lists as prunable, so a checkpoint beneath it is not read.
4. Inaccessible worktrees. A checkpoint beneath a worktree folder without access permission is not read, and the decision does not mention it.
5. Exit code conversion. `Invoke-DocsOnlyGitExe` converts a missing exit code to the integer 0. A git process that ends without an exit code would read as successful. The planner route also checks the exact output of each call, so an empty output still denies there.
