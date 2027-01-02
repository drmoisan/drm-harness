# 2026-12-10-worktree-cleanup-requires-owner-commands (Spec)

- **Issue:** #1298
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Ready for planning
- **Version:** 0.3
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)
- **Research of record:** `.dev/active/1298-worktree-cleanup-requires-owner-commands/research/2026-12-31T01-24-worktree-lifecycle-cleanup-research.md` (VERDICT: DEFECT PRESENT). Where this spec and the research differ (lock-reason format, detached cleanup library, file-size rule), this spec governs; each difference was re-checked on the merged tree or observed on the host after the research was written.
- **Environment brief:** `.claude/skills/execution-environment/SKILL.md` (tool routes, hook execution context, command-text restrictions, and the contract tests that pin mirrored files; cited, not restated)

## Context
After a parallel run and a standalone feature run had both merged, four separate defects left worktrees behind. The owner removed each one by hand, with `git worktree remove --force --force` or a long-path delete, because the removal hooks and run rules block every agent path. No run can finish its cleanup unattended.

- **A.** Worktrees created during planning are never registered for cleanup.
- **B.** Agent worktree locks can outlive the session that wrote them.
- **C.** Standalone feature runs have no authorized worktree-removal path.
- **D.** Worktrees cannot be deleted on Windows because of path length.

All four defects are still present on the tree that contains the current `origin/main`.

Three safety limits bound the fix:

1. No uncommitted or unmerged work is lost.
2. No forced removal is used, and no deletion stands in for one.
3. `.claude/settings.json` is not changed.

Environment:
- OS/version: Windows 11 (defect D); defects A to C on any OS
- Python version: not applicable
- Command/flags used: parallel-run closing; `git worktree remove <path>` after a standalone run merged
- Data source or fixture: a parallel run with a re-plan and a preparation worktree; a standalone feature run with a sibling worktree; a worktree holding about 22,000 untracked archive files

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. **Defect A:** run `/parallel-plan`, with the planner creating a re-plan worktree on a `replan/<item-branch>` branch and a detached-HEAD preparation worktree. Run the parallel run to closing.
2. **Defect B:** end a Claude Code session without it releasing the lock of an agent-isolated worktree, then run `git worktree remove <path>` without force.
3. **Defect C:** merge the pull request of a standalone feature run, then remove its sibling worktree with `git worktree remove <path>`.
4. **Defect D:** on Windows, remove a worktree whose paths exceed 260 characters. Examples:
   - an item worktree under `.claude/worktrees/agent-<id>/`;
   - a sibling worktree with an untracked `artifacts/drm-copilot-harness/.dev/archive/<long feature slug>/evidence/...` tree.

Expected:
- **A.** Every worktree a planner or orchestrator creates is recorded when it is created, so run closing can remove it under the run's authorization.
- **B.** A worktree whose locking session has verifiably ended can be removed without force.
- **C.** A standalone run can have its own worktree removed once its checkpoint records that the PR merged and the merge commit is an ancestor of `origin/main`.
- **D.** Worktree removal succeeds on Windows.

Actual:
- **A.** Neither planning worktree appears in any item record of the run manifest or the parallel checkpoint. At run closing the worktree-removal hook denied the two planning worktrees, because no checkpoint links them to the run.
- **B.** The issue reports that agent-isolated worktrees stayed locked with the reason `claude agent <agent-id> (pid <n>)` after the agent finished. `git worktree remove` then needs `--force --force`, which the run rules forbid, so cleanup stalls. See the lock-reason observation below for the current format and the narrowed scope.
- **C.** The removal gate accepts authorization only from an epic or parallel checkpoint, so `git worktree remove` was blocked.
- **D.** `git worktree remove` failed with `error: failed to delete '<worktree>': Filename too long`. Git unregistered both worktrees but left their folders on disk.

Lock-reason observation (Debian host, 2027-01-01, Claude Code 2.1.358):
- `git worktree list --porcelain` shows `locked claude agent agent-<id> (pid <n> start <m>)`.
- `<n>` is the process id of the Claude session, not of a per-agent process. `<m>` equals the `starttime` field (field 22) of `/proc/<n>/stat`.
- Nine other agent worktrees, whose agents had finished, carried no lock while the same session was still running. This runtime version therefore releases the lock when an agent finishes.
- The residual defect is a lock left by a session that ended without releasing it. A lock whose session is still running stays in place, even if the agent itself has finished.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `error: failed to delete '<worktree>': Filename too long`
- Snippet: lock reason as reported in the issue, `claude agent <agent-id> (pid <n>)`
- Snippet: lock reason as observed on 2027-01-01, `claude agent agent-<id> (pid <n> start <m>)`


## Scope & Non-Goals
- In scope (one item, four parts, per section 9 of the research of record):
  - **A. Parallel planning worktrees.** Extend the issue #1161 planner allow branch of the Claude removal gates so it also reads `planner_worktrees[]` from `artifacts/orchestration/parallel-planner-state.json`, supports detached-HEAD records, accepts an optional `item_branch` field, adds in-use condition U6, and authorizes only a plain removal command for these records. The parallel planner records each preparation and re-plan child worktree. `### Run Closing` removes the recorded planning worktrees without the repository-wide `cleanup-worktrees.sh --apply`.
  - **B. Agent lock release.** A PowerShell helper under `.claude/lib/worktree-lock/` that unlocks a worktree only when its lock reason fully matches the agent pattern, the worktree directory exists on this host, and the named process does not exist, with coded refusals. Every removal step named in this spec, except the cleanup scripts and the `cleanup-merged-worktrees` skill, calls it before a plain removal.
  - **C. Standalone removal.** A standalone allow branch for both Claude removal gates (new pure file and new adapter) with conditions S1 to S7 and a plain-command condition, and a post-merge removal step in `.claude/skills/orchestrate/SKILL.md`.
  - **D. Long paths.** `git -c core.longpaths=true worktree remove` in the cleanup scripts and in every skill and agent removal step named in this spec, with gate rows proving the `-c` form is decided identically to the plain form.
- Out of scope / non-goals (deferred, with reasons):
  - **D2, a long-path delete helper for an existing orphan directory.** It is a destructive recursive delete, which the safety limits exclude. Its live behavior cannot be unit-tested without real files, and D addresses the cause for new removals. Existing orphan directories stay reported as `ORPHAN_DIR` by `scan_orphan_dirs`.
  - **The long-path option in `.claude/lib/bash/abandon-parallel-item.sh`.** That script runs `git worktree remove` for an abandoned item. Its argument list is pinned by the shared fixtures under `tests/fixtures/parallel_abandon/` and by the Python reference `scripts/dev_tools/parallel_mutation_abandon_cli.py`. Changing it is a follow-up.
  - **A forced command under the existing allow branches.** The parallel item, epic feature, epic planner, and cleanup manifest branches derive only the target path and ignore a force flag. That acceptance of a forced command predates this item and is unchanged by it.
  - **The Codex standalone branch, the Codex parallel-planner records, and `.agents/skills/` text.** Codex has no parallel removal gate, the same divergence recorded in the issue #1270 item 8(b) deferral, and no lock helper. A separate follow-up.
  - **Python and TypeScript validation of `planner_worktrees[]` in the parallel planner checkpoint.** The key is tolerated by the planner validators, and the gate re-validates each record. Validator parity is a follow-up.
  - Releasing the lock when an agent finishes. That is Claude Code runtime behavior outside this repository; the B helper covers the residual.
  - Shorter worktree roots and archive folder names (runtime-chosen paths).
  - Any `--force` removal path, any `git config core.longpaths` write, and any change to `.claude/settings.json`, `CLAUDE.md`, an agent `tools` list, or a skill `allowed-tools` list. No entry is needed: a `(pattern)` suffix on a `tools` entry admits the bare tool (`## Tool Routes by Agent` of the environment brief), and `.claude/settings.json` already allows the `pwsh` and `git` commands these steps use.
