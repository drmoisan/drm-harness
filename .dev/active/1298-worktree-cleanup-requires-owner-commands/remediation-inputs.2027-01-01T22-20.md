# Remediation Inputs: Worktree cleanup requires owner commands (Issue #1298)

Timestamp: 2027-01-01T22-20
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1298
Base: main
Merge-Base: 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1
Reviewed-Head: a442464a8ae10c038ae27be4148691e0449f95fc
Source review artifacts:
- `.dev/active/1298-worktree-cleanup-requires-owner-commands/policy-audit.2027-01-01T22-20.md`
- `.dev/active/1298-worktree-cleanup-requires-owner-commands/code-review.2027-01-01T22-20.md`
- `.dev/active/1298-worktree-cleanup-requires-owner-commands/feature-audit.2027-01-01T22-20.md`

Remediation plan target: `.dev/active/1298-worktree-cleanup-requires-owner-commands/remediation-plan.2027-01-01T22-20.md` (not yet created; `atomic-planner` authors it)

The path is full because both corrections change a hook decision, which the light path does not permit. The mode is proportionate: the corrections change no acceptance-criterion text, no public interface, and no file outside the branch diff.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the adapters, pure files, bundle copies, and tests are in this branch, and the worktree listing that the check needs is already collected.
Finding-Scope: contained

- Location: `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (`Add-StandaloneWorktreeFact`, `Listing`), `.claude/hooks/hook-standalone-worktree-removal.ps1`, and `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (parallel records).
- Observed by execution: the target is clean and merged. A second registered worktree at `<target>/.claude/worktrees/agent-inner` holds an untracked file. `git status` of the target prints nothing, because `.claude/worktrees` is ignored. Both gates allow the removal, also when the inner worktree is locked with the reason of a live agent process. The deletion itself was not executed.
- Expected: no removal that can lose uncommitted or unmerged work.

Required result:

1. For a standalone target and for a parallel planning record, a registered worktree root inside the target, other than the target itself, refuses with the existing code `IN_USE` and a detail that names the inner path.
2. The refusal does not depend on whether the inner worktree is clean, locked, or missing on disk.
3. A target with sibling worktrees only, or with a root that shares a name prefix (`/x/wt` and `/x/wt-2`), is still allowed.

## Finding F2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: both new adapters are in this branch and can read the checkpoint state below each live root through their existing seams.
Finding-Scope: design

- Location: `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (`Test-StandaloneWorktreeRunRecorded`) and `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (`Add-PlannerWorktreeInUseFact`).
- Observed by execution:
  - (a) Standalone target, truncated `parallel-orchestrator-state.json` at the main root: allow. The intact file records the pull request and gives `RUN_RECORDED`.
  - (b) Standalone target, truncated `epic-orchestrator-state.json`: allow.
  - (c) Parallel planning record, truncated `parallel-orchestrator-state.json`: allow. The intact file gives U6.
  - (d) Parallel planning record, target `orchestrator-state.json` present with mode 000: allow.
- Expected: an unreadable or ambiguous state denies the removal. The help of `Test-StandaloneWorktreeRunRecorded` states the same.

Required result:

1. For both new branches, an epic or parallel orchestrator checkpoint below any live root that exists and cannot be read, or does not parse to a JSON object, refuses. The standalone branch uses `RUN_RECORDED`, and the planner branch uses `IN_USE`. The detail names the file.
2. For a parallel planning record, a target checkpoint that exists and cannot be read refuses.
3. An absent checkpoint still permits the removal.
4. `Get-PlannerWorktreeParallelItemFact` still returns false for unparseable text (AC-4). The adapter makes the new refusal.
5. Every outcome for an epic planner record is unchanged (invariant I4).

## Requirements for Both Findings

- Each case above has a denied row that fails before the correction, and the fail-before result is recorded below `evidence/regression-testing/`. For F2, at least one standalone row runs the real resolver with mocked checkpoint text.
- R-115 is changed for the unparseable checkpoint of a parallel record. The reason is recorded in the test.
- The condition lists, the decision-order table, and the U6 description in `spec.md` state the new refusals. No acceptance-criterion text changes.
- Each bundle copy is byte-identical, and the shared planner file stays identical in its four locations.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the removal-gate, planner, standalone, and Codex planner suites>`
- `cmp` of each changed `.claude/hooks/` file with its bundle copy
- `Invoke-ScriptAnalyzer` and `Invoke-Formatter` directly on each changed PowerShell file
- Repeat probes 1 to 12 of Appendix B of the policy audit

## Do Not Do

- Do not add a force flag, a prune, a recursive delete, or an automatic removal of an inner worktree.
- Do not change `.claude/settings.json`, `CLAUDE.md`, or `AGENTS.md`.
- Do not change the shared modules below `.claude/lib/worktree-resolution/`. Other gates use them.
- Do not weaken a refusal or change an existing assertion for an epic record.
- Do not remove or unlock a worktree of this repository.

## Notes Outside This Cycle

- The epic planner branch has the same two gaps from before this branch. It needs its own issue.
- The pruned item-branch reference and the two remaining commands without the long-path option are Info rows of the code review.
