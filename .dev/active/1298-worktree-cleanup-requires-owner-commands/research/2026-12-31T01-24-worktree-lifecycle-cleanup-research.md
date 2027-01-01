# Research: Worktree Lifecycle Cleanup Without Owner Commands (Issue #1298)

- Issue: #1298 (full-bug)
- Branch: `bug/worktree-cleanup-requires-owner-commands-1298` (stated by the orchestrator to equal `origin/main` at `e263b616525934a2f9b958e7e3bde4051e751574`; not verified here, because this agent cannot run git)
- Requirements source: `.dev/active/1298-worktree-cleanup-requires-owner-commands/issue.md`
- Environment facts (tool routes, hook execution context, command-text restrictions, contract tests) are those of `.claude/skills/execution-environment/SKILL.md` and are not restated here.
- Filename note: the orchestrator supplied `research/worktree-lifecycle-cleanup.2026-12-31T01-24.md`. The task-researcher SubagentStop hook requires the `<timestamp>-<short-name>-research.md` convention, so this file is the research of record. The orchestrator-supplied path holds a pointer to this file.

## Verdict

VERDICT: DEFECT PRESENT

| Defect | State on the current tree | Remains |
|---|---|---|
| A. Planning worktrees never registered | Partially fixed | Yes: parallel-run preparation and re-plan worktrees, and detached-HEAD worktrees |
| B. Agent locks outlive the agent | Partially fixed | Yes: only parallel item worktrees have an unlock rule; no liveness check; no rule for standalone or planning worktrees |
| C. Standalone run has no removal path | Present | Yes |
| D. Windows `Filename too long` | Present | Yes |

## 1. Current State Analysis

### 1.1 Removal gates

Two Claude PreToolUse gates fire on `git worktree remove` (registry `.claude/hooks/pretooluse-dispatch.json`), and PreToolUse denials are conjunctive, so both must allow:

- `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `Get-ParallelWorktreeRemovalTargetDenial`: cascade of (1) parallel checkpoint `items[]` record with `merge_status` in `{merged, worktree_removed}`, (2) epic checkpoint `features[]` record with the same predicate, (3) planner branch `Get-PlannerWorktreeRemovalTargetDecision` (issue #1161), (4) cleanup-manifest branch `Test-CleanupWorktreeManifestAuthorizesRemoval` (issue #635), then deny `PARALLEL_WORKTREE_REMOVAL_BLOCKED`.
- `.claude/hooks/enforce-epic-worktree-removal-gate.ps1`, `Get-EpicWorktreeRemovalTargetDenial`: the same four branches in the same order, deny `EPIC_WORKTREE_REMOVAL_BLOCKED`.
- Codex has only `.codex/hooks/enforce-epic-worktree-removal-gate.ps1` with its planner twin `.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1`; there is no Codex parallel removal gate.
- Record matching for branches (1) and (2) goes through `Resolve-WorktreeRunTargetByRecord` (`.claude/lib/worktree-resolution/WorktreeRunResolution.psm1`, `Kind` limited to `epic` and `parallel`) and `Test-WorktreeRunRecordedPathMatchesTarget` (`.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1`). Neither reads the per-feature `orchestrator-state.json`.
- Target extraction is structural (`Resolve-CommandLineInvocationTarget`, `hook-command-invocation.ps1`): `-c` and `-C` are modelled git global options (`$script:CommandLineGlobalOptions`), and `--force`/`-f` are modelled standalone flags (`$script:CommandLineStandaloneFlagNames`). The gates therefore do not deny `--force`; the "remove without force" rule is skill policy only.
- File size: both Claude gate files are at 500 lines (counted with Grep over `^`), which is the guidance tier. New logic must go into a new dot-sourced sibling, as issue #1161 did with `enforce-worktree-removal-gate-planner.ps1`.

### 1.2 Planner branch (issue #1161)

- Pure logic: `.claude/hooks/hook-planner-worktree-removal.ps1` (485 lines), byte-identical in `.claude/hooks/` and `.codex/hooks/` (pinned by `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` per its header) and in both bundles.
- Adapter: `.claude/hooks/enforce-worktree-removal-gate-planner.ps1`, `Get-PlannerWorktreeRemovalTargetDecision`. It reads only `artifacts/orchestration/epic-planner-state.json` beneath every live root.
- Candidate records (`Get-PlannerWorktreeCandidateRecord`) require a non-empty string `branch`, so a detached-HEAD worktree can never be a candidate.
- Eligibility (`Test-PlannerWorktreeRecordEligible`): `purpose` exactly `preparation`, `preparation_status` `prepared` or `fanned_in`.
- In-use conditions U1 to U5, then clean (`git status --porcelain=v1 --untracked-files=all`), then HEAD on `refs/remotes/origin/<integration_branch>` or `refs/remotes/origin/<branch>`. U3 refuses a locked worktree.
- Writer: `## Preparation Worktree Records` of `.claude/skills/epic-plan/SKILL.md` and `.claude/agents/epic-planner.md`. Validators: `scripts/dev_tools/validate_epic_planner_state.py` and `extensions/drm-harness/src/lib/validate/epic-planner-state-planner-worktrees.ts`.