- Explicitly excluded systems, integrations, or datasets:
  - `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md` (frozen surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`). Their removal steps keep the form without the long-path option.
  - `.codex/hooks/enforce-epic-worktree-removal-gate.ps1` and `.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1` (behavior unchanged; only the byte-identical shared pure file changes beneath them).
  - The `cleanup-worktrees.sh` apply-mode unlock behavior (`BLOCKED-LOCKED` stays a report row; the script does not call the B helper).
  - The four copies of the environment brief (research section 6: no brief fact changes).

## Root Cause Analysis
- **A.** The planner allow branch (`Get-PlannerWorktreeRemovalTargetDecision` in `.claude/hooks/enforce-worktree-removal-gate-planner.ps1`) reads only `artifacts/orchestration/epic-planner-state.json`, and `Get-PlannerWorktreeCandidateRecord` in `.claude/hooks/hook-planner-worktree-removal.ps1` admits only records with a non-empty string `branch`, so a detached-HEAD worktree can never be a candidate. The parallel planner records no worktree at all (`**No planner worktrees.**` in `## Artifact Home` of `.claude/skills/parallel-plan/SKILL.md`), and `### Run Closing` substep 4 of `.claude/skills/parallel-orchestrate/SKILL.md` depends on the repository-wide `cleanup-worktrees.sh --apply`, which it skips whenever any delete-eligible row is not this run's worktree.
- **B.** The lock reason is written by the Claude Code runtime, and no repository file parses it. When a session ends without releasing its locks, nothing in the repository can tell that the locking process is gone. The only documented unlock is `### Run Closing` substep 1 ("only when the lock reason names the item's own agent"), with no liveness check; the orchestrate skill, the parallel-plan skill, and the epic-plan preparation removal step have no unlock rule. The U3 in-use condition of the planner branch refuses any locked worktree.
- **C.** Both Claude gates (`.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `.claude/hooks/enforce-epic-worktree-removal-gate.ps1`) authorize only from parallel `items[]`, epic `features[]`, epic planner records, or the cleanup manifest. None reads the per-feature `artifacts/orchestration/orchestrator-state.json`, and S9 step 7 of `.claude/skills/orchestrate/SKILL.md` has no following step that removes the run's worktree after `pr_merge` is recorded.
- **D.** No production file passes `core.longpaths`. `remove_worktree_safe` and `cleanup_consolidation_on_abort` in `cleanup_worktrees_actions_lib.sh` call `cleanup_wt_git worktree remove "$path"`. `remove_detached_worktree` in `cleanup_worktrees_detached_lib.sh` has no git removal call of its own; it reaches git through `remove_worktree_safe`, so it is corrected by the change to that function. Every skill removal step instructs a plain `git worktree remove <path>`. Git for Windows disables long-path support for builtins by default.
- Related: #1296 (records-only changes blocked by gates), the same class of defect.


## Conditions for a removal or an unlock

Each list is complete: the action happens only when every condition in it holds. In the three removal lists, "both gates" means the parallel and the epic Claude removal gates, which are conjunctive. After both gates allow, git itself still refuses a plain removal of a locked worktree or of one with modified or untracked files.

### Named parallel planning worktree (removal)

1. Every hook dependency loaded, and the run-target resolution of each gate is not `Ambiguous`.
2. The command is one plain removal command (`Test-PlainWorktreeRemovalCommand`).
3. A `planner_worktrees[]` record of `artifacts/orchestration/parallel-planner-state.json` beneath a live worktree root has a non-empty string `branch`, that branch is checked out at the target, and the record's `path`, when present, is safe and names the target.
4. Exactly one record names the target across both planner checkpoints and every live root, and exactly one live worktree has the branch checked out.
5. `item_branch` is absent, or is valid by `Test-ParallelPlannerWorktreeItemBranch`.
6. `purpose` is exactly `preparation`, and `preparation_status` is exactly `prepared` or `fanned_in`.
7. None of these in-use conditions holds:
   - U1: the target equals or encloses the session root, or is the root that holds the planner checkpoint.
   - U2: the target is the main checkout.
   - U3: the target is locked.
   - U4: the target's own orchestrator checkpoint does not parse, or its `next_step` is not `S5_atomic_execution`.
   - U5: an epic-orchestrator checkpoint records the branch or the target path.
   - U6: a parallel-orchestrator checkpoint records the branch or the target path on an unfinished item.
   - Nested worktree: another registered worktree, including a bare, locked, or prunable one, lies inside the target.
   - Unreadable state: `epic-orchestrator-state.json`, `parallel-orchestrator-state.json`, `epic-planner-state.json`, or `parallel-planner-state.json` below a live worktree root, or the target's own `orchestrator-state.json`, is not verifiably absent and cannot be read as a JSON object; or one of these files is not verifiably absent below a registered root outside the live set; or the live roots cannot be listed.

   The last two conditions refuse with `PLANNER_WORKTREE_IN_USE` and name the inner worktree or the file. They are evaluated after conditions 1 to 6 and U1 to U6, in this order, and before git runs on the target. They apply to parallel records only; the removal of an epic planner record is unaffected.
8. `git status --porcelain=v1 --untracked-files=all` in the target exits 0 and prints nothing.
9. `HEAD` of the target resolves, and is an ancestor of `refs/remotes/origin/<item_branch>` (when recorded) or of `refs/remotes/origin/<branch>`. An error from the first check refuses; it does not fall through to the second.

### Detached parallel planning worktree (removal)

1. Conditions 1, 2, 5, 6, and 8 of the named list.
2. A `planner_worktrees[]` record of `artifacts/orchestration/parallel-planner-state.json` beneath a live worktree root has `branch` JSON `null` and a safe `path`; the main checkout root joined with `path` equals the target; and the target's entry in the worktree listing has no `branch` line.
3. Exactly one record names the target across both planner checkpoints and every live root, and exactly one registered worktree has that root.
4. None of the in-use conditions of condition 7 of the named list holds, including the nested-worktree and unreadable-state conditions. U5 and U6 compare the target path only, because there is no branch to compare.
5. `HEAD` of the target resolves, and is an ancestor of `refs/remotes/origin/<item_branch>` (when recorded) or of `refs/remotes/origin/main`. An error from the first check refuses; it does not fall through to the second.

### Standalone worktree (removal)

1. Every hook dependency loaded, and the run-target resolution of each gate is not `Ambiguous`.
2. `<target>/artifacts/orchestration/orchestrator-state.json` exists and parses to a JSON object.
3. The checkpoint is standalone: no `epic_mode` JSON `true`, no `parallel_mode` JSON `true`, and no non-blank `parallel_slug`.
4. The command is one plain removal command (`Test-PlainWorktreeRemovalCommand`).
5. `pr_gate.pr_number` is a JSON integer above 0.
6. `pr_merge.merge_commit_sha` is a full lowercase object id, and `pr_merge.target_branch` is exactly `main`.
7. The target is a registered, non-bare worktree.
8. The target is not the main checkout, neither equals nor encloses the session root, and contains no other registered worktree, including a bare, locked, or prunable one.
9. The target is not locked.
10. No epic or parallel checkpoint records the PR number or the target path, and each `epic-orchestrator-state.json` and `parallel-orchestrator-state.json` below a live worktree root is absent or readable as a JSON object. Below a registered root outside the live set each file is absent. A live-root listing that fails or is empty refuses.
11. `git status --porcelain=v1 --untracked-files=all` in the target exits 0 and prints nothing.
12. The merge commit is an ancestor of `refs/remotes/origin/main`.
13. `HEAD` of the target is an ancestor of the merge commit.

### Lock release

1. `-WorktreePath` is an absolute path.
2. `git worktree list --porcelain` exits 0 and lists a worktree whose root equals the path.
3. That worktree is locked.
4. The whole lock reason matches the agent pattern, and its pid parses as an `Int32`.
5. The worktree's root directory exists on this host.
6. The process query for that pid returns the specific "no process with this id" result. Any other result, including any other error, counts as running.

A lock that fails any of conditions 4 to 6 is foreign, unparseable, not local, or live, and stays in place.

## Owner decisions

The following are left out because of a safety limit, or because only the owner can decide them:

- **Existing orphan directories on Windows.** Folders that git has unregistered but left on disk need a recursive delete, which the safety limits exclude.
- **A lock whose session is still running although its agent finished.** The pid names the session, so the helper cannot tell this case from a working agent. The lock stays until the session ends or the owner unlocks it.
- **A lock from another host or container.** The pid has no meaning on this host. The lock stays and is reported as `AGENT_LOCK_NOT_LOCAL`.
- **Squash-merged standalone runs.** `HEAD` is not an ancestor of a squash commit, so the gate refuses with `STANDALONE_WORKTREE_HEAD_AFTER_MERGE`.
- **Ignored files.** `git worktree remove` deletes ignored files without a refusal, and the status check does not list them. This includes the gitignored checkpoint. It is the behavior already accepted for issue #1161 and recorded in `## Preparation Worktree Records` of the epic-plan skill.
- **Tracked files marked `assume-unchanged` or `skip-worktree`.** `git status` does not list a change to such a file, so the gates and git itself treat the worktree as clean and the removal deletes the change. The second review observed this for `assume-unchanged` (finding M1, minor). The bit is set only by a manual command. The gates could refuse when `git ls-files -v` shows such an entry; whether to add that refusal is open.


## Proposed Fix

### Design summary (what changes where):

1. **A, pure decision (shared file).** `.claude/hooks/hook-planner-worktree-removal.ps1` gains in-use condition U6, an optional `Label` fact for refusal details, and an optional `BranchRef` fact for the branch-ancestor ref. The file stays byte-identical in its four copies (`.claude/hooks/`, `.codex/hooks/`, and both bundles). `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` pins it at no more than 500 lines. If the additions would take it above that bound, the new helpers move to a new pure sibling that is also byte-identical in the same four locations and dot-sourced by both adapters.
2. **A, parallel record parsing and the plain-command check (new Claude-only pure file).** `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` holds `Get-ParallelPlannerWorktreeCandidateRecord`, `Test-ParallelPlannerWorktreeItemBranch`, `Get-PlannerWorktreeParallelItemFact` (U6 facts), and `Test-PlainWorktreeRemovalCommand`. Dot-sourced by the Claude planner adapter, which both gates load before the standalone adapter runs.
3. **A, adapter.** `Get-PlannerWorktreeRemovalTargetDecision` in `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` reads candidates from both planner checkpoints, matches detached records by path, requires a plain command for a parallel candidate, and collects U6.
4. **C, standalone branch (new files).** Pure `.claude/hooks/hook-standalone-worktree-removal.ps1` and adapter `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1`. The adapter also defines `Get-WorktreeRemovalRecordedBranchDecision`, which runs the planner branch and then the standalone branch and returns one combined outcome and suffix.
5. **C, gate wiring (minimal).** The guarded dot-source of `enforce-worktree-removal-gate-standalone.ps1` is placed in `enforce-worktree-removal-gate-planner.ps1`. In each gate file, the target-denial function gains an optional `CommandText` parameter, its caller passes the command text, and the call line `$planner = Get-PlannerWorktreeRemovalTargetDecision ...` is replaced by `$planner = Get-WorktreeRemovalRecordedBranchDecision ...` with the same parameters plus `-CommandText`. The `if ($planner.Outcome -eq 'Allow') { return $null }` line and the `+ $planner.Suffix` term of the final deny are unchanged. The `.DESCRIPTION` of each gate is corrected where it describes the planner branch: the parallel gate states that it consumes the epic-planner branch only and reads no parallel-planner checkpoint, which becomes false. Both gate files are at the 500-line bound that `tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1` pins, so these edits are made within existing lines (for example, the new parameter shares a parameter line) and that suite stays unchanged.
6. **B, unlock helper (new files).** `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` and the thin launcher `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1`.
7. **D, cleanup script.** The `cleanup_wt_git worktree remove "$path"` calls in `remove_worktree_safe` and `cleanup_consolidation_on_abort` become `cleanup_wt_git -c core.longpaths=true worktree remove "$path"`. Only `cleanup_worktrees_actions_lib.sh` changes. `cleanup_worktrees_detached_lib.sh` is not edited, because `remove_detached_worktree` removes through `remove_worktree_safe`.
8. **Text.** Parallel-plan skill and agent (recording), parallel-orchestrate skill and agent (`### Run Closing` substeps 1, 4, and 5, and the skill's `**Worktree removal gate.**` paragraph), orchestrate skill (post-merge removal step), epic-plan skill (`## Preparation Worktree Records` removal step: B helper and D form), cleanup-merged-worktrees skill (D form), and the generated `parallel-orchestration` rule (through its source).

### Boundaries and invariants to preserve:

- **I1, allow-side only.** Every new path is an allow condition. No existing allow condition is removed or reordered, and no existing deny becomes an allow except through the new conditions stated here. The one narrowing is stated in I4.
- **I2, branch order in both Claude gates.** The item and feature records first (the parallel gate checks the parallel item record and then the epic feature record; the epic gate checks them in the opposite order), then the recorded-branch decision (epic planner and parallel planner records in one candidate set, then the standalone branch), cleanup manifest, final deny. An `Ambiguous` run-target resolution still denies before any allow, as today.
- **I3, byte-identical deny for unmatched targets.** For a target that no planner record names and that holds no per-feature checkpoint (or holds one that the standalone branch classifies as not standalone), the final deny text of each gate is byte-identical to the text on the current tree, for a plain and for a forced command alike. The only additions are one ` Planner worktree: PLANNER_WORKTREE_<CODE>: <detail>.` sentence when a planner record names the target and is refused, and one ` Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.` sentence when the standalone branch refuses a standalone checkpoint, in that order.
- **I4, epic planner behavior unchanged.** For an epic-planner record, every outcome, code, and detail string of the planner branch is byte-identical to the current tree, and the command text is not evaluated. Two refusals can be added, and no allow: U6, only when a live parallel-orchestrator checkpoint names the same path or branch on an unfinished item; and `AMBIGUOUS`, only when a parallel planner record names the same target.
- **I5, Codex unchanged.** The Codex adapter keeps reading the epic planner checkpoint only and never sets `U6`, `Label`, or `BranchRef`, so Codex decisions are unchanged.
- **I6, no force.** No removal step, helper, or script introduced or edited by this change passes `--force` or `-f` to `git worktree remove`, and the B helper never passes `--force` to any git command. The two new allow branches (parallel planner records and standalone checkpoints) authorize only a plain removal command. A force flag in any spelling or position, a second operand, a chained command, or any other unmodelled text is refused, and a missing or blank command text counts as not plain. The existing branches' acceptance of a forced command predates this item and is out of scope.
- **I7, no network.** No gate branch added here starts `gh`. Merge proof is local (`git merge-base --is-ancestor`), and a stale or absent remote-tracking ref fails closed toward deny.
- **I8, pure files have no I/O.** `hook-planner-worktree-removal.ps1`, `hook-planner-worktree-removal-parallel.ps1`, and `hook-standalone-worktree-removal.ps1` hold only function definitions; they read no file, start no process, and change no session state.
- **I9, policy-level control.** Each new branch is a policy-level control, not a security control: a writer in the same session can author a record, and the git checks bound what a record can authorize. This disclosure appears in the `.SYNOPSIS`/`.DESCRIPTION` of each new file and in the regenerated rule text.
- **I10, a lock that is not verifiably finished stays.** The helper never unlocks a live, foreign, unparseable, or non-local lock. Every uncertain reading refuses.

### Dependencies or blocked work:

- No external dependency. All changes are repository files; no `.claude/settings.json` or `CLAUDE.md` change.
- Hook behavior on the branch is not exercised by isolated subagents until merge (`## Hook Execution Context` of the environment brief). Acceptance rests on Pester and bats suites, not a live run.
- Live confirmations that cannot be unit tested are recorded as non-blocking validations (see Test Strategy, manual validation).

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

| Part | File | Change | Mirrors |
|---|---|---|---|
| A | `.claude/hooks/hook-planner-worktree-removal.ps1` | U6 entry, `Label`, `BranchRef` | `.codex/hooks/hook-planner-worktree-removal.ps1`; `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`; `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/` (all byte-identical) |
| A, C | `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` (new) | parallel candidate parsing, `item_branch` check, U6 facts, plain-command check | Claude bundle; `core.json` entry |
| A | `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | read both planner checkpoints; detached matching; plain-command refusal; U6; guarded dot-sources of the new files; file description | Claude bundle |
| C | `.claude/hooks/hook-standalone-worktree-removal.ps1` (new) | S1 to S7 and plain-command pure decision and suffix | Claude bundle; `core.json` entry |
| C | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (new) | standalone adapter, seams, combined recorded-branch decision | Claude bundle; `core.json` entry |
| A, C | `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` | `CommandText` pass-through, one call replacement, `.DESCRIPTION` correction | Claude bundle |
| B | `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (new), `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (new) | unlock helper | Claude bundle; `core.json` entries |
| D | `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh` | `-c core.longpaths=true` in `remove_worktree_safe` and `cleanup_consolidation_on_abort` | Claude bundle skill copy |
| A | `.claude/skills/parallel-plan/SKILL.md`, `.claude/agents/parallel-planner.md` | recording of planning worktrees (`**No planner worktrees.**`, Completion Requirement 8, and the field list of the agent's `## Checkpoint Persistence`) | Claude bundle copies |
| A, B, D | `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md` | `### Run Closing` substeps 1, 4, and 5; the skill's `**Worktree removal gate.**` paragraph | Claude bundle copies |
| B, C, D | `.claude/skills/orchestrate/SKILL.md` | post-merge removal step | Claude bundle copy |
| B, D | `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` | the `replace` text of the `## Preparation Worktree Records` removal step; the `find` text and the `.agents` source stay unchanged, so Codex output does not change | generated `.claude/skills/epic-plan/SKILL.md` and its Claude bundle copy |
| D | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | D form in removal instructions | Claude bundle copy |
| A, B, C | `scripts/harness-generation/sources/rules/parallel-orchestration.md` | in `## Enforcement`, replace "neither gate reads `artifacts/orchestration/parallel-planner-state.json`" with the new branch description | regenerated `.claude/rules/parallel-orchestration.md` and every generated target and bundle copy of that rule |
| all | `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | entries for each new file | n/a |
| B | `quality-tiers.yml` | one entry for `.claude/lib/worktree-lock` at tier T3 with a rationale, because `scripts/dev_tools/check_quality_tiers.py` requires every `.claude/lib/<folder>` to be classified | n/a |

#### Functions/classes/CLI commands impacted:

**A, shared pure file `hook-planner-worktree-removal.ps1`:**
- `Get-PlannerWorktreeRemovalDecision`: the in-use map gains `U6 = "U6 a live parallel-orchestrator checkpoint records the worktree of <label> on an unfinished item"`, evaluated after U5, refusing with code `IN_USE`. Every detail string that today embeds `branch '<Branch>'` uses `<label>`, where `<label>` is `$Facts.Label` when it is a non-empty string and `branch '<Branch>'` otherwise. With no `Label` fact, every detail string is byte-identical to the current tree.
- `Get-PlannerWorktreeGitFactArgument`: for `BranchAncestor`, the ref is `refs/remotes/origin/<BranchRef>` when `$Facts.BranchRef` is a non-empty string, and `refs/remotes/origin/<Branch>` otherwise.
- No other function in the shared file changes behavior.

**A and C, new pure file `hook-planner-worktree-removal-parallel.ps1`:**
- `Test-ParallelPlannerWorktreeItemBranch -Value`: true only for a string that fully matches `\A[A-Za-z0-9][A-Za-z0-9._/-]*\z` (case-sensitive), contains no `..`, no `//`, and no `@{`, and does not end with `/`, `.`, or `.lock`.
- `Get-ParallelPlannerWorktreeCandidateRecord -Text`: parses parallel-planner checkpoint text tolerantly (through `ConvertFrom-PlannerWorktreeJson`) and emits one candidate per `planner_worktrees[]` entry that is an object and is either (a) a named record, `branch` a non-empty string, or (b) a detached record, `branch` JSON `null` and `path` satisfying `Test-PlannerWorktreeRelativePathSafe`. Every other entry is inert. Candidate shape: `Branch` (string, or `$null` for detached), `Record`, `Detached` (bool), `IntegrationBranch` (the record's `item_branch` when present and valid, else `''`), `ItemBranchValid` (false only when `item_branch` is present and fails `Test-ParallelPlannerWorktreeItemBranch`), `Source` = `parallel`.
- `Get-PlannerWorktreeParallelItemFact -Checkpoint -Branch -TargetPath -BaseRoot`: U6 for one parsed parallel-orchestrator checkpoint. True only when the checkpoint is an object whose `route_id` is exactly `parallel` and whose `items[]` contains an object with `merge_status` absent or not in `{merged, worktree_removed}`, `state` not exactly `withdrawn`, and either `worktree_path` matching the target through `Test-WorktreeRunRecordedPathMatchesTarget` with `-BaseRoot` (main checkout root and the checkpoint's root) or, for a named record only, `branch_name` ordinally equal to the record's `branch`. An unparseable checkpoint, a non-object root, or another `route_id` contributes `false` (the U5 precedent). For a parallel record, the adapter refuses an unparseable checkpoint and a non-object root separately with `IN_USE` (the unreadable-state condition).
- `Test-PlainWorktreeRemovalCommand -CommandText`: true only when the whole text is one git invocation of the following form, and false for `$null`, blank text, and everything else. Matching is case-sensitive and covers the whole string, so leading or trailing text, including a trailing line break, is not plain.
  - Form: `git`, then zero or more of `-C <arg>` and `-c core.longpaths=true` in any order, then `worktree remove <arg>`, with nothing else.
  - Separators are spaces or tabs only.
  - `<arg>` is exactly one of:
    - a double-quoted string that contains no `"`, `$`, backtick, or line break;
    - a single-quoted string that contains no `'` or line break;
    - an unquoted word that contains no whitespace, quote, `$`, backtick, backslash, `;`, `&`, `|`, `<`, `>`, parenthesis, brace, bracket, `*`, `?`, or `~`.
  - The value of `<arg>` is not empty and does not start with `-`, quoted or not.
  - Examples that are not plain: a force flag in any spelling or position, a second operand, a chained command, and `-c` with another value.

**A, adapter `enforce-worktree-removal-gate-planner.ps1`:**
- `Get-PlannerWorktreeRemovalTargetDecision` gains an optional `-CommandText` parameter. It builds one candidate set from `artifacts/orchestration/epic-planner-state.json` (existing parser) and `artifacts/orchestration/parallel-planner-state.json` (new parser) beneath every live root, and returns `NoRecord` before any git call when the set is empty.
- Matching: a named candidate (epic or parallel) matches as today (branch checked out at the target, optional path agrees). A detached candidate matches when the target equals the join of the main checkout root and `path` (through `Test-WorktreeRunRecordedPathMatchesTarget` with `-BaseRoot` the main root) and the porcelain stanza at the target has no `branch` line. `BranchRootCount` for a detached match is the number of stanzas whose root equals the target. `MatchCount` counts matches across both checkpoints and every live root; more than one yields `AMBIGUOUS`.
- Plain command: when exactly one record matches, `BranchRootCount` is 1, and the matched candidate's `Source` is `parallel`, a command that is not plain refuses `COMMAND_NOT_PLAIN` with detail `<label> is removed only by a plain git worktree remove command`. This check runs after the `AMBIGUOUS` check and before the `item_branch` check, the in-use reads, and any git call on the target. An epic candidate never evaluates it.
- Facts for a matched parallel candidate: `Branch` = the record's branch (detached: `''`); `Label` = `detached worktree '<record path>'` for detached, unset for named; `IntegrationBranch` = the candidate `IntegrationBranch`; `BranchRef` = `main` for detached, unset for named. A parallel candidate whose `ItemBranchValid` is false refuses `NOT_ELIGIBLE` with detail `<label> has an invalid item_branch`. Eligibility (`purpose` exactly `preparation`, `preparation_status` exactly `prepared` or `fanned_in`) is unchanged.
- For a detached match, U5 and U6 compare the target path only; no branch comparison runs.
- When the worktree listing fails, the refusal detail names every candidate. A detached candidate contributes its recorded path in place of a branch; with epic candidates only, the text is unchanged.
- U6 is collected under the same guard as U4 and U5 (single match, single root, U1 to U3 false), from `artifacts/orchestration/parallel-orchestrator-state.json` beneath every live root. U6 is collected for epic and parallel candidates alike. For a parallel record that no earlier step refuses, the adapter then refuses with `IN_USE`, before git runs on the target, a registered worktree inside the target and a state file that cannot be evaluated. An epic record does not reach these two checks.
- Resulting pushed check order: for a named parallel record with `item_branch`, `refs/remotes/origin/<item_branch>` first (exit 0 allow, exit 1 fall through, other `GIT_FAILED`), then `refs/remotes/origin/<branch>` (exit 0 allow, exit 1 `NOT_PUSHED`, other `GIT_FAILED`); for a detached record, `refs/remotes/origin/<item_branch>` first when present, then `refs/remotes/origin/main`. When the item branch's remote-tracking ref was pruned after the merge, the first check errors and the gate refuses `GIT_FAILED`; that is a deferral, not a lost worktree.

**C, new pure file `hook-standalone-worktree-removal.ps1`:**
- `ConvertFrom-StandaloneWorktreeCheckpointText -Text` returns a fact object: `Parsed` (object root), `NotParallel`, `PrNumber` (int or `$null`), `MergeCommitSha`, `TargetBranch`.
- `Test-StandaloneWorktreeNotParallel -Checkpoint`: the semantics of `Test-EpicMergeGateGreenCiNotParallel` (no `epic_mode` JSON `true`, no `parallel_mode` JSON `true`, no non-blank string `parallel_slug`).
- `Test-StandaloneWorktreeObjectId -Value`: the semantics of `Test-EpicMergeGateGreenCiObjectId` (a string of exactly 40 or 64 characters from `[0-9a-f]`).
- `Get-StandaloneWorktreeRemovalDecision -Facts`: returns the first applicable outcome in the order of `#### Data flow and validation changes` below; outcomes `Allow`, `Refuse` (with `Code`, `Detail`), `NoRecord`, or `Pending` (naming `Listing`, `RunRecord`, `Status`, `MergeAncestor`, or `HeadAncestor`). The fact `CommandPlain` carries the plain-command result; an absent fact counts as false.
- `Format-StandaloneWorktreeRefusalSentence -Code -Detail` returns `Standalone worktree: STANDALONE_WORKTREE_<Code>: <Detail>.`
- `Get-StandaloneWorktreeDenySuffix -Decision` returns `' '` plus that sentence for `Refuse` and `''` for every other outcome.

**C, new adapter `enforce-worktree-removal-gate-standalone.ps1`:**
- Seams: `Get-StandaloneWorktreeCheckpointText -Path` (file text or `$null`), `Invoke-StandaloneWorktreeGitExe -GitArgs` (returns `ExitCode`, `-1` when git cannot start, and `Output`), `Resolve-StandaloneWorktreeRunRecord -Kind -RecordField -Value -SessionRoot` (one call over `Resolve-WorktreeRunTargetByRecord`).
- `Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath -SessionRoot -CommandText` returns `Outcome`, `Code`, `Detail`, `Suffix`.
- `Get-WorktreeRemovalRecordedBranchDecision -WorktreePath -SessionRoot -CommandText`: runs `Get-PlannerWorktreeRemovalTargetDecision`; returns it when its outcome is `Allow`; otherwise runs `Get-StandaloneWorktreeRemovalTargetDecision`, returns `Allow` when it allows, and otherwise returns `Outcome` `Refuse` or `NoRecord` with `Suffix` = planner suffix followed by standalone suffix. It passes `-CommandText` to both.
- `-CommandText` is optional in every function that takes it. A missing or blank value is not plain, so the new branches refuse.

**Gate files:** `Get-ParallelWorktreeRemovalTargetDenial` and `Get-EpicWorktreeRemovalTargetDenial` gain an optional `CommandText` parameter; `Invoke-ParallelWorktreeRemovalGateDecision` and its epic counterpart pass the payload's command text unchanged.

**B, `AgentWorktreeLock.psm1`:**
- Seams:
  - `Invoke-AgentWorktreeLockGitExe -GitArgs`.
  - `Test-AgentWorktreeProcessRunning -ProcessId`: false only when `Get-Process -Id` fails with the specific "no process with this id" error (fully qualified error id beginning `NoProcessFoundForGivenId`). A found process, and any other error, return true.
  - `Test-AgentWorktreeDirectoryPresent -Path`: true when the directory exists on this host.
- `ConvertFrom-AgentWorktreeLockReason -Reason` returns `AgentId`, `ProcessId`, and `StartTime` when the reason matches `\Aclaude agent [A-Za-z0-9_-]+ \(pid [1-9][0-9]*( start [0-9]+)?\)\z` with case-sensitive matching (`-cmatch`) and the pid parses as an `Int32`; otherwise `$null`. Both the form with and the form without `start` are accepted. The `\A` and `\z` anchors reject a trailing newline. `StartTime` is the matched digits as a string, or `$null`.
- `StartTime` is not used to decide. A running pid always refuses, even when its start time differs, because that errs only toward refusing: after pid reuse the lock stays in place.
- `Get-AgentWorktreeLockStanza -PorcelainText -WorktreePath` returns `Found`, `Locked`, and `LockReason` (the text after `locked `, `''` for a bare `locked` line) for the stanza whose `worktree` root equals the target (separator-insensitive, ordinal for POSIX roots, ordinal-ignore-case for drive-letter and UNC roots).
- `Get-AgentWorktreeUnlockDecision -Facts` (pure) returns one result code from the table in `#### Error handling and logging updates`.
- `Invoke-AgentWorktreeUnlock -WorktreePath -RepositoryRoot` (`SupportsShouldProcess`) runs `git -C <RepositoryRoot> worktree list --porcelain`, decides, and only for `UNLOCK` runs `git -C <RepositoryRoot> worktree unlock <WorktreePath>`.
- Launcher `Invoke-AgentWorktreeUnlock.ps1 -WorktreePath <absolute> [-RepositoryRoot <absolute>]` (default `RepositoryRoot`: the current location) imports the module, writes the one result line to stdout, and exits with the result's exit code.

**D, shell:** `remove_worktree_safe` and `cleanup_consolidation_on_abort` in `cleanup_worktrees_actions_lib.sh`.

#### Data flow and validation changes:

**Command text.** Each gate reads the command from the payload, derives the target as today, and passes the unmodified command text with the target through its target-denial function to `Get-WorktreeRemovalRecordedBranchDecision`. The parallel item, epic feature, and manifest branches do not receive or evaluate it.

**A, parallel `planner_worktrees[]` record (written by the parallel planner):**

| Field | Rule |
|---|---|
| `branch` | Non-empty string, or JSON `null` for a detached-HEAD worktree. |
| `path` | Optional when `branch` is a string; required when `branch` is `null`. A path relative to the main checkout root with forward slashes, accepted only when `Test-PlannerWorktreeRelativePathSafe` holds (no drive prefix, no leading slash, no backslash, no colon, no empty, `.`, or `..` segment). |
| `purpose` | Exactly `preparation`. |
| `preparation_status` | `prepared` when the child returned and its item branch is pushed; `in_progress` otherwise. Only `prepared` and `fanned_in` are gate-eligible. |
| `feature_folder` | The item's feature folder (recorded; not read by the gate). |
| `item_branch` | Optional; the item's pushed branch. When present, must satisfy `Test-ParallelPlannerWorktreeItemBranch`. |
| `recorded_at` | ISO 8601 UTC date-time (recorded; not read by the gate). |

A detached record without `path`, or with an unsafe `path`, is inert: it is not a candidate, adds no suffix, and cannot authorize anything.

**A, recording rule.** The parallel planner still runs no `git worktree add`. After each preparation child, re-plan child (V1 or V2 failure), and combination re-plan child returns, it reads the child's worktree from the completion notification or from `git worktree list --porcelain` and appends or updates one `planner_worktrees[]` record before the next planning step. The `**No planner worktrees.**` paragraph and Completion Requirement 8 keep the "runs no `git worktree add`" statement and add this recording duty.

**A, Run Closing substep 4 ("Planning worktrees").** After the merge of the run-document pull request is confirmed, for each `planner_worktrees[]` record in `artifacts/orchestration/parallel-planner-state.json`:

1. Resolve the absolute path from `git worktree list --porcelain` (named record: the stanza that has the branch checked out; detached record: the stanza at the main root joined with `path`). Skip a record whose worktree is no longer registered.
2. Run the B helper.
3. When it reports `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`, run `git -c core.longpaths=true worktree remove <path>` in its own Bash call.
4. Otherwise, or on a removal refusal, record a deferral naming the path and the code.

Substep 4 no longer runs `cleanup-worktrees.sh` with `--apply`. The sentence "Add no hook allow for scratch worktrees." (skill) and its agent counterpart "Add no hook allow." are removed. Substep 5 refers to planning worktrees where it now refers to scratch worktrees. The `**Worktree removal gate.**` paragraph of the skill, which states that the gate reads no parallel-planner checkpoint, is updated to describe the new branch and keeps the token `planner_worktrees`.

**B, Run Closing substep 1.** "run `git worktree unlock <path>` only when the lock reason names the item's own agent" is replaced by "run the B helper for the path"; removal proceeds only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`; every other result is a deferral naming the code. The removal command becomes `git -c core.longpaths=true worktree remove <path>`.

**C, standalone decision order (first applicable outcome wins):**

| Step | Condition | Outcome |
|---|---|---|
| 0 | `<target>/artifacts/orchestration/orchestrator-state.json` is absent | `NoRecord` (no suffix, no git call) |
| 1 | The text does not parse to a JSON object | `Refuse CHECKPOINT_INVALID` |
| 2 (S2) | `Test-StandaloneWorktreeNotParallel` is false | `NoRecord` (no suffix) |
| 2a | `Test-PlainWorktreeRemovalCommand` is false for the command text | `Refuse COMMAND_NOT_PLAIN` (no git call) |
| 3 (S3) | `pr_gate.pr_number` is not a JSON integer above 0 | `Refuse PR_NUMBER_INVALID` |
| 4 (S3) | `pr_merge` is not an object, `pr_merge.merge_commit_sha` fails `Test-StandaloneWorktreeObjectId`, or `pr_merge.target_branch` is not exactly `main` | `Refuse NOT_MERGED` |
| 5 | `git -C <session root> worktree list --porcelain` exits non-zero | `Refuse GIT_FAILED` |
| 6 (S1) | No non-bare stanza root equals the target | `Refuse NOT_REGISTERED` |
| 7 (S1) | The target is the main checkout, or equals or encloses the session root; then: another registered worktree, including a bare, locked, or prunable one, lies inside the target | `Refuse IN_USE`; the second case names the inner worktree |
| 8 (S1) | The target stanza carries a `locked` line | `Refuse LOCKED` |
| 9 (S4) | Any of: `Resolve-StandaloneWorktreeRunRecord` for `-Kind epic -RecordField pr_number`, `-Kind parallel -RecordField pr_number` (value: the PR number), `-Kind epic -RecordField worktree_path`, or `-Kind parallel -RecordField worktree_path` (value: the target) returns a status other than `NoTarget`, returns `$null`, or throws; then, only when all four report `NoTarget`: the live roots cannot be listed, a run checkpoint below a live root is not verifiably absent and cannot be read as a JSON object, or a run checkpoint below a registered root outside the live set is not verifiably absent | `Refuse RUN_RECORDED`; the second group names the file |
| 10 (S5) | `git -C <target> status --porcelain=v1 --untracked-files=all` exits non-zero / prints any line | `Refuse GIT_FAILED` / `Refuse DIRTY` |
| 11 (S6) | `git -C <target> merge-base --is-ancestor <merge_commit_sha> refs/remotes/origin/main` exits 1 / other non-zero | `Refuse MERGE_NOT_ON_MAIN` / `Refuse GIT_FAILED` |
| 12 (S7) | `git -C <target> merge-base --is-ancestor HEAD <merge_commit_sha>` exits 0 / 1 / other | `Allow` / `Refuse HEAD_AFTER_MERGE` / `Refuse GIT_FAILED` |

Git runs only after steps 0 to 4 pass, and each git fact is collected only when the decision reports it as `Pending`. A squash-merged run fails S7 (HEAD is not an ancestor of the squash commit) and is refused; the orchestrate policy merges with `--merge`.

**C, orchestrate post-merge step.** A new numbered step 8 in `## Step S9 — CI Green Gate` of `.claude/skills/orchestrate/SKILL.md`, placed directly after step 7 and before the paragraph that begins "CI-dependent acceptance criteria:". The text from that paragraph through the DONE sentence is a region recorded by `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`, so it is neither edited nor split.

- **When it applies.** Only when step 7 recorded `pr_merge`.
- **Who removes the worktree.**
  - When the run is a delegated `Agent(orchestrator)`, that agent never removes the worktree. It reports the absolute path, and the calling main session performs the removal after the agent has returned.
  - When `/orchestrate` runs in the main session, the main session performs the removal as its last action.
  - In both cases the removal is never issued from inside the worktree.
- **Why a delegated agent must not do it.** The orchestrator SubagentStop hook `.claude/hooks/validate-orchestrator-output.ps1` resolves the item worktree from the delegation prompt. If the agent had already removed that worktree, the target could not be resolved and the stop would be blocked with `ORCHESTRATOR_CHECKPOINT_UNRESOLVED`.
- **What it does.** Resolve the run worktree's absolute path from `git worktree list --porcelain`, run the B helper, and on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED` run `git -c core.longpaths=true worktree remove <path>` in its own Bash call.
- **Agent memory.** It is committed before the merge per `## Agent Memory Commit Points`. A commit after the merge makes the gate refuse with `STANDALONE_WORKTREE_HEAD_AFTER_MERGE`.
- **Refusals.** A helper or gate refusal leaves the worktree in place and is a deferral that names the code. The session that performs the step reports the deferral in the run's final report. When the main session also owns the run checkpoint, it records the deferral in `completed_steps`.
- **DONE.** The step does not change what DONE requires. A run whose removal is deferred still reports DONE.

**D, command form.** Every removal instruction in the files named for D uses `git -c core.longpaths=true worktree remove <path>`. The gates already parse `-c <value>` as a git global option (`$script:CommandLineGlobalOptions` in `hook-command-invocation.ps1`), so the target is derived unchanged. The step texts tell the agent to quote a path that is not a plain word.

#### Error handling and logging updates:

**B helper result codes (one stdout line each):**

| Code | Line | Exit | Condition |
|---|---|---|---|
| `UNLOCK` | `AGENT_LOCK_UNLOCKED: <path>` | 0 | Locked, reason matches the pattern, directory present on this host, no process with the pid, and `git worktree unlock` exited 0. |
| `NOT_LOCKED` | `AGENT_LOCK_NOT_LOCKED: <path>` | 0 | The stanza is found and carries no `locked` line. No git write. |
| `NOT_REGISTERED` | `AGENT_LOCK_NOT_REGISTERED: <path>` | 1 | No stanza root equals the target. |
| `FOREIGN_REASON` | `AGENT_LOCK_FOREIGN_REASON: <path>: <reason>` | 1 | The lock reason is empty, has extra text, has a pid of 0, a pid that does not parse as `Int32`, or otherwise fails the pattern. |
| `NOT_LOCAL` | `AGENT_LOCK_NOT_LOCAL: <path>` | 1 | The pattern matches, and the locked worktree's root directory does not exist on this host. |
| `PID_ALIVE` | `AGENT_LOCK_PID_ALIVE: <path>: pid <n>` | 1 | The pattern matches, the directory exists, and the process seam reports the pid running (including when the query failed for any reason other than "no process with this id"). |
| `GIT_FAILED` | `AGENT_LOCK_GIT_FAILED: <path>: <list or unlock> exited <code>` | 1 | `worktree list` or `worktree unlock` exited non-zero or could not start. |
| parameter error | `AGENT_LOCK_USAGE: <message>` | 2 | `-WorktreePath` missing, blank, or not absolute. |

The helper never unlocks on any code other than `UNLOCK`, never passes `--force`, and evaluates the codes in the order `GIT_FAILED` (listing), `NOT_REGISTERED`, `NOT_LOCKED`, `FOREIGN_REASON`, `NOT_LOCAL`, `PID_ALIVE`, then unlock.

**Why `NOT_LOCAL` exists.** A pid is meaningful only on the host and in the pid namespace that wrote it. A worktree registered from the devcontainer (its workspace is under `/workspaces/`) or under another operating system has a root directory that does not exist here, so its pid says nothing about this host and the lock stays.

**Disclosed residual.** Two pid namespaces that share the same absolute path cannot be told apart. If the helper runs in a namespace that cannot see the locking session, a live session's pid reads as absent and the lock is released. The removal gates' clean, pushed or merged, and in-use checks, and git's own refusal to remove a worktree with modified or untracked files, still apply after such an unlock.

**Planner refusal codes:** the existing codes (`GIT_FAILED`, `AMBIGUOUS`, `NOT_ELIGIBLE`, `IN_USE`, `DIRTY`, `NOT_PUSHED`) are unchanged, and `COMMAND_NOT_PLAIN` is added for parallel records only (`PLANNER_WORKTREE_COMMAND_NOT_PLAIN`). U6 reports `IN_USE`; an invalid `item_branch` reports `NOT_ELIGIBLE`.

**Standalone refusal codes:** `CHECKPOINT_INVALID`, `COMMAND_NOT_PLAIN`, `PR_NUMBER_INVALID`, `NOT_MERGED`, `GIT_FAILED`, `NOT_REGISTERED`, `IN_USE`, `LOCKED`, `RUN_RECORDED`, `DIRTY`, `MERGE_NOT_ON_MAIN`, `HEAD_AFTER_MERGE`, each rendered as `Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.` and appended after the planner suffix.

**Dependency loading:** every new dot-source and module import is guarded with `Add-HookDependencyFailure` (the pattern of `enforce-worktree-removal-gate-planner.ps1`), so a load failure fails both gates closed through `Get-HookDependencyFailureDecision`.

#### Rollback/feature-flag considerations (if applicable):

- No feature flag. Rollback is a revert of the change; every new branch is allow-side, so a revert restores the current deny behavior.
- Records written by the parallel planner are tolerated by the current gates (ignored), so a reverted gate leaves recorded checkpoints harmless.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- Gate input: the Bash `PreToolUse` payload; the target is derived structurally by `Resolve-CommandLineInvocationTarget`, and the command text is read from the same payload. Gate output: unchanged allow (`$null`) or block decision objects.
- Planner checkpoint inputs: `artifacts/orchestration/epic-planner-state.json` and `artifacts/orchestration/parallel-planner-state.json` beneath every live root; in-use inputs `artifacts/orchestration/orchestrator-state.json` (U4), `artifacts/orchestration/epic-orchestrator-state.json` (U5), `artifacts/orchestration/parallel-orchestrator-state.json` (U6).
- Standalone input: `<target>/artifacts/orchestration/orchestrator-state.json` (keys `epic_mode`, `parallel_mode`, `parallel_slug`, `pr_gate.pr_number`, `pr_merge.merge_commit_sha`, `pr_merge.target_branch`).
- B helper input: `-WorktreePath`, optional `-RepositoryRoot`; output: one line and an exit code per the table above.

#### Required configuration keys and defaults:

- No new configuration file or key. `core.longpaths` is passed per command with `-c` and never written to any git configuration.
- `config/poshqc-coverage.json` needs no edit: it lists root directories, and `.claude/hooks` and `.claude/lib` already cover the new PowerShell production files.

#### Backward-compatibility expectations:

- Checkpoints without `planner_worktrees` in `parallel-planner-state.json` behave as today.
- Epic planner records, item records, feature records, and manifest removals keep every outcome and string (I3, I4).
- A per-feature checkpoint without `pr_merge` yields `STANDALONE_WORKTREE_NOT_MERGED` only when it is a standalone checkpoint and the command is plain; epic-child and parallel-child checkpoints add no suffix.
- The `-c core.longpaths=true` option is expected to have no effect in Git on Linux and macOS (an unknown `core` key in `-c` is accepted); confirmation on a Linux host is a non-blocking validation.
- Codex runtime decisions are unchanged (I5).

#### Performance constraints (latency/throughput/memory):

- No `gh` or network call is added to any hook.
- The planner branch keeps its "no git before a candidate" property across both checkpoints. The standalone branch reads one file and starts no process for a target without a standalone checkpoint, and starts at most four git processes of its own (listing, status, and two ancestry checks) for a standalone target.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
  - The Claude Code runtime lock reason has the form `claude agent <agent-id> (pid <n> start <m>)`, as observed on 2027-01-01, or `claude agent <agent-id> (pid <n>)`, as reported in the issue. A different format yields `AGENT_LOCK_FOREIGN_REASON` (fail safe).
  - The pid in the lock reason is the session's pid on the host that wrote it. The `NOT_LOCAL` check covers the case where that is not this host, with the residual disclosed in `#### Error handling and logging updates`.
  - The parallel planner and validators tolerate the `planner_worktrees` key in `parallel-planner-state.json` (presence-gated required keys only).
  - `git worktree unlock` is not denied by any repository hook (research section 1.4); live confirmation is a non-blocking validation.
- Constraints (budget, performance, compatibility):
  - File size: each file this item creates or edits stays below 700 logical lines, except Markdown documentation, which the policy exempts. The repository rule is 500 lines as guidance, 700 as advisory, and above 800 blocked. Two existing suites pin a stricter 500-line bound: one for the two gate files and one for the shared pure planner file. Both pins stay in force and unchanged.
  - PowerShell 7+; Pester v6; no temporary files in tests; tests read no `artifacts/` file and no `origin/main` (git facts come from seams).
  - The item runs on the orchestrated large path (more than three production PowerShell files).
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: new deny suffixes (`PLANNER_WORKTREE_IN_USE` with U6 detail; `PLANNER_WORKTREE_COMMAND_NOT_PLAIN`; `STANDALONE_WORKTREE_*`); new helper output lines (`AGENT_LOCK_*`); new skill and agent steps.
- Data or migration considerations: new optional `planner_worktrees[]` records in `parallel-planner-state.json`; no migration.
- Logging/telemetry updates (if any): none beyond the deny text and helper lines.
- Compatibility notes (CLI flags, config schemas, versioning): new launcher `Invoke-AgentWorktreeUnlock.ps1 -WorktreePath <abs> [-RepositoryRoot <abs>]`; no schema file is authored.

## Verified here and not verified here

This section states the boundary for defect D.

- **Verified on this Debian host:** the arguments that the cleanup script passes to git (the bats stub's argv log), the command form in the skill and agent texts, and the gate decisions for the `-c core.longpaths=true` form.
- **Not verified:** that a worktree with over-long paths is actually removed on Windows. No acceptance criterion claims it. One Windows observation is listed as a non-blocking validation.

The option makes git's own removal use long paths. It adds no forced removal and no separate recursive delete.

## Test Strategy

All Pester suites follow the seam-and-mock pattern of the existing planner suites: pure files take in-memory facts; adapters mock `Get-PlannerWorktreeCheckpointText`, `Invoke-PlannerWorktreeGitExe`, `Get-StandaloneWorktreeCheckpointText`, `Invoke-StandaloneWorktreeGitExe`, and `Resolve-StandaloneWorktreeRunRecord`; the B module mocks `Invoke-AgentWorktreeLockGitExe`, `Test-AgentWorktreeProcessRunning`, and `Test-AgentWorktreeDirectoryPresent`. No test creates a file or reads `artifacts/`. Every suite that loads a gate also keeps the standalone checkpoint seam from reading a live root, as the existing suites do for the planner seam. The one exception is `enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1`, which must pass unchanged: its targets are synthetic paths that do not exist, so the seam returns nothing.

- Regression tests to add or update:
  - New: `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1`, `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`, `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1`, `tests/shell/test_cleanup_worktrees_longpaths.bats`, `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1`, `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`.
  - Updated by adding rows: `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1` (U6, `Label`, `BranchRef`), `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` (parallel records, forced commands).
  - Updated where a pinned fragment changes, with the reason recorded in the test:
    - `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`: its skill and agent rows require the fragments `git worktree unlock`, `git worktree remove`, and `cleanup-merged-worktrees`, which the new text replaces with the helper name and the `-c core.longpaths=true` form.
    - `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py`: only if a pinned fragment of the paragraph must change.
  - Relied on unchanged: `tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1` (pins tokens in the epic-plan section, the `**Worktree removal gate.**` paragraph, the rule, and both gate descriptions), `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1` (epic rows, called without command text), and `tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1` (gate-file line bound).
- Unit tests for the fixed behavior and boundaries: per the Acceptance Criteria, each criterion names its suite.
- Edge cases and negative scenarios:
  - Records: detached record without `path`; detached record with an unsafe `path`; invalid `item_branch`; two planner checkpoints naming one target (`AMBIGUOUS`); a non-terminal parallel item naming the path or branch (U6); a `withdrawn` item (not U6).
  - Command text: `--force`, `-f`, `--force --force`, and a force flag before and after the path; a second operand; a command chained with `;`, `&&`, `|`, or a line break; a trailing newline; `-c core.longpaths=false` and `-c` with another key; an environment prefix; quoted paths with spaces; a quoted path that starts with `-`; an unquoted path with a backslash; a missing and a blank command text.
  - Standalone: `pr_merge.target_branch` other than `main`; a squash merge (`HEAD_AFTER_MERGE`); a removal issued from inside the target (`IN_USE`).
  - Lock reason: both accepted forms; extra text; a trailing newline; a bare `locked` line; a pid of 0; a pid above `Int32.MaxValue`; a quoted reason; `start` without digits.
  - Lock liveness: a process query that fails with an error other than "no process with this id" (counts as running); a running pid whose start time differs (`PID_ALIVE`); a missing worktree directory (`NOT_LOCAL`), including when the pid does not exist.
- Error handling and logging verification: every refusal code row above has one Pester row asserting the exact code and sentence; dependency-load failure rows assert fail-closed.
- Coverage impact and targets: at least 85% line coverage for each new PowerShell production file; no coverage regression on changed lines of the shared planner file, the planner adapter, and the two gate files.
- Baselines: the Pester and pytest Phase 0 baselines are read from CI merge-base evidence with the `baseline` command of `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`. One local run of a suite is made only when that command reports `local-fallback` for it. bats keeps a local baseline run.
- Toolchain commands to run: PowerShell format (`mcp__drm-harness__run_poshqc_format`), analyze (`mcp__drm-harness__run_poshqc_analyze`), and Pester through the route that the `test-execution-policy` skill names for gate evidence; bats and shellcheck for the edited shell library; Python format, lint, type check, and pytest for the edited and new Python contract tests; `scripts/harness-generation/Invoke-HarnessGeneration.ps1` and its `-Check` mode; the push-down and pack-manifest contract tests listed in `## Contract Tests That Pin Mirrored Files` of the environment brief.
- Fail-before: the A, C, and D rows fail on the current tree (the gates deny the recorded and standalone targets; the bats argv lacks `-c core.longpaths=true`), recorded under `evidence/regression-testing/`. B has no current helper, so its fail-before is an absence-of-helper exception dossier under `evidence/regression-testing/`.
- Observed: the runtime lock-reason format, on a Debian host on 2027-01-01 with Claude Code 2.1.358 (see Repro & Evidence).
- Manual validation steps (non-blocking; not pass/fail criteria): one Windows observation that `git -c core.longpaths=true worktree remove <path>` removes a worktree with paths above 260 characters; one Linux observation that Git accepts `-c core.longpaths=true worktree remove`; one observation that the live hook chain admits `git worktree unlock`. Each is recorded under `evidence/other/` as a non-blocking validation, or as a non-blocking deviation when it cannot be performed in the run.


## Acceptance Criteria

### A. Parallel planning worktrees
- [x] `Get-ParallelPlannerWorktreeCandidateRecord` emits a candidate for a named record and for a detached record (`branch: null`, safe `path`), and emits nothing for a detached record without `path`, a detached record with an unsafe `path`, a non-object entry, and an entry whose `branch` is neither a non-empty string nor `null`; verified by `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1`.
- [x] `Test-ParallelPlannerWorktreeItemBranch` accepts and rejects exactly per the rule in `#### Functions/classes/CLI commands impacted` (pattern, `..`, `//`, `@{`, trailing `/`, `.`, `.lock`), and a matched parallel record with an invalid `item_branch` refuses `PLANNER_WORKTREE_NOT_ELIGIBLE`; verified by `hook-planner-worktree-removal-parallel.Tests.ps1` and `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [x] `Get-PlannerWorktreeRemovalDecision` refuses `IN_USE` with the U6 detail when `U6` is true and U1 to U5 are false, evaluates U6 after U5, and, with no `Label` or `BranchRef` fact, returns every outcome, code, and detail byte-identical to the current tree for the existing epic rows; verified by `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1`.
- [x] `Get-PlannerWorktreeParallelItemFact` returns true for an `items[]` record with a non-terminal `merge_status` (absent included) whose `worktree_path` matches the target or whose `branch_name` equals a named record's branch, and false for `merge_status` `merged` or `worktree_removed`, `state` `withdrawn`, a `route_id` other than `parallel`, and unparseable text; verified by `hook-planner-worktree-removal-parallel.Tests.ps1`.
- [x] The planner adapter allows the removal, by a plain command, of a clean, pushed, eligible named parallel record (via `refs/remotes/origin/<item_branch>` and via `refs/remotes/origin/<branch>`) and of a clean detached record whose HEAD is an ancestor of `refs/remotes/origin/<item_branch>` or `refs/remotes/origin/main`, and refuses `NOT_PUSHED` with detail naming `detached worktree '<path>'` when neither ancestry check exits 0; verified by `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [x] The planner adapter returns `NoRecord` and starts no git process when neither planner checkpoint holds a candidate, and refuses `AMBIGUOUS` when an epic record and a parallel record both name the target; verified by `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [x] Both Claude gates allow the removal of a recorded parallel planning worktree (named and detached) and deny an unrecorded one; verified by new rows in `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1`, whose allow rows fail on the current tree.
- [x] `.claude/skills/parallel-plan/SKILL.md` and `.claude/agents/parallel-planner.md` state the recording duty with the record fields of `#### Data flow and validation changes`, and keep the statement that the planner runs no `git worktree add`; verified by `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1` and by `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py` passing.
- [x] `### Run Closing` substep 4 in `.claude/skills/parallel-orchestrate/SKILL.md` and the matching text in `.claude/agents/parallel-orchestrator.md` iterate `planner_worktrees[]`, call the B helper, remove each with `git -c core.longpaths=true worktree remove <path>`, record each refusal as a deferral, and contain neither `--apply` nor "Add no hook allow"; verified by `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` and `worktree-cleanup-skill-text-contract.Tests.ps1`.
- [x] The `.DESCRIPTION` of `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` and the `**Worktree removal gate.**` paragraph of `.claude/skills/parallel-orchestrate/SKILL.md` no longer state that no parallel-planner checkpoint is read, and name `artifacts/orchestration/parallel-planner-state.json` as a source; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`, with `tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1` passing unchanged.
- [x] `scripts/dev_tools/validate_parallel_planner_state.py` returns the same error list for a planner checkpoint with and without a `planner_worktrees` key (named and detached records); verified by `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`.

### B. Agent lock release
- [x] `ConvertFrom-AgentWorktreeLockReason` accepts `claude agent a1b2-c_3 (pid 4242)` and `claude agent agent-a1b2 (pid 4242 start 987654)`, and rejects an empty reason, a reason with leading or trailing text, a trailing newline, a different case (`Claude agent ...`), a pid of 0, a pid with a leading zero, a pid above `Int32.MaxValue`, a `start` without digits, and a quoted reason; verified by `tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1`.
- [x] `Test-AgentWorktreeProcessRunning` returns false only when the process query fails with the "no process with this id" error, and returns true for a found process and for any other error; verified by `AgentWorktreeLock.Tests.ps1`.
- [x] `Get-AgentWorktreeUnlockDecision` returns each code of the B result-code table for its condition and evaluates them in the stated order, including `NOT_LOCAL` before `PID_ALIVE`, and returns `PID_ALIVE` for a running pid whatever `start` value the reason carries; verified by `AgentWorktreeLock.Tests.ps1`.
- [x] `Invoke-AgentWorktreeUnlock` calls `git worktree unlock <path>` only for `UNLOCK`, never for `NOT_LOCKED`, `NOT_REGISTERED`, `FOREIGN_REASON`, `NOT_LOCAL`, `PID_ALIVE`, or a listing `GIT_FAILED`, never passes `--force`, and reports `GIT_FAILED` when the unlock call exits non-zero; verified by `AgentWorktreeLock.Tests.ps1` (mock invocation assertions on `Invoke-AgentWorktreeLockGitExe`).
- [x] `Invoke-AgentWorktreeUnlock.ps1` writes exactly one line matching the code table and exits 0, 1, or 2 per the table, including `AGENT_LOCK_NOT_LOCAL` for a missing worktree directory and `AGENT_LOCK_USAGE` for a missing, blank, or relative `-WorktreePath`; verified by `tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1`.
- [x] `### Run Closing` substep 1 (skill and agent), the new substep 4, the orchestrate post-merge step, and the removal step of `## Preparation Worktree Records` in `.claude/skills/epic-plan/SKILL.md` each instruct running `Invoke-AgentWorktreeUnlock.ps1` before removal and proceeding only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.
- [x] `.claude/settings.json` and every agent `tools` list and skill `allowed-tools` list are unchanged; verified by the branch diff recorded in the final QA evidence.

### C. Standalone removal
- [x] `Get-StandaloneWorktreeRemovalDecision` returns, for one row per step of the standalone decision-order table (step 2a included), the stated outcome and code, and returns `Pending` for each git fact before it is collected; verified by `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1`.
- [x] `Test-StandaloneWorktreeNotParallel` and `Test-StandaloneWorktreeObjectId` return the same result as `Test-EpicMergeGateGreenCiNotParallel` and `Test-EpicMergeGateGreenCiObjectId` over one shared case table; verified by a parity `Describe` block in `hook-standalone-worktree-removal.Tests.ps1`.
- [x] `Get-StandaloneWorktreeDenySuffix` returns `' Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.'` for `Refuse` and `''` for `Allow`, `NoRecord`, and `$null`; verified by `hook-standalone-worktree-removal.Tests.ps1`.
- [x] `Get-StandaloneWorktreeRemovalTargetDecision` starts no git process when the checkpoint is absent, unparseable, not standalone, or fails S3, or when the command is not plain, and treats a thrown or `$null` run-record resolution as `RUN_RECORDED`; verified by `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1`.
- [x] `Get-WorktreeRemovalRecordedBranchDecision` returns the planner decision when the planner allows, runs the standalone branch otherwise, passes the command text to both, and concatenates the planner suffix before the standalone suffix; verified by `enforce-worktree-removal-gate-standalone.Tests.ps1`.
- [x] Both Claude gates allow `git worktree remove <path>` for a merged standalone worktree that satisfies S1 to S7, and deny it with the `STANDALONE_WORKTREE_HEAD_AFTER_MERGE`, `STANDALONE_WORKTREE_MERGE_NOT_ON_MAIN`, `STANDALONE_WORKTREE_DIRTY`, `STANDALONE_WORKTREE_LOCKED`, and `STANDALONE_WORKTREE_RUN_RECORDED` suffixes for the matching failures; verified by `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1`, whose allow rows fail on the current tree.
- [x] In both gates the item and feature record branches, in their current order, come before the recorded-branch decision (planner then standalone), then manifest, then deny: a target authorized by an item or feature record never reaches the recorded-branch seams, and a target the recorded-branch decision allows never reaches `Test-CleanupWorktreeManifestAuthorizesRemoval`; verified by ordering rows (mock invocation counts) in both `*.Standalone.Tests.ps1` suites.
- [x] `## Step S9 — CI Green Gate` of `.claude/skills/orchestrate/SKILL.md` contains the post-merge removal step as numbered step 8, directly after step 7 and before the paragraph beginning "CI-dependent acceptance criteria:". The step states that a delegated orchestrator reports the path and does not remove the worktree, that the main session removes it after the agent has returned or as its own last action, that the removal is never issued from inside the worktree, that a deferral names the code, and that what DONE requires is unchanged; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.
- [x] The text of `## Step S9 — CI Green Gate` from "CI-dependent acceptance criteria:" through the DONE sentence is byte-identical to the current tree; verified by the branch diff of `.claude/skills/orchestrate/SKILL.md` recorded in the final QA evidence.

### Plain removal command
- [x] `Test-PlainWorktreeRemovalCommand` returns true for `git worktree remove <arg>` with each of the three `<arg>` forms, and with `-C <arg>` and `-c core.longpaths=true` alone and together in either order; and returns false for a force flag in any spelling or position, a second operand, a chained or multi-line command, leading or trailing text, a trailing line break, `-c` with another value, an `<arg>` that starts with `-` quoted or unquoted, each excluded character of each `<arg>` form, and missing or blank text; verified by `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1`.
- [x] For a matched parallel planner record, a command that is not plain (or is missing) refuses `PLANNER_WORKTREE_COMMAND_NOT_PLAIN` after the `AMBIGUOUS` check and before the `item_branch` check, with no in-use checkpoint read and no git call on the target; for an epic planner record, the outcome is the same with and without command text; verified by `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [x] Both Claude gates deny `git worktree remove --force <path>` and `git worktree remove -f <path>` for a parallel planning worktree and for a standalone worktree that the plain command would remove, with `PLANNER_WORKTREE_COMMAND_NOT_PLAIN` and `STANDALONE_WORKTREE_COMMAND_NOT_PLAIN` respectively; verified by rows in both `*.PlannerWorktree.Tests.ps1` and both `*.Standalone.Tests.ps1` suites.

### D. Long paths
- [x] `remove_worktree_safe` and `cleanup_consolidation_on_abort`, and `remove_detached_worktree` through `remove_worktree_safe`, invoke git with `-c core.longpaths=true worktree remove <path>` and without `--force`, asserted on the `CLEANUP_WT_GIT_BIN` stub argv log; verified by `tests/shell/test_cleanup_worktrees_longpaths.bats`, which fails on the current tree, and by the existing `tests/shell/test_cleanup_worktrees_*.bats` suites passing.
- [x] Each Claude gate returns the same decision and the same deny text for `git -c core.longpaths=true worktree remove <path>` and `git -C <root> -c core.longpaths=true worktree remove <path>` as for `git worktree remove <path>`, over a parallel-item allow row, an epic-feature allow row, an epic planner allow row, a parallel planner allow row, a standalone allow row, and an unrecorded deny row, and `Test-PlainWorktreeRemovalCommand` returns true for each of those command forms; verified by `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1`.
- [x] `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/epic-plan/SKILL.md`, and `.claude/skills/cleanup-merged-worktrees/SKILL.md` contain no instruction of the form `` `git worktree remove <path>` `` and each removal step in them uses `git -c core.longpaths=true worktree remove <path>`; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.

### Deny-text byte identity
- [x] For a target that no planner record names and that has no per-feature checkpoint, and for a target whose per-feature checkpoint is an epic child or parallel child, the final deny text of each Claude gate is byte-identical to the text on the current tree; verified by `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1` passing unchanged and by byte-identity rows in both `*.Standalone.Tests.ps1` suites.
- [x] Every existing removal-gate suite (`tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate*.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate*.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1`) and every existing Codex planner suite (`tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1`) passes without a change to an existing assertion.

### Mirror and bundle parity
- [x] `.claude/hooks/hook-planner-worktree-removal.ps1` is byte-identical to `.codex/hooks/hook-planner-worktree-removal.ps1` and to both bundle copies (and the same holds for any shared pure sibling split out of it); verified by `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`.
- [x] Every new or edited file under `.claude/hooks/`, `.claude/lib/worktree-lock/`, `.claude/skills/`, and `.claude/agents/` has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/`, and each new file has an entry in `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`; verified by the push-down contract, pack-manifest completeness, and dependency-closure tests listed in `## Contract Tests That Pin Mirrored Files` of the environment brief, and by `tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1`.
- [x] The new hook files use the guarded dot-source pattern and invoke no Python; verified by `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` and `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`.
- [x] `.claude/rules/parallel-orchestration.md` and every generated target of `scripts/harness-generation/sources/rules/parallel-orchestration.md` are regenerated by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, state that both gates read `planner_worktrees[]` from `artifacts/orchestration/parallel-planner-state.json` and carry the standalone branch, and `-Check` reports no drift (including the generated `.claude/skills/epic-plan/SKILL.md`); verified by `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.

### Coverage, file size, and toolchain
- [x] Each new PowerShell production file (`hook-planner-worktree-removal-parallel.ps1`, `hook-standalone-worktree-removal.ps1`, `enforce-worktree-removal-gate-standalone.ps1`, `AgentWorktreeLock.psm1`, `Invoke-AgentWorktreeUnlock.ps1`, and any shared pure sibling split from `hook-planner-worktree-removal.ps1`) reaches at least 85% line coverage in the Pester coverage report, and changed lines of the edited PowerShell files show no coverage regression; recorded under `evidence/qa-gates/`.
- [x] Each code, test, and script file this item creates or edits stays below 700 logical lines, and the edits to `enforce-parallel-worktree-removal-gate.ps1` and `enforce-epic-worktree-removal-gate.ps1` are limited to the `CommandText` pass-through, the one call replacement, and the `.DESCRIPTION` correction; verified by the repository file-size check, by `tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1` passing unchanged, and by the branch diff recorded in the final QA evidence.
- [x] Fail-before evidence for A, C, and D and the B absence-of-helper exception dossier are recorded under `evidence/regression-testing/`.
- [x] The full toolchain passes in one clean pass: PoshQC format, PoshQC analyze, Pester, shellcheck and bats for the edited shell library, the Python format, lint, type-check, and test stages for the touched Python tests, the architecture and contract checks, and `Invoke-HarnessGeneration.ps1 -Check`; recorded under `evidence/qa-gates/`.

## Risks & Mitigations
- Technical or operational risks:
  - **R1, review classifies the new allow branches as security relaxations.** Each branch is positive and record-based, allow-side only, limited to a plain removal command, bounded by clean, pushed or merged, and in-use checks, and disclosed as a policy-level control (I9). The issue #1270 item 8(b) reasons are answered in section 2 of the research.
  - **R2, deny-text drift.** The Diagnostics suite pins final deny text; suffixes are empty for unmatched targets (I3), and the gate edits are a parameter pass-through and one call replacement.
  - **R3, file-size overflow.** New logic goes in new siblings. Each file stays below 700 logical lines. The gate files and the shared pure file have suite-pinned 500-line bounds: gate edits are made within existing lines, and the shared pure file splits if it would exceed its bound.
  - **R4, mirror drift.** Four byte-identical copies of the shared pure file and bundle copies of every new file; one mirror-sync task per phase and the contract tests above.
  - **R5, test isolation.** Suites dot-sourcing gate files can leak script-scope functions; use the existing seam and mock pattern, restore environment and location, and run `Invoke-PoshQCLeakScan`.
  - **R6, CI-only differences.** The Linux hook-suite job is case-sensitive with no drive letters; path fixtures use POSIX roots or `Join-Path`, and Windows-root rows are pure-string comparisons.
  - **R7, unverifiable live behavior.** Windows long-path removal and the hook chain's admission of `git worktree unlock` are recorded as non-blocking validations under `evidence/other/`. The runtime lock-reason format was observed on one version and can change; an unknown format refuses.
  - **R8, U6 blocking an epic planner removal.** U6 applies to epic records as well; it fires only when a live parallel checkpoint names the same path or branch on an unfinished item, which is the in-use case it exists to refuse.
  - **R9, a live lock read as finished across pid namespaces.** Disclosed in `#### Error handling and logging updates`. The `NOT_LOCAL` check narrows it; the gate checks and git's own refusal of a dirty worktree remain.
  - **R10, a plain command refused for its quoting.** The plain-command rule is strict, so a valid but unmodelled spelling is refused. The refusal is safe, names the code, and the command can be reissued in the documented form.
- Mitigations and rollbacks: revert restores the current deny behavior (allow-side only change); recorded planner checkpoints are ignored by the reverted gates.

## Rollout & Follow-up
- Release/rollout steps: merge through the orchestrated large path; the bundle copies reach destinations through the next push-down.
- Post-fix monitoring or clean-up tasks: perform the non-blocking Windows and runtime observations in a later run; file follow-ups for D2, the long-path option in `.claude/lib/bash/abandon-parallel-item.sh` with its fixtures and Python reference, the Codex standalone branch and `.agents/skills/` text, and Python and TypeScript validation of parallel `planner_worktrees[]`.
- Links: issue https://github.com/drmoisan/drm-harness/issues/1298; related #1296, #1161, #1270 item 8(b), #997, #1002.
