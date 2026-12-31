# 2026-12-10-worktree-cleanup-requires-owner-commands (Spec)

- **Issue:** #1298
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30
- **Status:** Ready for planning
- **Version:** 0.2
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)
- **Research of record:** `.dev/active/1298-worktree-cleanup-requires-owner-commands/research/2026-12-31T01-24-worktree-lifecycle-cleanup-research.md` (VERDICT: DEFECT PRESENT)
- **Environment brief:** `.claude/skills/execution-environment/SKILL.md` (tool routes, hook execution context, command-text restrictions, and the contract tests that pin mirrored files; cited, not restated)

## Context
After a parallel run and a standalone feature run had both merged, four separate defects left worktrees behind. The owner removed each one by hand, with `git worktree remove --force --force` or a long-path delete, because the removal hooks and run rules block every agent path. No run can finish its cleanup unattended.

- **A.** Worktrees created during planning are never registered for cleanup.
- **B.** Agent worktree locks outlive the agent.
- **C.** Standalone feature runs have no authorized worktree-removal path.
- **D.** Worktrees cannot be deleted on Windows because of path length.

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
2. **Defect B:** let an agent-isolated worktree finish its agent, then run `git worktree remove <path>` without force.
3. **Defect C:** merge the pull request of a standalone feature run, then remove its sibling worktree with `git worktree remove <path>`.
4. **Defect D:** on Windows, remove a worktree whose paths exceed 260 characters. Examples:
   - an item worktree under `.claude/worktrees/agent-<id>/`;
   - a sibling worktree with an untracked `artifacts/drm-copilot-harness/.dev/archive/<long feature slug>/evidence/...` tree.

Expected:
- **A.** Every worktree a planner or orchestrator creates is recorded when it is created, so run closing can remove it under the run's authorization.
- **B.** A worktree whose locking agent has finished can be removed without force.
- **C.** A standalone run can remove its own worktree once its checkpoint records that the PR merged and the merge commit is an ancestor of `origin/main`.
- **D.** Worktree removal succeeds on Windows.

Actual:
- **A.** Neither planning worktree appears in any item record of the run manifest or the parallel checkpoint. At run closing the worktree-removal hook denied the two planning worktrees, because no checkpoint links them to the run.
- **B.** Agent-isolated worktrees are locked with the reason `claude agent <agent-id> (pid <n>)`, and the lock remains after the agent finishes. `git worktree remove` then needs `--force --force`, which the run rules forbid, so cleanup stalls.
- **C.** The removal gate accepts authorization only from an epic or parallel checkpoint, so `git worktree remove` was blocked.
- **D.** `git worktree remove` failed with `error: failed to delete '<worktree>': Filename too long`. Git unregistered both worktrees but left their folders on disk.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `error: failed to delete '<worktree>': Filename too long`
- Snippet: lock reason `claude agent <agent-id> (pid <n>)`


## Scope & Non-Goals
- In scope (one item, four parts, per section 9 of the research of record):
  - **A. Parallel planning worktrees.** Extend the issue #1161 planner allow branch of the Claude removal gates so it also reads `planner_worktrees[]` from `artifacts/orchestration/parallel-planner-state.json`, supports detached-HEAD records, accepts an optional `item_branch` field, and adds in-use condition U6. The parallel planner records each preparation and re-plan child worktree. `### Run Closing` removes the recorded planning worktrees without the repository-wide `cleanup-worktrees.sh --apply`.
  - **B. Agent lock release.** A PowerShell helper under `.claude/lib/worktree-lock/` that unlocks a worktree only when its lock reason fully matches the agent pattern and the named pid is not running, with coded refusals. Every removal step named in this spec calls it before a plain removal.
  - **C. Standalone removal.** A standalone allow branch for both Claude removal gates (new pure file and new adapter) with conditions S1 to S7, and a post-merge removal step in `.claude/skills/orchestrate/SKILL.md`.
  - **D. Long paths.** `git -c core.longpaths=true worktree remove` in the cleanup scripts and in every skill and agent removal step named in this spec, with gate rows proving the `-c` form is decided identically to the plain form.
- Out of scope / non-goals (deferred, with reasons):
  - **D2, a long-path delete helper for an existing orphan directory.** It is a destructive recursive delete that needs its own safety predicate, its live behavior cannot be unit-tested without real files, and D removes the cause for new removals. Existing orphan directories stay reported as `ORPHAN_DIR` by `scan_orphan_dirs`.
  - **The Codex standalone branch and `.agents/skills/orchestrate/SKILL.md` text.** Codex has no parallel removal gate, the same divergence recorded in the issue #1270 item 8(b) deferral. A separate follow-up.
  - **Python and TypeScript validation of `planner_worktrees[]` in the parallel planner checkpoint.** The key is tolerated by the planner validators, and the gate re-validates each record. Validator parity is a follow-up.
  - Releasing the lock when an agent finishes. That is Claude Code runtime behavior outside this repository; the B helper covers the residual.
  - Shorter worktree roots and archive folder names (runtime-chosen paths).
  - Any `--force` removal path, any `git config core.longpaths` write, and any change to `.claude/settings.json`, permissions, or `CLAUDE.md`.
- Explicitly excluded systems, integrations, or datasets:
  - `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md` (frozen surfaces pinned by `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`).
  - `.codex/hooks/enforce-epic-worktree-removal-gate.ps1` and `.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1` (behavior unchanged; only the byte-identical shared pure file changes beneath them).
  - The `cleanup-worktrees.sh` apply-mode unlock behavior (`BLOCKED-LOCKED` stays a report row; the script does not call the B helper).
  - The four copies of the environment brief (research section 6: no brief fact changes).

