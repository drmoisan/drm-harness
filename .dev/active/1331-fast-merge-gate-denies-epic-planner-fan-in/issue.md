# fast-merge-gate-denies-epic-planner-fan-in (Issue #1331)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/ (Issue #1331)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1331
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1331
- Last Updated: 2026-12-31
- Work Mode: full-bug

## Summary

The fast-mode direct-merge gate `enforce-epic-merge-gate-direct.ps1` (issue #1246) denies the epic planner's fan-in merges of prepared child branches into the epic integration branch. During planning no `epic-orchestrator-state.json` exists, so the gate returns `EPIC_FAST_MERGE_NOT_VERIFIED` at stage T and the `/epic-plan` fan-in step cannot complete for a fast-mode epic.

## Environment

- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: `/epic-plan` with fast mode, followed by the planner fan-in `git merge` in the integration worktree
- Data source or fixture: epic `ux-gated-workflow` (#1325), integration branch `epic/ux-gated-workflow-integration`

## Steps to Reproduce

1. Run `/epic-plan` for a fast-mode epic so that preparation-mode children commit plans on their own branches.
2. Let the epic planner reach its fan-in step, which merges each prepared child branch into the integration worktree.
3. Observe the PreToolUse denial on the `git merge` command.

## Expected Behavior

The planner fan-in merge of planning records (feature folder, plan, research, preflight receipt) into the integration branch is admitted during planning, under a verifiable planner condition such as a valid `epic-planner-state.json` naming the integration branch and the child branch being merged.

## Actual Behavior

The gate denies the merge with `EPIC_FAST_MERGE_NOT_VERIFIED` (stage T: the integration worktree matches the integration branch pattern, but no epic checkpoint resolves). The planner halts and the owner must run the merges manually.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `EPIC_FAST_MERGE_NOT_VERIFIED` stage T (target): integration worktree matches the integration branch pattern but no epic checkpoint resolves.

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The gate was written for execution-time child merges by `epic-orchestrator` and does not model the planner fan-in. Forging an epic execution checkpoint to pass it would circumvent the control, so the planner correctly halts. Inspect `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and its Codex counterpart.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: admit a planner fan-in merge when `epic-planner-state.json` names the integration branch and the merged branch is a recorded child branch; keep the denial for every other merge with no epic checkpoint.
- [ ] Integration scenario to retest: fast-mode `/epic-plan` completes fan-in without owner-run merges.
- [ ] Manual verification notes: confirm execution-time merges still require the epic-orchestrator checkpoint.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
