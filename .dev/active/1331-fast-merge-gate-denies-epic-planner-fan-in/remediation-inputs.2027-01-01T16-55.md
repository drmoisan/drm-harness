# Remediation Inputs: Planner fan-in route of the epic merge gate (Issue #1331)

Timestamp: 2027-01-01T16-55
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1331
Base: main
Merge-Base: 49e2fdcf90266083dd0d7efd4d952909058ae284
Reviewed-Head: 1d7f083ab1791e868259890d43c44d29dcb5d73c
Source review artifacts:
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/policy-audit.2027-01-01T16-55.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/code-review.2027-01-01T16-55.md`
- `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/feature-audit.2027-01-01T16-55.md`

The path is light: there is one contained finding, and its correction is one check at the named location in the helper. No acceptance criterion, public interface, or file outside the branch diff changes. This review opens the cycle, and the previous cycle was full. F1 to F4, A1, and A2 of the previous inputs are closed, and CI passed at the reviewed head.

## Finding N1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction is one git read and one comparison in a helper that this branch adds.
Finding-Scope: contained

- Location: `Get-EpicMergeGateDirectPlannerDetail` in `enforce-epic-merge-gate-direct-planner.ps1`, four copies, between order 8 and order 9.
- Observed: the route takes the target branch from `git worktree list` and does not read the branch that is checked out in the target folder. Both gates admit the merge, and git merges into another branch, in these states:
  - a locked integration worktree below the main checkout whose `.git` file is missing (probe L3; the merge went into `main`);
  - an integration worktree registered with a backslash in its folder name, while a folder of the main checkout exists at the slash form (probe L1; the merge went into `main`);
  - an integration worktree folder replaced by a link to another integration worktree (probe L5; residual risk 6).
- Merge base: each command was denied at stage T in both runtimes.
- Expected: the issue's requirement to admit only the planner's fan-in merge and to deny an ambiguous state.

Required result:

1. After order 8 and before the `MERGE_HEAD` check, the helper calls `symbolic-ref -q HEAD` in the target root through `Invoke-DocsOnlyGitExe`. It denies unless the exit code is 0 and the output, without its line end, equals `refs/heads/<branch>` by code unit. The denial uses a `stage K4` text that names the target branch. Every denial at orders 1 to 8 still makes no git call beyond the listing (AC-18).
2. An admitted merge then uses six git calls. The `**Git calls.**` table and its maximum, the ordered-stages table, and the helper header state this. The text of AC-18 refers to the table and does not change.
3. Residual risk 6 is removed from the header, from `## Risks & Mitigations`, and from the parity test, because the route now denies it.
4. Fixture rows in both runtimes: another branch, a detached HEAD (exit code 1), a failed call, and a timed-out call. Each row fails before the correction. Existing rows change only in their git call counts and arguments.

## Light Fix Tasks

- [x] [P0-T1] For finding N1, add the four denial rows and the changed call counts to `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json`, add the `symbolic-ref` answer and the expected arguments to `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1`, and `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1`, and record the failing result under `evidence/regression-testing/`.
- [x] [P0-T2] For finding N1, add the check to `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1`, update its header, copy the file byte for byte to `.codex/hooks/` and to both bundle hook folders, and update the risk list in `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1`.
- [x] [P0-T3] For finding N1, update the stage table, the git calls table with its maximum, and the residual risks in `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md` without a change to an acceptance criterion.
- [ ] [P0-T4] For finding N1, run the verification commands below, repeat probes L1, L3, and L5 with the real gates of both runtimes, and record the results under `evidence/qa-gates/`.

## Verification Commands

- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the seven new suites, both enforce-epic-merge-gate-direct suites, the direct parity suite, and the ProcessReduction suites under tests/scripts/dev-tools/>`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`
- Direct `Invoke-ScriptAnalyzer` and `Invoke-Formatter` over the changed PowerShell files, because the local PoshQC run on Linux skips folders whose names start with a dot.
- `gh pr checks 1363` after the push.

## Do Not Do

- Do not relax a check or an existing row.
- Do not change the leg, its suites, its decision table, the gates, a validator, or the orchestrator-state rule.
- Do not change `.claude/settings.json`.
- Do not check AC-1, AC-20, or AC-27 before CI has passed on the final head.

## Notes Outside This Cycle

- Follow-up item 5 (merges whose target is not a listed worktree, and the Codex session root) exists at the merge base and stays there. Add the case of a worktree folder without access permission.
- The follow-up issue for abort, continue, and main sync during planning is still to be filed.
