# Follow-up items from the fourth review (not filed as issues)

Timestamp: 2027-01-01T18-49
Source: code-review.2027-01-01T18-47.md, head a13f4ce3b5b7382f2e29ef081e4c90aa0d374598

- R1 (Minor): when the root folder of a worktree is inaccessible, git lists the worktree as prunable and the direct leg drops it. An epic checkpoint below that folder that names the target branch is then not read, and the planner route admits a merge that meets every other condition. The merge base denied the same command because it had no planner route. The spec limits the check to live worktrees.
- R2 (Minor): the gate requires `next_step` in printable ASCII, and the epic-plan skill does not state this. A non-ASCII dash gives a K2 denial that does not name the cause.
- R5 (Info): the planner route does not read `epic_worthiness`. The planner validator rejects a `non_epic` verdict with a planning `next_step`.
- R7 (Info, same at the merge base): the gate takes no decision for a Codex merge without `-C`, or for an integration worktree with a detached HEAD.
- R8 (Info, same at the merge base): the shared property lookup ignores invisible characters for execution-time decisions.