## Root Cause Analysis
- **A.** The planner allow branch (`Get-PlannerWorktreeRemovalTargetDecision` in `.claude/hooks/enforce-worktree-removal-gate-planner.ps1`) reads only `artifacts/orchestration/epic-planner-state.json`, and `Get-PlannerWorktreeCandidateRecord` in `.claude/hooks/hook-planner-worktree-removal.ps1` admits only records with a non-empty string `branch`, so a detached-HEAD worktree can never be a candidate. The parallel planner records no worktree at all (`**No planner worktrees.**` in `## Artifact Home` of `.claude/skills/parallel-plan/SKILL.md`), and `### Run Closing` substep 4 of `.claude/skills/parallel-orchestrate/SKILL.md` depends on the repository-wide `cleanup-worktrees.sh --apply`, which it skips whenever any delete-eligible row is not this run's worktree.
- **B.** The lock reason `claude agent <agent-id> (pid <n>)` is written by the Claude Code runtime and no repository file parses it. The only documented unlock is `### Run Closing` substep 1 ("only when the lock reason names the item's own agent"), with no liveness check; the orchestrate skill, the parallel-plan skill, and the epic-plan preparation removal step have no unlock rule. The U3 in-use condition of the planner branch refuses any locked worktree.
- **C.** Both Claude gates (`.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `.claude/hooks/enforce-epic-worktree-removal-gate.ps1`) authorize only from parallel `items[]`, epic `features[]`, epic planner records, or the cleanup manifest. None reads the per-feature `artifacts/orchestration/orchestrator-state.json`, and S9 step 7 of `.claude/skills/orchestrate/SKILL.md` has no step that removes the run's worktree after `pr_merge` is recorded.
- **D.** No production file passes `core.longpaths`. `remove_worktree_safe` and `cleanup_consolidation_on_abort` in `cleanup_worktrees_actions_lib.sh` and `remove_detached_worktree` in `cleanup_worktrees_detached_lib.sh` call `cleanup_wt_git worktree remove "$path"`, and every skill removal step instructs a plain `git worktree remove <path>`. Git for Windows disables long-path support for builtins by default.
- Related: #1296 (records-only changes blocked by gates), the same class of defect.


## Proposed Fix

### Design summary (what changes where):

1. **A, pure decision (shared file).** `.claude/hooks/hook-planner-worktree-removal.ps1` gains in-use condition U6, an optional `Label` fact for refusal details, and an optional `BranchRef` fact for the branch-ancestor ref. The file stays byte-identical in its four copies (`.claude/hooks/`, `.codex/hooks/`, and both bundles) and at or below 500 lines. If the additions would take it above 500 lines, the new helpers move to a new pure sibling that is also byte-identical in the same four locations and dot-sourced by both adapters.
2. **A, parallel record parsing (new Claude-only pure file).** `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` holds `Get-ParallelPlannerWorktreeCandidateRecord`, `Test-ParallelPlannerWorktreeItemBranch`, and `Get-PlannerWorktreeParallelItemFact` (U6 facts). Dot-sourced by the Claude planner adapter only.
3. **A, adapter.** `Get-PlannerWorktreeRemovalTargetDecision` in `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` reads candidates from both planner checkpoints, matches detached records by path, and collects U6.
4. **C, standalone branch (new files).** Pure `.claude/hooks/hook-standalone-worktree-removal.ps1` and adapter `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1`. The adapter also defines `Get-WorktreeRemovalRecordedBranchDecision`, which runs the planner branch and then the standalone branch and returns one combined outcome and suffix.
5. **C, gate wiring (net zero lines).** Both Claude gate files are at the 500-line guidance tier, so the wiring adds no line: the guarded dot-source of `enforce-worktree-removal-gate-standalone.ps1` is placed in `enforce-worktree-removal-gate-planner.ps1`, and the existing call line `$planner = Get-PlannerWorktreeRemovalTargetDecision ...` in each gate is replaced by `$planner = Get-WorktreeRemovalRecordedBranchDecision ...` with the same parameters. The existing `if ($planner.Outcome -eq 'Allow') { return $null }` line and the `+ $planner.Suffix` term of the final deny are unchanged.
6. **B, unlock helper (new files).** `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` and the thin launcher `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1`.
7. **D, cleanup scripts.** The `cleanup_wt_git worktree remove "$path"` calls in `remove_worktree_safe`, `cleanup_consolidation_on_abort`, and `remove_detached_worktree` become `cleanup_wt_git -c core.longpaths=true worktree remove "$path"`.
8. **Text.** Parallel-plan skill and agent (recording), parallel-orchestrate skill and agent (`### Run Closing` substeps 1 and 4), orchestrate skill (post-merge removal step), epic-plan skill (`## Preparation Worktree Records` removal step: B helper and D form), cleanup-merged-worktrees skill (D form), and the generated `parallel-orchestration` rule (through its source).

### Boundaries and invariants to preserve:

- **I1, allow-side only.** Every new path is an allow condition. No existing allow condition is removed or reordered, and no existing deny becomes an allow except through the new conditions stated here.
- **I2, branch order in both Claude gates.** Parallel item record, epic feature record, recorded-branch decision (epic planner and parallel planner records in one candidate set, then the standalone branch), cleanup manifest, final deny. An `Ambiguous` or `Rejected` run-target resolution still denies before any allow, as today.
- **I3, byte-identical deny for unmatched targets.** For a target that no planner record names and that holds no per-feature checkpoint (or holds one that the standalone branch classifies as not standalone), the final deny text of each gate is byte-identical to the text on the current tree. The only additions are one ` Planner worktree: PLANNER_WORKTREE_<CODE>: <detail>.` sentence when a planner record names the target and is refused, and one ` Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.` sentence when the standalone branch refuses a standalone checkpoint, in that order.
- **I4, epic planner behavior unchanged.** For an epic-planner record, every outcome, code, and detail string of the planner branch is byte-identical to the current tree. U6 can add a refusal only when a live parallel-orchestrator checkpoint names the same path or branch.
- **I5, Codex unchanged.** The Codex adapter keeps reading the epic planner checkpoint only and never sets `U6`, `Label`, or `BranchRef`, so Codex decisions are unchanged.
- **I6, no force.** No removal step, helper, or script introduced or edited by this change passes `--force` or `-f` to `git worktree remove`, and the B helper never passes `--force` to any git command.
- **I7, no network.** No gate branch added here starts `gh`. Merge proof is local (`git merge-base --is-ancestor`), and a stale or absent `refs/remotes/origin/main` fails closed toward deny.
- **I8, pure files have no I/O.** `hook-planner-worktree-removal.ps1`, `hook-planner-worktree-removal-parallel.ps1`, and `hook-standalone-worktree-removal.ps1` hold only function definitions; they read no file, start no process, and change no session state.
- **I9, policy-level control.** Each new branch is a policy-level control, not a security control: a writer in the same session can author a record, and the git checks bound what a record can authorize. This disclosure appears in the `.SYNOPSIS`/`.DESCRIPTION` of each new file and in the regenerated rule text.

### Dependencies or blocked work:

- No external dependency. All changes are repository files; no settings, permissions, or `CLAUDE.md` change.
- Hook behavior on the branch is not exercised by isolated subagents until merge (`## Hook Execution Context` of the environment brief). Acceptance rests on Pester and bats suites, not a live run.
- Live confirmations that cannot be unit tested are recorded as non-blocking validations (see Test Strategy, manual validation).

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

| Part | File | Change | Mirrors |
|---|---|---|---|
| A | `.claude/hooks/hook-planner-worktree-removal.ps1` | U6 entry, `Label`, `BranchRef` | `.codex/hooks/hook-planner-worktree-removal.ps1`; `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`; `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/` (all byte-identical) |
| A | `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` (new) | parallel candidate parsing, `item_branch` check, U6 facts | Claude bundle; `core.json` entry |
| A | `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | read both planner checkpoints; detached matching; U6; guarded dot-sources of the two new files | Claude bundle |
| C | `.claude/hooks/hook-standalone-worktree-removal.ps1` (new) | S1 to S7 pure decision and suffix | Claude bundle; `core.json` entry |
| C | `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (new) | standalone adapter, seams, combined recorded-branch decision | Claude bundle; `core.json` entry |
| C | `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` | replace the planner call line only (net zero lines) | Claude bundle |
| B | `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (new), `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (new) | unlock helper | Claude bundle; `core.json` entries |
| D | `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh`, `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_detached_lib.sh` | `-c core.longpaths=true` | Claude bundle skill copies |
| A, B, D | `.claude/skills/parallel-plan/SKILL.md`, `.claude/agents/parallel-planner.md` | recording of planning worktrees | Claude bundle copies |
| A, B, D | `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md` | `### Run Closing` substeps 1 and 4 | Claude bundle copies |
| B, C, D | `.claude/skills/orchestrate/SKILL.md` | post-merge removal step | Claude bundle copy |
| B, D | `.claude/skills/epic-plan/SKILL.md` | `## Preparation Worktree Records` removal step | Claude bundle copy; generated `.agents/skills/epic-plan/SKILL.md` and `.agents/skills/epic-plan/references/standard.md` and their Codex bundle copies when the generator maps the edited text (through `scripts/harness-generation/sources/skills/epic-plan.substitutions.json`) |
| D | `.claude/skills/cleanup-merged-worktrees/SKILL.md` | D form in removal instructions | Claude bundle copy |
| A, B, C | `scripts/harness-generation/sources/rules/parallel-orchestration.md` | replace "neither gate reads `artifacts/orchestration/parallel-planner-state.json`" with the new branch description | regenerated `.claude/rules/parallel-orchestration.md` and every generated target and bundle copy of that rule |
| all | `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | entries for each new file | n/a |

#### Functions/classes/CLI commands impacted:

**A, shared pure file `hook-planner-worktree-removal.ps1`:**
- `Get-PlannerWorktreeRemovalDecision`: the in-use map gains `U6 = "U6 a live parallel-orchestrator checkpoint records the worktree of <label> on an unfinished item"`, evaluated after U5, refusing with code `IN_USE`. Every detail string that today embeds `branch '<Branch>'` uses `<label>`, where `<label>` is `$Facts.Label` when it is a non-empty string and `branch '<Branch>'` otherwise. With no `Label` fact, every detail string is byte-identical to the current tree.
- `Get-PlannerWorktreeGitFactArgument`: for `BranchAncestor`, the ref is `refs/remotes/origin/<BranchRef>` when `$Facts.BranchRef` is a non-empty string, and `refs/remotes/origin/<Branch>` otherwise.
- No other function in the shared file changes behavior.

**A, new pure file `hook-planner-worktree-removal-parallel.ps1`:**
- `Test-ParallelPlannerWorktreeItemBranch -Value`: true only for a string that fully matches `^[A-Za-z0-9][A-Za-z0-9._/-]*$` (case-sensitive), contains no `..`, no `//`, and no `@{`, and does not end with `/`, `.`, or `.lock`.
- `Get-ParallelPlannerWorktreeCandidateRecord -Text`: parses parallel-planner checkpoint text tolerantly (through `ConvertFrom-PlannerWorktreeJson`) and emits one candidate per `planner_worktrees[]` entry that is an object and is either (a) a named record, `branch` a non-empty string, or (b) a detached record, `branch` JSON `null` and `path` satisfying `Test-PlannerWorktreeRelativePathSafe`. Every other entry is inert. Candidate shape: `Branch` (string, or `$null` for detached), `Record`, `Detached` (bool), `IntegrationBranch` (the record's `item_branch` when present and valid, else `''`), `ItemBranchValid` (false only when `item_branch` is present and fails `Test-ParallelPlannerWorktreeItemBranch`), `Source` = `parallel`.
- `Get-PlannerWorktreeParallelItemFact -Checkpoint -Branch -TargetPath -BaseRoot`: U6 for one parsed parallel-orchestrator checkpoint. True only when the checkpoint is an object whose `route_id` is exactly `parallel` and whose `items[]` contains an object with `merge_status` absent or not in `{merged, worktree_removed}`, `state` not exactly `withdrawn`, and either `worktree_path` matching the target through `Test-WorktreeRunRecordedPathMatchesTarget` with `-BaseRoot` (main checkout root and the checkpoint's root) or, for a named record only, `branch_name` ordinally equal to the record's `branch`. An unparseable checkpoint, a non-object root, or another `route_id` contributes `false` (the U5 precedent).

**A, adapter `enforce-worktree-removal-gate-planner.ps1`:**
- `Get-PlannerWorktreeRemovalTargetDecision` builds one candidate set from `artifacts/orchestration/epic-planner-state.json` (existing parser) and `artifacts/orchestration/parallel-planner-state.json` (new parser) beneath every live root, and returns `NoRecord` before any git call when the set is empty.
- Matching: a named candidate (epic or parallel) matches as today (branch checked out at the target, optional path agrees). A detached candidate matches when the target equals the join of the main checkout root and `path` (through `Test-WorktreeRunRecordedPathMatchesTarget` with `-BaseRoot` the main root) and the porcelain stanza at the target has no `branch` line. `BranchRootCount` for a detached match is the number of stanzas whose root equals the target. `MatchCount` counts matches across both checkpoints and every live root; more than one yields `AMBIGUOUS`.
- Facts for a matched parallel candidate: `Branch` = the record's branch (detached: `''`); `Label` = `detached worktree '<record path>'` for detached, unset for named; `IntegrationBranch` = the candidate `IntegrationBranch`; `BranchRef` = `main` for detached, unset for named. A parallel candidate whose `ItemBranchValid` is false refuses `NOT_ELIGIBLE` with detail `<label> has an invalid item_branch`. Eligibility (`purpose` exactly `preparation`, `preparation_status` exactly `prepared` or `fanned_in`) is unchanged.
- U6 is collected under the same guard as U4 and U5 (single match, single root, U1 to U3 false), from `artifacts/orchestration/parallel-orchestrator-state.json` beneath every live root. U6 is collected for epic and parallel candidates alike.
- Resulting pushed check order: for a named parallel record with `item_branch`, `refs/remotes/origin/<item_branch>` first (exit 0 allow, exit 1 fall through, other `GIT_FAILED`), then `refs/remotes/origin/<branch>` (exit 0 allow, exit 1 `NOT_PUSHED`, other `GIT_FAILED`); for a detached record, `refs/remotes/origin/<item_branch>` first when present, then `refs/remotes/origin/main`.

**C, new pure file `hook-standalone-worktree-removal.ps1`:**
- `ConvertFrom-StandaloneWorktreeCheckpointText -Text` returns a fact object: `Parsed` (object root), `NotParallel`, `PrNumber` (int or `$null`), `MergeCommitSha`, `TargetBranch`.
- `Test-StandaloneWorktreeNotParallel -Checkpoint`: the semantics of `Test-EpicMergeGateGreenCiNotParallel` (no `epic_mode` JSON `true`, no `parallel_mode` JSON `true`, no non-blank string `parallel_slug`).
- `Test-StandaloneWorktreeObjectId -Value`: the semantics of `Test-EpicMergeGateGreenCiObjectId` (a string of exactly 40 or 64 characters from `[0-9a-f]`).
- `Get-StandaloneWorktreeRemovalDecision -Facts`: returns the first applicable outcome in the order of `#### Data flow and validation changes` below; outcomes `Allow`, `Refuse` (with `Code`, `Detail`), `NoRecord`, or `Pending` (naming `Listing`, `RunRecord`, `Status`, `MergeAncestor`, or `HeadAncestor`).
- `Format-StandaloneWorktreeRefusalSentence -Code -Detail` returns `Standalone worktree: STANDALONE_WORKTREE_<Code>: <Detail>.`
- `Get-StandaloneWorktreeDenySuffix -Decision` returns `' '` plus that sentence for `Refuse` and `''` for every other outcome.

**C, new adapter `enforce-worktree-removal-gate-standalone.ps1`:**
- Seams: `Get-StandaloneWorktreeCheckpointText -Path` (file text or `$null`), `Invoke-StandaloneWorktreeGitExe -GitArgs` (returns `ExitCode`, `-1` when git cannot start, and `Output`), `Resolve-StandaloneWorktreeRunRecord -Kind -RecordField -Value -SessionRoot` (one call over `Resolve-WorktreeRunTargetByRecord`).
- `Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath -SessionRoot` returns `Outcome`, `Code`, `Detail`, `Suffix`.
- `Get-WorktreeRemovalRecordedBranchDecision -WorktreePath -SessionRoot`: runs `Get-PlannerWorktreeRemovalTargetDecision`; returns it when its outcome is `Allow`; otherwise runs `Get-StandaloneWorktreeRemovalTargetDecision`, returns `Allow` when it allows, and otherwise returns `Outcome` `Refuse` or `NoRecord` with `Suffix` = planner suffix followed by standalone suffix.

**B, `AgentWorktreeLock.psm1`:**
- Seams: `Invoke-AgentWorktreeLockGitExe -GitArgs` and `Test-AgentWorktreeProcessRunning -ProcessId` (true when `Get-Process -Id` finds the process; false when it reports no such process).
- `ConvertFrom-AgentWorktreeLockReason -Reason` returns `AgentId` and `ProcessId` when the reason fully matches `^claude agent [A-Za-z0-9_-]+ \(pid [1-9][0-9]*\)$` with case-sensitive matching (`-cmatch`) and the pid parses as an `Int32`; otherwise `$null`.
- `Get-AgentWorktreeLockStanza -PorcelainText -WorktreePath` returns `Found`, `Locked`, and `LockReason` (the text after `locked `, `''` for a bare `locked` line) for the stanza whose `worktree` root equals the target (separator-insensitive, ordinal for POSIX roots, ordinal-ignore-case for drive-letter and UNC roots).
- `Get-AgentWorktreeUnlockDecision -Facts` (pure) returns one result code from the table in `#### Error handling and logging updates`.
- `Invoke-AgentWorktreeUnlock -WorktreePath -RepositoryRoot` (`SupportsShouldProcess`) runs `git -C <RepositoryRoot> worktree list --porcelain`, decides, and only for `UNLOCK` runs `git -C <RepositoryRoot> worktree unlock <WorktreePath>`.
- Launcher `Invoke-AgentWorktreeUnlock.ps1 -WorktreePath <absolute> [-RepositoryRoot <absolute>]` (default `RepositoryRoot`: the current location) imports the module, writes the one result line to stdout, and exits with the result's exit code.

**D, shell:** `remove_worktree_safe` and `cleanup_consolidation_on_abort` (`cleanup_worktrees_actions_lib.sh`) and `remove_detached_worktree` (`cleanup_worktrees_detached_lib.sh`).

#### Data flow and validation changes:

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

**A, Run Closing substep 4 ("Planning worktrees").** After the merge of the run-document pull request is confirmed: for each `planner_worktrees[]` record in `artifacts/orchestration/parallel-planner-state.json`, resolve the absolute path from `git worktree list --porcelain` (named record: the stanza that has the branch checked out; detached record: the stanza at the main root joined with `path`); skip a record whose worktree is no longer registered; run the B helper; when it reports `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`, run `git -c core.longpaths=true worktree remove <path>` in its own Bash call; otherwise, or on a removal refusal, record a deferral naming the path and the code. Substep 4 no longer runs `cleanup-worktrees.sh` with `--apply`, and the sentence "Add no hook allow for scratch worktrees" is removed.

**B, Run Closing substep 1.** "run `git worktree unlock <path>` only when the lock reason names the item's own agent" is replaced by "run the B helper for the path"; removal proceeds only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`; every other result is a deferral naming the code. The removal command becomes `git -c core.longpaths=true worktree remove <path>`.

**C, standalone decision order (first applicable outcome wins):**

| Step | Condition | Outcome |
|---|---|---|
| 0 | `<target>/artifacts/orchestration/orchestrator-state.json` is absent | `NoRecord` (no suffix, no git call) |
| 1 | The text does not parse to a JSON object | `Refuse CHECKPOINT_INVALID` |
| 2 (S2) | `Test-StandaloneWorktreeNotParallel` is false | `NoRecord` (no suffix) |
| 3 (S3) | `pr_gate.pr_number` is not a JSON integer above 0 | `Refuse PR_NUMBER_INVALID` |
| 4 (S3) | `pr_merge` is not an object, `pr_merge.merge_commit_sha` fails `Test-StandaloneWorktreeObjectId`, or `pr_merge.target_branch` is not exactly `main` | `Refuse NOT_MERGED` |
| 5 | `git -C <session root> worktree list --porcelain` exits non-zero | `Refuse GIT_FAILED` |
| 6 (S1) | No non-bare stanza root equals the target | `Refuse NOT_REGISTERED` |
| 7 (S1) | The target is the main checkout, or equals or encloses the session root | `Refuse IN_USE` |
| 8 (S1) | The target stanza carries a `locked` line | `Refuse LOCKED` |
| 9 (S4) | Any of: `Resolve-StandaloneWorktreeRunRecord` for `-Kind epic -RecordField pr_number`, `-Kind parallel -RecordField pr_number` (value: the PR number), `-Kind epic -RecordField worktree_path`, or `-Kind parallel -RecordField worktree_path` (value: the target) returns a status other than `NoTarget`, returns `$null`, or throws | `Refuse RUN_RECORDED` |
| 10 (S5) | `git -C <target> status --porcelain=v1 --untracked-files=all` exits non-zero / prints any line | `Refuse GIT_FAILED` / `Refuse DIRTY` |
| 11 (S6) | `git -C <target> merge-base --is-ancestor <merge_commit_sha> refs/remotes/origin/main` exits 1 / other non-zero | `Refuse MERGE_NOT_ON_MAIN` / `Refuse GIT_FAILED` |
| 12 (S7) | `git -C <target> merge-base --is-ancestor HEAD <merge_commit_sha>` exits 0 / 1 / other | `Allow` / `Refuse HEAD_AFTER_MERGE` / `Refuse GIT_FAILED` |

Git runs only after steps 0 to 4 pass, and each git fact is collected only when the decision reports it as `Pending`. A squash-merged run fails S7 (HEAD is not an ancestor of the squash commit) and is refused; the orchestrate policy merges with `--merge`.

**C, orchestrate post-merge step.** A new step after S9 step 7 in `## Step S9 — CI Green Gate` of `.claude/skills/orchestrate/SKILL.md`, applicable only when step 7 recorded `pr_merge`: from the coordinating session (never from inside the run worktree), resolve the run worktree's absolute path from `git worktree list --porcelain`, run the B helper, and on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED` run `git -c core.longpaths=true worktree remove <path>` in its own Bash call. Agent memory is committed before the merge per `## Agent Memory Commit Points`; a commit after the merge makes the gate refuse with `STANDALONE_WORKTREE_HEAD_AFTER_MERGE`. Any helper refusal or gate refusal is recorded as a deferral in `completed_steps` naming the code, and the run still reports DONE. Because the checkpoint lives inside the removed worktree, the step is the last action of the run.

**D, command form.** Every removal instruction in the files named for D uses `git -c core.longpaths=true worktree remove <path>`. The gates already parse `-c <value>` as a git global option (`$script:CommandLineGlobalOptions` in `hook-command-invocation.ps1`), so the target is derived unchanged.

#### Error handling and logging updates:

**B helper result codes (one stdout line each):**

| Code | Line | Exit | Condition |
|---|---|---|---|
| `UNLOCK` | `AGENT_LOCK_UNLOCKED: <path>` | 0 | Locked, reason matches the pattern, pid not running, and `git worktree unlock` exited 0. |
| `NOT_LOCKED` | `AGENT_LOCK_NOT_LOCKED: <path>` | 0 | The stanza is found and carries no `locked` line. No git write. |
| `NOT_REGISTERED` | `AGENT_LOCK_NOT_REGISTERED: <path>` | 1 | No stanza root equals the target. |
| `FOREIGN_REASON` | `AGENT_LOCK_FOREIGN_REASON: <path>: <reason>` | 1 | The lock reason is empty, has extra text, has a pid of 0, a pid that does not parse as `Int32`, or otherwise fails the pattern. |
| `PID_ALIVE` | `AGENT_LOCK_PID_ALIVE: <path>: pid <n>` | 1 | The pattern matches and the process seam reports the pid running. |
| `GIT_FAILED` | `AGENT_LOCK_GIT_FAILED: <path>: <list or unlock> exited <code>` | 1 | `worktree list` or `worktree unlock` exited non-zero or could not start. |
| parameter error | `AGENT_LOCK_USAGE: <message>` | 2 | `-WorktreePath` missing, blank, or not absolute. |

The helper never unlocks on any code other than `UNLOCK`, never passes `--force`, and evaluates the codes in the order `GIT_FAILED` (listing), `NOT_REGISTERED`, `NOT_LOCKED`, `FOREIGN_REASON`, `PID_ALIVE`, then unlock. Pid reuse can only make a finished agent appear alive, which refuses the unlock (fail-safe direction).

**Planner refusal codes:** unchanged (`GIT_FAILED`, `AMBIGUOUS`, `NOT_ELIGIBLE`, `IN_USE`, `DIRTY`, `NOT_PUSHED`); U6 reports `IN_USE`; an invalid `item_branch` reports `NOT_ELIGIBLE`.

**Standalone refusal codes:** `CHECKPOINT_INVALID`, `PR_NUMBER_INVALID`, `NOT_MERGED`, `GIT_FAILED`, `NOT_REGISTERED`, `IN_USE`, `LOCKED`, `RUN_RECORDED`, `DIRTY`, `MERGE_NOT_ON_MAIN`, `HEAD_AFTER_MERGE`, each rendered as `Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.` and appended after the planner suffix.

**Dependency loading:** every new dot-source and module import is guarded with `Add-HookDependencyFailure` (the pattern of `enforce-worktree-removal-gate-planner.ps1`), so a load failure fails both gates closed through `Get-HookDependencyFailureDecision`.

#### Rollback/feature-flag considerations (if applicable):

- No feature flag. Rollback is a revert of the change; every new branch is allow-side, so a revert restores the current deny behavior.
- Records written by the parallel planner are tolerated by the current gates (ignored), so a reverted gate leaves recorded checkpoints harmless.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- Gate input: the Bash `PreToolUse` payload; the target is derived structurally by `Resolve-CommandLineInvocationTarget`. Gate output: unchanged allow (`$null`) or block decision objects.
- Planner checkpoint inputs: `artifacts/orchestration/epic-planner-state.json` and `artifacts/orchestration/parallel-planner-state.json` beneath every live root; in-use inputs `artifacts/orchestration/orchestrator-state.json` (U4), `artifacts/orchestration/epic-orchestrator-state.json` (U5), `artifacts/orchestration/parallel-orchestrator-state.json` (U6).
- Standalone input: `<target>/artifacts/orchestration/orchestrator-state.json` (keys `epic_mode`, `parallel_mode`, `parallel_slug`, `pr_gate.pr_number`, `pr_merge.merge_commit_sha`, `pr_merge.target_branch`).
- B helper input: `-WorktreePath`, optional `-RepositoryRoot`; output: one line and an exit code per the table above.

#### Required configuration keys and defaults:

- No new configuration file or key. `core.longpaths` is passed per command with `-c` and never written to any git configuration.
- `config/poshqc-coverage.json` must include the new PowerShell production files in the coverage population (derived or listed, whichever mechanism the file uses).

#### Backward-compatibility expectations:

- Checkpoints without `planner_worktrees` in `parallel-planner-state.json` behave as today.
- Epic planner records, item records, feature records, and manifest removals keep every outcome and string (I3, I4).
- A per-feature checkpoint without `pr_merge` yields `STANDALONE_WORKTREE_NOT_MERGED` only when it is a standalone checkpoint; epic-child and parallel-child checkpoints add no suffix.
- The `-c core.longpaths=true` option is ignored by Git on Linux and macOS (an unknown `core` key in `-c` is accepted); confirmation on a Linux host is a non-blocking validation.
- Codex runtime decisions are unchanged (I5).

#### Performance constraints (latency/throughput/memory):

- No `gh` or network call is added to any hook.
- The planner branch keeps its "no git before a candidate" property across both checkpoints. The standalone branch reads one file and starts no process for a target without a standalone checkpoint, and starts at most four git processes (listing, status, and two ancestry checks) for a standalone target.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
  - The Claude Code runtime lock reason has the form `claude agent <agent-id> (pid <n>)`, as reported in the issue. A different format yields `AGENT_LOCK_FOREIGN_REASON` (fail safe).
  - The pid in the lock reason is a host pid visible to `Get-Process` on the host that runs the helper.
  - The parallel planner and validators tolerate the `planner_worktrees` key in `parallel-planner-state.json` (presence-gated required keys only).
  - `git worktree unlock` is not denied by any repository hook (research section 1.4); live confirmation is a non-blocking validation.
- Constraints (budget, performance, compatibility):
  - File size: each gate file stays at or below 500 lines; each new file stays at or below 500 lines; the shared pure planner file stays at or below 500 lines or splits per Design summary item 1.
  - PowerShell 7+; Pester v6; no temporary files in tests; tests read no `artifacts/` file and no `origin/main` (git facts come from seams).
  - The item runs on the orchestrated large path (more than three production PowerShell files).
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: new deny suffixes (`PLANNER_WORKTREE_IN_USE` with U6 detail; `STANDALONE_WORKTREE_*`); new helper output lines (`AGENT_LOCK_*`); new skill and agent steps.
- Data or migration considerations: new optional `planner_worktrees[]` records in `parallel-planner-state.json`; no migration.
- Logging/telemetry updates (if any): none beyond the deny text and helper lines.
- Compatibility notes (CLI flags, config schemas, versioning): new launcher `Invoke-AgentWorktreeUnlock.ps1 -WorktreePath <abs> [-RepositoryRoot <abs>]`; no schema file is authored.

## Test Strategy

All Pester suites follow the seam-and-mock pattern of the existing planner suites: pure files take in-memory facts; adapters mock `Get-PlannerWorktreeCheckpointText`, `Invoke-PlannerWorktreeGitExe`, `Get-StandaloneWorktreeCheckpointText`, `Invoke-StandaloneWorktreeGitExe`, and `Resolve-StandaloneWorktreeRunRecord`; the B module mocks `Invoke-AgentWorktreeLockGitExe` and `Test-AgentWorktreeProcessRunning`. No test creates a file or reads `artifacts/`.

- Regression tests to add or update:
  - New: `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`, `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1`, `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1`, `tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1`, `tests/shell/test_cleanup_worktrees_longpaths.bats`, `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1`, `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`.
  - Updated: `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1` (U6, `Label`, `BranchRef`), `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` (parallel records), `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`, `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py`, `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py` (each only where a pinned fragment changes, with the reason recorded in the test).
- Unit tests for the fixed behavior and boundaries: per the Acceptance Criteria, each criterion names its suite.
- Edge cases and negative scenarios: detached record without `path`; detached record with an unsafe `path`; invalid `item_branch`; two planner checkpoints naming one branch (`AMBIGUOUS`); a non-terminal parallel item naming the path or branch (U6); a `withdrawn` item (not U6); a standalone checkpoint with `pr_merge.target_branch` other than `main`; a squash merge (`HEAD_AFTER_MERGE`); a removal issued from inside the target (`IN_USE`); a lock reason with extra text; a bare `locked` line; a pid of 0; a pid above `Int32.MaxValue`; a quoted lock reason.
- Error handling and logging verification: every refusal code row above has one Pester row asserting the exact code and sentence; dependency-load failure rows assert fail-closed.
- Coverage impact and targets: at least 85% line coverage for each new PowerShell production file; no coverage regression on changed lines of the shared planner file, the planner adapter, and the two gate files.
- Toolchain commands to run: PowerShell format (`mcp__drm-harness__run_poshqc_format`), analyze (`mcp__drm-harness__run_poshqc_analyze`), Pester (`mcp__drm-harness__run_poshqc_test`); bats and shellcheck for the edited shell libraries; Python format, lint, type check, and pytest for the edited and new Python contract tests; `scripts/harness-generation/Invoke-HarnessGeneration.ps1` and its `-Check` mode; the push-down and pack-manifest contract tests listed in `## Contract Tests That Pin Mirrored Files` of the environment brief.
- Fail-before: the A, C, and D rows fail on the current tree (the gates deny the recorded and standalone targets; the bats argv lacks `-c core.longpaths=true`), recorded under `evidence/regression-testing/`. B has no current helper, so its fail-before is an absence-of-helper exception dossier under `evidence/regression-testing/`.
- Manual validation steps (non-blocking; not pass/fail criteria): one Windows observation that `git -c core.longpaths=true worktree remove <path>` removes a worktree with paths above 260 characters; one observation of the runtime lock-reason format; one Linux observation that Git accepts `-c core.longpaths=true worktree remove`; one observation that the live hook chain admits `git worktree unlock`. Each is recorded under `evidence/other/` as a non-blocking validation, or as a non-blocking deviation when it cannot be performed in the run.


## Acceptance Criteria

### A. Parallel planning worktrees
- [ ] `Get-ParallelPlannerWorktreeCandidateRecord` emits a candidate for a named record and for a detached record (`branch: null`, safe `path`), and emits nothing for a detached record without `path`, a detached record with an unsafe `path`, a non-object entry, and an entry whose `branch` is neither a non-empty string nor `null`; verified by `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1`.
- [ ] `Test-ParallelPlannerWorktreeItemBranch` accepts and rejects exactly per the rule in `#### Functions/classes/CLI commands impacted` (pattern, `..`, `//`, `@{`, trailing `/`, `.`, `.lock`), and a matched parallel record with an invalid `item_branch` refuses `PLANNER_WORKTREE_NOT_ELIGIBLE`; verified by `hook-planner-worktree-removal-parallel.Tests.ps1` and `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [ ] `Get-PlannerWorktreeRemovalDecision` refuses `IN_USE` with the U6 detail when `U6` is true and U1 to U5 are false, evaluates U6 after U5, and, with no `Label` or `BranchRef` fact, returns every outcome, code, and detail byte-identical to the current tree for the existing epic rows; verified by `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1`.
- [ ] `Get-PlannerWorktreeParallelItemFact` returns true for an `items[]` record with a non-terminal `merge_status` (absent included) whose `worktree_path` matches the target or whose `branch_name` equals a named record's branch, and false for `merge_status` `merged` or `worktree_removed`, `state` `withdrawn`, a `route_id` other than `parallel`, and unparseable text; verified by `hook-planner-worktree-removal-parallel.Tests.ps1`.
- [ ] The planner adapter allows the removal of a clean, pushed, eligible named parallel record (via `refs/remotes/origin/<item_branch>` and via `refs/remotes/origin/<branch>`) and of a clean detached record whose HEAD is an ancestor of `refs/remotes/origin/<item_branch>` or `refs/remotes/origin/main`, and refuses `NOT_PUSHED` with detail naming `detached worktree '<path>'` when neither ancestry check exits 0; verified by `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [ ] The planner adapter returns `NoRecord` and starts no git process when neither planner checkpoint holds a candidate, and refuses `AMBIGUOUS` when an epic record and a parallel record both name the target; verified by `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- [ ] Both Claude gates allow the removal of a recorded parallel planning worktree (named and detached) and deny an unrecorded one; verified by new rows in `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` that fail on the current tree.
- [ ] `.claude/skills/parallel-plan/SKILL.md` and `.claude/agents/parallel-planner.md` state the recording duty with the record fields of `#### Data flow and validation changes`, and keep the statement that the planner runs no `git worktree add`; verified by `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1` and by `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py` passing.
- [ ] `### Run Closing` substep 4 in `.claude/skills/parallel-orchestrate/SKILL.md` and the matching text in `.claude/agents/parallel-orchestrator.md` iterate `planner_worktrees[]`, call the B helper, remove each with `git -c core.longpaths=true worktree remove <path>`, record each refusal as a deferral, and contain neither `--apply` nor "Add no hook allow for scratch worktrees"; verified by `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` and `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`.
- [ ] `scripts/dev_tools/validate_parallel_planner_state.py` returns the same error list for a planner checkpoint with and without a `planner_worktrees` key (named and detached records); verified by `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`.

### B. Agent lock release
- [ ] `ConvertFrom-AgentWorktreeLockReason` accepts `claude agent a1b2-c_3 (pid 4242)` and rejects an empty reason, a reason with leading or trailing text, a different case (`Claude agent ...`), a pid of 0, a pid with a leading zero, a pid above `Int32.MaxValue`, and a quoted reason; verified by `tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1`.
- [ ] `Get-AgentWorktreeUnlockDecision` returns each code of the B result-code table for its condition and evaluates them in the stated order; verified by `AgentWorktreeLock.Tests.ps1`.
- [ ] `Invoke-AgentWorktreeUnlock` calls `git worktree unlock <path>` only for `UNLOCK`, never for `NOT_LOCKED`, `NOT_REGISTERED`, `FOREIGN_REASON`, `PID_ALIVE`, or `GIT_FAILED`, never passes `--force`, and reports `GIT_FAILED` when the unlock call exits non-zero; verified by `AgentWorktreeLock.Tests.ps1` (mock invocation assertions on `Invoke-AgentWorktreeLockGitExe`).
- [ ] `Invoke-AgentWorktreeUnlock.ps1` writes exactly one line matching the code table and exits 0, 1, or 2 per the table, including `AGENT_LOCK_USAGE` for a missing, blank, or relative `-WorktreePath`; verified by `tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1`.
- [ ] `### Run Closing` substep 1 (skill and agent), the new substep 4, the orchestrate post-merge step, and the removal step of `## Preparation Worktree Records` in `.claude/skills/epic-plan/SKILL.md` each instruct running `Invoke-AgentWorktreeUnlock.ps1` before removal and proceeding only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.

### C. Standalone removal
- [ ] `Get-StandaloneWorktreeRemovalDecision` returns, for one row per step 0 to 12 of the standalone decision-order table, the stated outcome and code, and returns `Pending` for each git fact before it is collected; verified by `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1`.
- [ ] `Test-StandaloneWorktreeNotParallel` and `Test-StandaloneWorktreeObjectId` return the same result as `Test-EpicMergeGateGreenCiNotParallel` and `Test-EpicMergeGateGreenCiObjectId` over one shared case table; verified by a parity `Describe` block in `hook-standalone-worktree-removal.Tests.ps1`.
- [ ] `Get-StandaloneWorktreeDenySuffix` returns `' Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.'` for `Refuse` and `''` for `Allow`, `NoRecord`, and `$null`; verified by `hook-standalone-worktree-removal.Tests.ps1`.
- [ ] `Get-StandaloneWorktreeRemovalTargetDecision` starts no git process when the checkpoint is absent, unparseable, not standalone, or fails S3, and treats a thrown or `$null` run-record resolution as `RUN_RECORDED`; verified by `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1`.
- [ ] `Get-WorktreeRemovalRecordedBranchDecision` returns the planner decision when the planner allows, runs the standalone branch otherwise, and concatenates the planner suffix before the standalone suffix; verified by `enforce-worktree-removal-gate-standalone.Tests.ps1`.
- [ ] Both Claude gates allow `git worktree remove <path>` for a merged standalone worktree that satisfies S1 to S7, and deny it with the `STANDALONE_WORKTREE_HEAD_AFTER_MERGE`, `STANDALONE_WORKTREE_MERGE_NOT_ON_MAIN`, `STANDALONE_WORKTREE_DIRTY`, `STANDALONE_WORKTREE_LOCKED`, and `STANDALONE_WORKTREE_RUN_RECORDED` suffixes for the matching failures; verified by `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1`, whose allow rows fail on the current tree.
- [ ] In both gates the branch order is parallel item, epic feature, recorded-branch decision (planner then standalone), manifest, deny: a target authorized by an item or feature record never reaches the recorded-branch seams, and a target the recorded-branch decision allows never reaches `Test-CleanupWorktreeManifestAuthorizesRemoval`; verified by ordering rows (mock invocation counts) in both `*.Standalone.Tests.ps1` suites.
- [ ] `.claude/skills/orchestrate/SKILL.md` contains the post-merge removal step after S9 step 7 with the conditions, order, and deferral rule of `#### Data flow and validation changes`; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.

### D. Long paths
- [ ] `remove_worktree_safe`, `cleanup_consolidation_on_abort`, and `remove_detached_worktree` invoke git with `-c core.longpaths=true worktree remove <path>` and without `--force`, asserted on the `CLEANUP_WT_GIT_BIN` stub argv log; verified by `tests/shell/test_cleanup_worktrees_longpaths.bats`, which fails on the current tree, and by the existing `tests/shell/test_cleanup_worktrees_*.bats` suites passing.
- [ ] Each Claude gate returns the same decision and the same deny text for `git -c core.longpaths=true worktree remove <path>` and `git -C <root> -c core.longpaths=true worktree remove <path>` as for `git worktree remove <path>`, over a parallel-item allow row, an epic-feature allow row, a planner allow row, a standalone allow row, and an unrecorded deny row; verified by `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1`.
- [ ] `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/epic-plan/SKILL.md`, and `.claude/skills/cleanup-merged-worktrees/SKILL.md` contain no instruction of the form `` `git worktree remove <path>` `` and each removal step in them uses `git -c core.longpaths=true worktree remove <path>`; verified by `worktree-cleanup-skill-text-contract.Tests.ps1`.

### Deny-text byte identity
- [ ] For a target that no planner record names and that has no per-feature checkpoint, and for a target whose per-feature checkpoint is an epic child or parallel child, the final deny text of each Claude gate is byte-identical to the text on the current tree; verified by `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1` passing unchanged and by byte-identity rows in both `*.Standalone.Tests.ps1` suites.
- [ ] Every existing removal-gate suite (`tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate*.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate*.Tests.ps1`) and every existing Codex planner suite (`tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1`) passes without a change to an existing assertion.

### Mirror and bundle parity
- [ ] `.claude/hooks/hook-planner-worktree-removal.ps1` is byte-identical to `.codex/hooks/hook-planner-worktree-removal.ps1` and to both bundle copies (and the same holds for any shared pure sibling split out of it); verified by `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`.
- [ ] Every new or edited file under `.claude/hooks/`, `.claude/lib/worktree-lock/`, `.claude/skills/`, and `.claude/agents/` has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/`, and each new file has an entry in `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`; verified by the push-down contract, pack-manifest completeness, and dependency-closure tests listed in `## Contract Tests That Pin Mirrored Files` of the environment brief, and by `tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1`.
- [ ] The new hook files use the guarded dot-source pattern and invoke no Python; verified by `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` and `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`.
- [ ] `.claude/rules/parallel-orchestration.md` and every generated target of `scripts/harness-generation/sources/rules/parallel-orchestration.md` are regenerated by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, state that both gates read `planner_worktrees[]` from `artifacts/orchestration/parallel-planner-state.json` and carry the standalone branch, and `-Check` reports no drift (including the generated `.agents/skills/epic-plan/` targets when the epic-plan text change maps to them); verified by `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.

### Coverage, file size, and toolchain
- [ ] Each new PowerShell production file (`hook-planner-worktree-removal-parallel.ps1`, `hook-standalone-worktree-removal.ps1`, `enforce-worktree-removal-gate-standalone.ps1`, `AgentWorktreeLock.psm1`, `Invoke-AgentWorktreeUnlock.ps1`, and any shared pure sibling split from `hook-planner-worktree-removal.ps1`) reaches at least 85% line coverage in the Pester coverage report, and changed lines of the edited PowerShell files show no coverage regression; recorded under `evidence/coverage/`.
- [ ] No file changed by this item exceeds 500 logical lines because of this change: `enforce-parallel-worktree-removal-gate.ps1` and `enforce-epic-worktree-removal-gate.ps1` have the same line count as on the current tree, and each new file and the shared pure planner file are at or below 500 lines; verified by the repository file-size check and recorded in the final QA evidence.
- [ ] Fail-before evidence for A, C, and D and the B absence-of-helper exception dossier are recorded under `evidence/regression-testing/`.
- [ ] The full toolchain passes in one clean pass: PoshQC format, PoshQC analyze, Pester, shellcheck and bats for the edited shell libraries, the Python format, lint, type-check, and test stages for the touched Python tests, the architecture and contract checks, and `Invoke-HarnessGeneration.ps1 -Check`; recorded under `evidence/qa-gates/`.

## Risks & Mitigations
- Technical or operational risks:
  - **R1, review classifies the new allow branches as security relaxations.** Each branch is positive and record-based, allow-side only, bounded by clean, pushed or merged, and in-use checks, and disclosed as a policy-level control (I9). The issue #1270 item 8(b) reasons are answered in section 2 of the research.
  - **R2, deny-text drift.** The Diagnostics suite pins final deny text; suffixes are empty for unmatched targets (I3) and the gate edits are a single call-line replacement.
  - **R3, file-size overflow.** Gate files are at 500 lines; the wiring is net zero lines; new logic goes in new siblings; the shared pure file splits if it would exceed 500.
  - **R4, mirror drift.** Four byte-identical copies of the shared pure file and bundle copies of every new file; one mirror-sync task per phase and the contract tests above.
  - **R5, test isolation.** Suites dot-sourcing gate files can leak script-scope functions; use the existing seam and mock pattern, restore environment and location, and run `Invoke-PoshQCLeakScan`.
  - **R6, CI-only differences.** The Linux hook-suite job is case-sensitive with no drive letters; path fixtures use POSIX roots or `Join-Path`, and Windows-root rows are pure-string comparisons.
  - **R7, unverifiable live behavior.** Windows long-path removal, the runtime lock-reason format, and the hook chain's admission of `git worktree unlock` are recorded as non-blocking validations under `evidence/other/`.
  - **R8, U6 blocking an epic planner removal.** U6 applies to epic records as well; it fires only when a live parallel checkpoint names the same path or branch on an unfinished item, which is the in-use case it exists to refuse.
- Mitigations and rollbacks: revert restores the current deny behavior (allow-side only change); recorded planner checkpoints are ignored by the reverted gates.

## Rollout & Follow-up
- Release/rollout steps: merge through the orchestrated large path; the bundle copies reach destinations through the next push-down.
- Post-fix monitoring or clean-up tasks: perform the non-blocking Windows and runtime observations in a later run; file follow-ups for D2, the Codex standalone branch and `.agents/skills/orchestrate/SKILL.md` text, and Python and TypeScript validation of parallel `planner_worktrees[]`.
- Links: issue https://github.com/drmoisan/drm-copilot/issues/1298; related #1296, #1161, #1270 item 8(b), #997, #1002.
