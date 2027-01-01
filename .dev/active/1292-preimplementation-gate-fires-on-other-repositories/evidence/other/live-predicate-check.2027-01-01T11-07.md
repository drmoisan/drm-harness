Timestamp: 2027-01-01T11-07
Command: pwsh -NoProfile -File SCRATCH/issue-1292-live.ps1 -W <item worktree>
EXIT_CODE: 0
Output Summary:
The orchestrator ran Test-OrchestrationGateForeignRepositoryCommand of each surface with real git at head 1f63e68dbeeb72a8ae4ea15fdfc5aac8610c1393, while CI was running. The timestamp is the time of this record. <other> is a new repository under SCRATCH; <session> is the main checkout. The Claude and Codex results are identical.

| Command | Result |
|---|---|
| `git -C <other> add f` | True |
| `git -C <other> commit -m m` | True |
| `git -C <other> -c core.editor='x add g' commit` | False |
| `GIT_EDITOR='x add g' git -C <other> commit` | False |
| `git -C <other> --% add g` | False |
| `git -C <item worktree> add f` | False |
| `git -C <session> add f` | False |
| `git -C <session>/scripts add f` | False |
