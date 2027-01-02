Timestamp: 2027-01-01T20-34
Plan: .dev/active/1367-hook-reader-joins-lines-after-escaped-backslash/plan.2027-01-01T14-28.md

- Consumer table for P1-T5 | missing comparison rows | Added `Get-EpicMergeGateSelectorPrNumber`, `Get-EpicMergeGateDirectShapeOperand`, and `Get-OrchestrationGateCommandTargetOperand`, each in both runtimes. They read commands through the changed reader and select the pull request, the merge operand, or the worktree whose checkpoint admits a call. A seeded probe of 2500 texts per function on the Claude copies changed their result for some texts. In the sampled differences the new result followed the shell reading.
- P1-T5 | undefined term | States when a command counts as governed: its gate denies it on its own in the same state. Without this, a text whose second line is an allowlisted command, or adds a second path to a governed commit, could be read as a lost correct denial. Example: a `git -C /tmp/w commit` line ending in two backslashes, followed by `sh /tmp/v/s.sh`, yields two target paths today and one with the reference form, the same as with a plain line break.
- P1-T1 `LC-19` | unclear wording | States that the row builder already in the file composes the expected value as described.
- Scope Decisions | formatting | Removed one blank line between two bullets, which keeps the plan at 250 lines.