### 1.3 Parallel planning and Run Closing

- `**No planner worktrees.**` (`## Artifact Home` of `.claude/skills/parallel-plan/SKILL.md`; `## Delegation Model` and Completion Requirement 8 of `.claude/agents/parallel-planner.md`), added by issue #1002: the planner runs no `git worktree add`. The only planning worktrees are the preparation children's `isolation: "worktree"` worktrees, including the re-plan delegations for a V1 or V2 failure and combination re-plans, and the paragraph states that the Claude Code runtime creates and removes them. Pinned by `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py`.
- `### Run Closing` of `.claude/skills/parallel-orchestrate/SKILL.md` and `.claude/agents/parallel-orchestrator.md`:
  - Substep 1 removes item worktrees, running `git worktree unlock <path>` "only when the lock reason names the item's own agent".
  - Substep 4 (scratch worktrees) runs the repository-wide `cleanup-worktrees.sh` report and runs `--apply` only when every delete-eligible row is a worktree this run created; otherwise it records a deferral. It states "Add no hook allow for scratch worktrees".
  - Pinned by `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` and `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`.
- `.claude/rules/parallel-orchestration.md` (generated from `scripts/harness-generation/sources/rules/parallel-orchestration.md` with `parallel-orchestration.json`) states that neither gate reads `artifacts/orchestration/parallel-planner-state.json`.
- Issue #1270 item 8(b) (`.dev/active/1270-push-down-privacy-leaks/item-8b-worktree-removal-deferral.md`) deferred a generic allow for unrecorded worktrees. It gives four reasons: the clean zero-commit concurrent worktree, invisible checkpoint references, base-ref staleness, and runtime divergence. The recommendation below is a positive, record-based condition, so it is not the generic allow that was deferred. Each of the four reasons is addressed in section 2.

### 1.4 Locks and unlock

- Search over `.claude/hooks/` for `unlock`/`worktree unlock`: no hook names `git worktree unlock`. The removal gates scope to the structural `worktree remove` subcommand. `Get-BlockedBashPattern` in `validate-bash.ps1` lists only `rm -rf`, the three forced-push literals, `Remove-Item -Recurse -Force`, and `git reset --hard`. `Test-ImplementationCommand` (preimplementation gate) classifies `git add` and `git commit` only. `.claude/settings.json` allows `Bash(git *)`. `git worktree unlock` is therefore not denied by any repository hook. Live confirmation is marked for the orchestrator.
- The only documented unlock is Run Closing substep 1 (parallel items). The orchestrate skill (standalone), the parallel-plan skill and agent, and the cleanup skill have no unlock rule. `cleanup-worktrees.sh --apply` reports a locked candidate as `BLOCKED-LOCKED` and does not unlock it (apply-mode text of `.claude/skills/cleanup-merged-worktrees/SKILL.md`).
- The lock reason `claude agent <agent-id> (pid <n>)` is written by the Claude Code runtime, not by this repository. No repository file parses it.

### 1.5 Standalone runs

