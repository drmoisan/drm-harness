# Additions to item 5 of the follow-up issue text

Timestamp: 2027-01-01T17-21

This file adds to item 5 of `follow-up.2027-01-01T14-04.md`, which stays as written. The follow-up issue takes its text from both files. The behavior below exists at the merge base, and no item is changed on this branch.

5. Further cases in which the direct-merge leg takes no decision or does not see a worktree:
   - Codex merge without `-C`. The Codex gate judges such a merge by its own repository root, not by the working directory of the command. A merge that is started in an integration worktree without `-C` is therefore not examined when the repository root is on another branch. The Claude gate uses the session worktree and denies it.
   - Worktree folder without access permission. Git lists such a worktree as prunable, and the leg reads checkpoints only beneath live worktrees. A damaged or second checkpoint in that folder has no effect on the decision. The target, the planner record, and the commit of a planning fan-in merge are still verified.
   - Integration worktree with a detached HEAD. Git lists no branch for it, so the leg does not treat it as an integration branch and takes no decision. A merge there moves only the detached HEAD.