- S9 step 7 of `.claude/skills/orchestrate/SKILL.md` (standalone merge-on-green, issue #997) records `pr_merge: { merge_commit_sha, target_branch, merged_at }` only after confirmation with `git merge-base --is-ancestor <merge-commit-oid> origin/main` exiting 0. The `pr_merge` object is an unvalidated record (checkpoint field list of the orchestrate skill; `## Green-CI standalone merge (issue #997)` of `.claude/rules/orchestrator-state.md`).
- No step in the orchestrate skill removes the run's worktree after the merge, and no removal-gate branch reads a per-feature checkpoint.
- Reusable predicates exist in `.claude/hooks/enforce-epic-merge-gate-green-ci.ps1`: `Test-EpicMergeGateGreenCiObjectId` (40/64 lowercase hex) and `Test-EpicMergeGateGreenCiNotParallel` (no `epic_mode` true, no `parallel_mode` true, no non-blank `parallel_slug`). That file is dot-sourced by the merge gate only; the removal gates do not load it.

### 1.6 Windows long paths

- Search of the tree for `longpaths` and `Filename too long` outside `.dev/` evidence and the issue files: no production file sets or passes `core.longpaths`. `cleanup_worktrees_actions_lib.sh` (`remove_worktree_safe`, `cleanup_consolidation_on_abort`) and `cleanup_worktrees_detached_lib.sh` (`remove_detached_worktree`) call `cleanup_wt_git worktree remove "$path"` with no long-path option.
- A partial removal leaves a directory that `scan_orphan_dirs` (`cleanup_worktrees_report_records_lib.sh`) reports as `ORPHAN_DIR|<path>|<size>`; that record is advisory and nothing deletes it.
- Git for Windows documentation (`Documentation/config/core.adoc` in `git-for-windows/git`, fetched with WebFetch): "Enable long path (> 260) support for builtin commands in Git for Windows. This is disabled by default, as long paths are not supported by Windows Explorer, cmd.exe and the Git for Windows tool chain (msys, bash, tcl, perl...)." `git worktree remove` is a builtin, so a per-command `git -c core.longpaths=true worktree remove <path>` covers the reported failure without a persistent configuration change. That this resolves the exact `failed to delete` error on the owner's host is likely but unverified; it needs one Windows observation.
- The same sentence states that bash and msys do not support long paths, so a bash `rm` fallback would not work. A PowerShell fallback is a recursive forced delete. `validate-bash.ps1` blocks `Remove-Item -Recurse -Force` as inline Bash text, so a fallback would have to live in a script file. That would add a new destructive helper with its own safety predicate.

## 2. Candidate Approaches and Recommendation

### Defect A

- **Option A1 (recommended): extend the #1161 planner branch to parallel planning.** The parallel planner records each preparation child worktree, including re-plan and combination re-plan children, in `planner_worktrees[]` of `artifacts/orchestration/parallel-planner-state.json`. It uses the epic schema (`branch`, `purpose: "preparation"`, `preparation_status`, `feature_folder`, optional `path`, `recorded_at`), read from the child completion notification or `git worktree list --porcelain`. The adapter reads both planner checkpoints. Run Closing substep 4 iterates the recorded worktrees and removes each with a plain `git worktree remove`, and it no longer depends on the repository-wide `--apply`. Detached-HEAD support is added to the pure decision: a record with `branch: null` must carry a safe relative `path`, is matched by path only, and passes the pushed check when HEAD is an ancestor of `refs/remotes/origin/<item_branch>` (a new optional record field naming the item's pushed branch) or of `refs/remotes/origin/main`. A new in-use condition U6 refuses when a live parallel-orchestrator `items[]` record with a non-terminal `merge_status` names the same path or branch.
- **Option A2 (rejected): a run-wide `scratch_worktrees[]` key on the parallel-orchestrator checkpoint with a new gate branch.** It duplicates the U1 to U5, clean, and pushed machinery that #1161 already provides and tests, and it adds a fourth record family to both gates.
- **Option A3 (rejected): rely on `cleanup-worktrees.sh --apply`.** It is repository-wide (the #1002 and #1270 concern) and does not unlock a locked worktree.

How the #1270 item 8(b) reasons are addressed: the record is positive and written by the run, so (1) a concurrent session's clean worktree carries no record; (2) no global reference scan is needed; (3) the pushed check uses the remote-tracking ref named by the record, and staleness fails closed toward deny; (4) the pure file stays byte-identical across Claude and Codex, and the Codex adapter keeps reading the epic planner only (a disclosed gap, because Codex has no parallel surface in `.agents/skills/`).

Smallest checkpoint key: `planner_worktrees[]` on `parallel-planner-state.json`, with the existing schema, the optional `item_branch` field, and `branch` allowed to be `null`. No new top-level key is introduced on the orchestrator checkpoint.

### Defect B

- **Option B1 (recommended): a liveness-checked unlock helper plus skill rules.** Add a PowerShell module and launcher under `.claude/lib/worktree-lock/` (for example `AgentWorktreeLock.psm1` and `Invoke-AgentWorktreeUnlock.ps1`). They read `git worktree list --porcelain` through a git wrapper seam, match the stanza for the target path, and accept only a lock reason that fully matches `^claude agent [A-Za-z0-9_-]+ \(pid [1-9][0-9]*\)$`. They test the pid through a process seam (`Get-Process -Id`) and run `git worktree unlock <path>` only when the pid is not running. Any other lock reason, a running pid, or a git failure prints a coded refusal (for example `AGENT_LOCK_FOREIGN_REASON`, `AGENT_LOCK_PID_ALIVE`, `AGENT_LOCK_GIT_FAILED`) and leaves the lock. Run Closing substep 1, the new planning-worktree removal step (A), and the new standalone removal step (C) call the helper before a plain `git worktree remove`. Pid reuse can only make a finished agent look alive, which refuses the unlock (fail-safe direction).
- **Option B2 (rejected): skill text only ("unlock when the pid is not running").** The pid is a host pid. On Windows, the Git Bash `ps` lists msys pids, so an agent-side check is not reliable across hosts. A helper with seams is testable without temporary files.
- **Option B3 (rejected): a hook-gated unlock.** No hook gates unlock today. Adding a gate would add denials without adding an allow path.
- **Out of repository scope:** releasing the lock when the agent finishes is Claude Code runtime behavior. The helper covers the residual.

### Defect C

- **Option C1 (recommended): a standalone allow branch in both Claude gates.** Add a new dot-sourced file pair, for example a pure `hook-standalone-worktree-removal.ps1` and an adapter `enforce-worktree-removal-gate-standalone.ps1`, evaluated after the planner branch and before the manifest branch. It allows the removal only when all of the following hold:
  - S1: the target is a live registered worktree that is not the main checkout, is not the session root and does not enclose it, and is not locked.
  - S2: `<target>/artifacts/orchestration/orchestrator-state.json` parses, and `Test-EpicMergeGateGreenCiNotParallel` semantics hold (no `epic_mode` true, no `parallel_mode` true, no non-blank `parallel_slug`).
  - S3: `pr_gate.pr_number` is a JSON integer above 0, `pr_merge.merge_commit_sha` is a 40/64 lowercase hex id, and `pr_merge.target_branch` is exactly `main`.
  - S4: no epic or parallel run checkpoint records that PR number or the target path (`Resolve-WorktreeRunTargetByRecord` returns `NoTarget` for both kinds, as in the green-CI merge branch).
  - S5: `git -C <target> status --porcelain=v1 --untracked-files=all` is empty.
  - S6: `git -C <target> merge-base --is-ancestor <merge_commit_sha> refs/remotes/origin/main` exits 0.
  - S7: `git -C <target> merge-base --is-ancestor HEAD <merge_commit_sha>` exits 0, so the worktree holds no commit after the merge.

  A refusal appends one `STANDALONE_WORKTREE_<CODE>` sentence to the final deny, matching the planner suffix convention, and a target with no checkpoint adds no suffix. The branch makes no `gh` call: S6 is the same local confirmation that S9 step 7 requires before it records `pr_merge`, and a stale `origin/main` fails closed. The orchestrate skill gains a post-merge step that removes the run's worktree from the coordinating session after `pr_merge` is recorded and agent memory is committed, using the B1 helper and then a plain `git worktree remove`.
- **Option C2 (rejected): a `gh pr view --json state` check in the gate.** It adds a network call to a hook that has none, while S6 already proves the merge locally.
- **Option C3 (rejected): route standalone worktrees through the cleanup manifest.** The manifest authorizes only `NOT_MERGED` and `HAS_UNIQUE_RESIDUALS` branch states (`### removals[] record fields` of the cleanup skill), not a merged standalone branch, and it requires the full triage procedure.
- **Codex:** the Codex epic gate has room (220 lines). The pure file can be shared byte-identically. The Codex adapter and `.agents/skills/orchestrate/SKILL.md` text are optional; recommended deferral in section 9.

### Defect D

- **Option D1 (recommended): per-command `git -c core.longpaths=true worktree remove <path>`.** Use it in `cleanup_wt_git worktree remove` calls (`remove_worktree_safe`, `cleanup_consolidation_on_abort`, `remove_detached_worktree`) and in the skill text of every removal step (parallel Run Closing, the new planning and standalone steps, epic-plan `## Preparation Worktree Records`, the cleanup skill). It is harmless on Linux and macOS (an unknown core key is ignored; confirmation on a Linux host is marked for the orchestrator). The gates already parse `-c <value>` as a global option, so the target is still derived. Unit evidence: bats argv assertions through the `CLEANUP_WT_GIT_BIN` stub and Pester cases that both gates authorize `git -c core.longpaths=true worktree remove <path>` the same way as the plain form.
- **Option D2 (deferred): a long-path delete fallback for an existing `ORPHAN_DIR`.** This is a destructive recursive delete that needs its own safety predicate (the path is under a scan root, is not registered, holds no `.git` entry, and is not the main checkout). Its live behavior cannot be unit-tested without real files, and D1 removes the cause. Existing orphan directories stay reported by `scan_orphan_dirs`.
- **Option D3 (rejected): `git config core.longpaths true` at worktree creation.** Claude runtime isolation worktrees are created by the runtime, not by the harness, and a persistent repository configuration write is a settings change.
- **Shorter roots and archive names:** outside this item (runtime-chosen `.claude/worktrees/agent-<id>` paths).

## 3. Behavior Semantics

- Every new allow path is additive and allow-side only. A target that matches no new record keeps byte-identical deny text, except for the appended `PLANNER_WORKTREE_*` or `STANDALONE_WORKTREE_*` sentence on a refusal of a target that a record names.
- Ordering in both Claude gates: parallel item, epic feature, planner (epic planner, then parallel planner records), standalone, manifest, deny. An ambiguous resolution still denies before any allow.
- Failure conditions deny: unparseable checkpoint, locked target, dirty target, git failure, stale or absent `refs/remotes/origin/main`, a `merge_commit_sha` not on `origin/main`, or HEAD not an ancestor of the merge commit.
- The unlock helper never unlocks a lock whose reason is not the agent pattern, never unlocks a live pid, and never runs `--force`.
- Edge cases to test: detached record without `path`; detached record with an unsafe path; two planner checkpoints naming one branch (ambiguous); a standalone checkpoint with `pr_merge.target_branch` other than `main`; a squash merge (HEAD is not an ancestor of the merge commit, so the gate refuses; the orchestrate policy merges with `--merge`); the removal issued from inside the target worktree (S1 refusal); a lock reason with extra text; a pid of 0.

## 4. Requirements Mapping and Candidate Files

Production files (each with every mirror):

| Change | Canonical file | Mirrors |
|---|---|---|
| A pure decision (detached record, U6, `item_branch`) | `.claude/hooks/hook-planner-worktree-removal.ps1` | `.codex/hooks/hook-planner-worktree-removal.ps1`; both bundles (`extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, `.../codex-and-agents-customizations/.codex/hooks/`) |
| A adapter (read `parallel-planner-state.json`; U6 reads `parallel-orchestrator-state.json`) | `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` | Claude bundle |
| C pure and adapter (new) | `.claude/hooks/hook-standalone-worktree-removal.ps1`, `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` | Claude bundle; `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` entries |
| C wiring (dot-source and one call each) | `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1`, `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` | Claude bundle |
| B helper (new) | `.claude/lib/worktree-lock/AgentWorktreeLock.psm1`, `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` | Claude bundle; `core.json` |
| D cleanup script argv | `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh`, `cleanup_worktrees_detached_lib.sh` | Claude bundle skill copies |
| A/B/D skill and agent text | `.claude/skills/parallel-plan/SKILL.md`, `.claude/agents/parallel-planner.md`, `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, `.claude/skills/epic-plan/SKILL.md` (D text only), `.claude/skills/cleanup-merged-worktrees/SKILL.md` (D text only) | Claude bundle copies; `.agents/skills/epic-plan/SKILL.md`, `.agents/skills/epic-plan/references/standard.md` and their Codex bundle copies if the epic-plan text changes (generated through `scripts/harness-generation/sources/skills/epic-plan.substitutions.json`; confirm the generation path) |
| C/B/D orchestrate text | `.claude/skills/orchestrate/SKILL.md` | Claude bundle copy; `.agents/skills/orchestrate/SKILL.md` per `config/harness-parity-matrix.json` (entry `skill:orchestrate`; orchestrator to confirm whether parity requires the Codex text) |
| A rule text | `scripts/harness-generation/sources/rules/parallel-orchestration.md`, then regenerate `.claude/rules/parallel-orchestration.md` and its generated targets | Bundle copy of the rule |

Production-file count: the hook, lib, and script set is 9 or more distinct files before bundles. This exceeds the direct-mode batch budget (`## Batch Budget` of the brief), so the item runs on the orchestrated large path.

Frozen surfaces: no change is proposed to `.claude/skills/epic-orchestrate/SKILL.md` or `.claude/agents/epic-orchestrator.md` (`PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`).

Matrix note for the orchestrator to confirm: `config/harness-parity-matrix.json` lists `.agents/skills/parallel-orchestrate/SKILL.md`, `.agents/skills/parallel-plan/SKILL.md`, and `.agents/skills/cleanup-merged-worktrees/SKILL.md` as target paths, but Glob over `.agents/skills/*/SKILL.md` finds none of them.

Existing tests that pin the touched files:

- Gates: `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.*.Tests.ps1` (Tests, TriggerScoping, RelativeRecord, Issue824, EpicAuthorization, WorktreeResolution, PlannerWorktree), `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.*.Tests.ps1` (Tests, RelativeRecord, WorktreeResolution, Diagnostics, TriggerScoping, Issue824, PlannerWorktree, ManifestBranch). The Diagnostics suite pins final deny text, so a new suffix must be empty for every target with no matching record.
- Planner: `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1`, `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1`, `tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1`, `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`, `tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1`.
- Skill text: `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py` (the "No planner worktrees" paragraph and Completion Requirement 8; A adds a recording sentence and must keep these fragments, or update the test with the reason), `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`, `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`, `tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1`.
- Cleanup scripts: the bats suites under `tests/shell/` for `cleanup_worktrees_*` (argv logs through `CLEANUP_WT_GIT_BIN`).
- Mirrors: the push-down contract tests and pack-manifest completeness and dependency-closure tests listed in `## Contract Tests That Pin Mirrored Files` of the brief; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` for the regenerated rule; `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` for the guarded dot-source pattern of the new hook files; `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`.

## 5. Testing Implications

- Pester, with no temporary files: the pure decisions take in-memory facts; the adapters are tested by mocking `Get-PlannerWorktreeCheckpointText`, `Invoke-PlannerWorktreeGitExe`, a new standalone checkpoint read seam, and a new git seam; the unlock helper is tested by mocking its git wrapper and process seam.
- Each new branch needs positive, negative, and ordering rows in both gates' suites, plus a byte-identity parity test for any file shared with `.codex/hooks/`.
- Fail-before: the A, C, and D rows fail on the current tree (the gates deny, and the argv lacks `-c core.longpaths=true`). B has no current helper, so its fail-before needs an absence-of-helper exception dossier.
- bats: assert `-c core.longpaths=true` precedes `worktree remove` in the stub argv log for each removal function.

## 6. Brief Impact

The brief states that `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` denies the literal removal command anywhere in a command, and that the removal gates match a host-moved record by `branch_name`. Neither fact changes. The brief does not enumerate removal-gate allow branches, tool routes, CI jobs, or batch-budget rules that this item alters. No update to the four brief copies is required. If the plan chooses to document the new branches in `## Hook Execution Context`, it must edit all four byte-identical copies.

## 7. Automation Feasibility

- Implementing A to D requires no owner action: every file is a repository file, and no settings, permissions, or `CLAUDE.md` change is proposed.
- Per the issue's acceptance, after the fix no cleanup step needs an owner command. The residual exceptions are a foreign lock (not the agent pattern), a live pid, a dirty worktree, and an existing `ORPHAN_DIR` from before the fix. Each is a recorded deferral, not a stall.
- Verification limits: Windows long-path behavior (D) and the runtime lock reason format (B) cannot be exercised in unit tests or in the Linux hook-suite job. They need one live observation on a Windows host in a later run. That observation is a validation step, not an owner-only implementation step.
- Hook behavior on the branch is not exercised by isolated subagents until merge (brief `## Hook Execution Context`). Acceptance therefore rests on Pester suites, not on a live run.
- Facts for the orchestrator to confirm with git: the branch equals `origin/main` at `e263b616525934a2f9b958e7e3bde4051e751574`; `git worktree unlock` is admitted by the live hook chain; `git -c core.longpaths=true worktree remove` is accepted by Git on Linux without error.

## 8. Rejected Alternatives (summary)

A2 (new `scratch_worktrees[]` gate branch), A3 (repository-wide apply), B2 (text-only pid check), B3 (hook-gated unlock), C2 (`gh` call in the gate), C3 (cleanup manifest), D3 (persistent `core.longpaths` configuration). D2 is deferred rather than rejected.

## 9. Recommended Scope

One item, plan-able in about 18 to 20 tasks:

1. A: the pure planner decision extension (detached records, `item_branch`, U6) in four byte-identical copies, the adapter read of `parallel-planner-state.json`, and the parallel-plan, parallel-planner, parallel-orchestrate, and parallel-orchestrator text plus the generated rule.
2. B: the unlock helper module and launcher, and its use in Run Closing substep 1 and the new steps.
3. C: the Claude standalone branch (new pure file and adapter, two one-line wirings) and the orchestrate post-merge removal step.
4. D: `-c core.longpaths=true` in the cleanup scripts and in every skill removal step, plus gate test rows for the `-c` form.

Deferred, with reasons:

- D2, the long-path orphan-directory delete helper: destructive, not unit-testable for live behavior, and made unnecessary for new removals by D1.
- The Codex standalone branch and `.agents/skills/orchestrate/SKILL.md` text: Codex has no parallel removal gate, which is the same divergence recorded in the #1270 deferral. It is a separate follow-up.
- Python and TypeScript validation of `parallel-planner-state.json` `planner_worktrees[]`: the key is tolerated by the planner validators (presence-gated required keys only), and the gate re-validates each record. Validator parity is a follow-up.

## Numeric Derivation Evidence

Not applicable: this research proposes no numeric count, enumeration, or population for an approved `spec.md` acceptance criterion. The line counts in section 1.1 are file-size observations, not acceptance criteria.

## Pre-Mortem

- Review checklists: a reviewer can flag the new allow branches as security relaxations. The plan states each as a policy-level control with the #1270 deferral reasons answered (section 2), keeps the deny text byte-identical for unmatched targets, and keeps `--force` out of every removal step.
- Coverage: the new PowerShell files (`hook-standalone-worktree-removal.ps1`, `enforce-worktree-removal-gate-standalone.ps1`, `AgentWorktreeLock.psm1`, the launcher) must reach 85% line coverage. The plan keeps the launchers thin and puts the logic in seam-tested functions, and it confirms that `config/poshqc-coverage.json` derives the new paths into the coverage population.
- Mirror parity: the shared planner pure file has four byte-identical copies. Every new or edited hook, lib, skill, and agent file has a Claude bundle copy and a `core.json` entry, and the rule must be regenerated rather than hand-edited. The plan carries one mirror-sync task per phase and runs the push-down contract, pack-manifest completeness, dependency-closure, and HarnessGeneration RepoGate tests. No brief update is required (section 6).
- File size: both gate files are at 500 lines and `hook-planner-worktree-removal.ps1` is at 485. The plan puts new logic in new sibling files and limits gate edits to one dot-source line and one call each. If the detached-record logic pushes the pure planner file past 500, it is split into a new pure sibling.
- Test isolation: Pester suites that dot-source gate files can leak script-scope functions across a shard. The plan uses the existing seam and mock pattern, restores environment and location, and runs `Invoke-PoshQCLeakScan`. No test creates a file or reads `artifacts/`.
- CI-only behavior: the Linux hook-suite job is case-sensitive and has no drive letters. Path fixtures use POSIX roots or `Join-Path`, and Windows-root rows are pure-string comparisons only. No test reads `origin/main` (the shell-coverage job checks out at depth one), so the ancestry facts come from the git seam.
- Evidence: fail-before for B needs an absence-of-helper exception dossier under `evidence/regression-testing/`. The Windows long-path and runtime lock-format observations are recorded as non-blocking deviations under `evidence/other/` rather than claimed as verified.
