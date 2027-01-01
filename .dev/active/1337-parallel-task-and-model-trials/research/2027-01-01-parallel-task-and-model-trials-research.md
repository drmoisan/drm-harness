# Research: parallel-task and model trials (issue #1337)

Method: file reading and text search in the item worktree. No test, validator, hook, or trial was run. Statements about hook behavior come from reading the code. Unproven points are in `## Unverified Points`.

## Recommendation

Add one repository-local PowerShell command, `scripts/dev-tools/Invoke-TaskTrial.ps1`, over pure modules, and one report command. The orchestrator creates worktrees, delegates, and merges. The command decides eligibility, writes slice plans, and decides what merges and what falls back. No validator, hook, agent file, or permission changes.

- **Trial A** runs plan tasks tagged `[independent]` in sibling worktrees on trial branches, then merges them in plan order.
- **Trial B** runs routine tasks in the item worktree, one slice at a time, on the model of a lower complexity band.
- Both apply only to standalone, large-route runs, in the main execution step (S5). Epic children, parallel items, remediation cycles, and the small route are refused.

**One owner decision is required for Trial A**: each trial worktree needs a copy of the item's checkpoint (see `## Owner Decisions`). Trial B does not depend on it.

## Current State

| Question | Finding | Proof |
|---|---|---|
| Plan inputs | The `Context:` block lists `Edit`, `Match`, and `Test` rows per task. Parsers exist in Python and TypeScript only. | `_ROW_RE` in `scripts/dev_tools/plan_gate_context.py`; `extensions/drm-harness/src/lib/validate/plan-gate-context.ts` |
| Older plans | Plans before the cutoff need no block. | `PLAN_CONTEXT_CUTOFF` |
| PowerShell plan reading | `Get-PlanTaskWindow` splits a plan into tasks but is private. `Get-BlastRadiusReadOnlyPath` is item-level. | `Export-ModuleMember` in `BlastRadiusAccess.psm1` |
| Overlap | `Get-OverlappingPathPair` is exported and pure, and compares files, directories, and globs. | `BlastRadiusConflict.psm1` |
| Generated outputs | The parity matrix maps sources to targets. The blast-radius config lists shared surfaces and append-only paths. | `features[]` in `config/harness-parity-matrix.json`; `shared_surfaces`, `conflict_tolerance` in `config/blast-radius.json` |
| Extra task tag | Accepted without change. The task pattern ends after the task ID, and both G15 parsers consume any bracketed tags there. | `G13_TASK_PATTERN`, `_TAG_RE`, `TAG_RE`, `TASK_LINE_RE` in `atomic_executor/plan_parser.py` |
| Delegation | The executor has no Agent tool, so only the orchestrator can start several executors. | `.claude/agents/atomic-executor.md` |
| Unknown checkpoint keys | A top-level key that no validator reads is tolerated today. | `stage_timing`; `tests/scripts/dev_tools/test_stage_timing_checkpoint_key.py` and its PowerShell and TypeScript equivalents |
| Portable handoff | The destination projection is a closed key set, so a new key is dropped and the trial becomes off. | `## Regeneration-Path Scope and Backward Compatibility` in `.claude/rules/orchestrator-state.md` |

### Execution topology

| Topology | Result | Proof |
|---|---|---|
| Trial worktree, no checkpoint | Denied. Edits and commits there resolve to a worktree that is not ready. A prompt with its branch plus the issue line is ambiguous, because another worktree records the issue. | `Test-OrchestrationReady`; `Resolve-OrchestrationGateTarget`; `Resolve-WorktreeItemTargetByBranch` |
| Trial worktree, prompt names the item branch | The delegation passes, but edits in the trial worktree are denied. | `Resolve-HookTargetWorktree` (file path decides first) |
| Trial worktree with a copy of the item checkpoint, prompt names the trial branch | Passes by reading: branch and issue agree, readiness holds, and the large-route batch exemption applies. | Same functions; `enforce-batch-budget-route.ps1` |
| Runtime `isolation: worktree` | Rejected: not based on the item head, and its checkpoint is absent. | `execution-environment` skill |
| Master plan given to a per-task executor | Blocked at stop, because every checkbox must be checked. | `Get-ExecutorOutputBlockDecision` in `validate-executor-output.ps1` |
| Slice plan holding only the assigned tasks | Passes that check when all its tasks are done. | Same function |

`git worktree add` is covered by the existing `Bash(git *)` permission. `git worktree remove` is denied without a merged record or a cleanup manifest (`enforce-parallel-worktree-removal-gate.ps1`). Trial worktrees therefore stay until the `cleanup-merged-worktrees` skill handles them.

## Design

### Flags

- Kickoff lines: `Parallel task trial: true.` and `Routine model trial: true.`
- At the first checkpoint write, the orchestrator records `task_trials: {"parallel_tasks": true, "routine_model": true}`, with only the requested keys.
- Only the JSON boolean `true` enables a trial. An absent key, a string, a number, a non-object value, or an unknown name leaves that trial off, and the command reports `TRIAL_FLAG_INVALID` when a value was present.
- Resume reads the checkpoint. The key is never added on resume.
- Without the key, the orchestrator never calls the command and follows today's S5.

### Commands

`pwsh -NoProfile -File scripts/dev-tools/Invoke-TaskTrial.ps1 -Action <name> ...` prints one JSON object. Exit codes: 0 proceed, 3 off or refused, 2 usage error, 1 read or process failure. Every non-zero result means "run sequentially on the normal model".

| Action | Inputs | Output |
|---|---|---|
| `Check` | `-Trial parallel\|routine`, `-CheckpointPath`, `-PlanPath`, `-TaskId` | Eligible tasks in plan order, derived write sets, band and model (B), or refusal codes |
| `Slice` | `-PlanPath`, `-TaskId`, `-TrialRoot` | Slice plan under `artifacts/orchestration/task-trials/` in the target worktree, with the task text and context rows verbatim. For A, also the checkpoint copy |
| `Settle` | `-RecordPath` | Next branch to merge, tasks that fall back, and reasons |
| `Close` | `-TrialRoot` | Moves the checkpoint copy to that worktree's `artifacts/orchestration/handoff/` |
| `Record` | `-RecordPath`, `-PhaseGatePath`, optional `-UsagePath` | Writes `<FEATURE>/evidence/other/task-trial.<timestamp>.json` |

`pwsh -NoProfile -File scripts/dev-tools/Get-TaskTrialReport.ps1 -TrialRecord <path> -TrialFeature <folder> -BaselineFeature <folder> [-BaselineRecord <path>]` prints the comparison.

The slice is gitignored, so it causes no merge conflict. The delegation prompt states that the slice is an extract of a plan that has already cleared preflight.

### Trial A: independence rule

A group is eligible only when every condition holds. A group has two tasks at first, because queue time limits the gain.

1. Each task carries `[independent]` directly after its ID. The orchestrator asks the planner for this tag in the planning prompt when the trial is on. The tag has no effect when the trial is off.
2. The tasks are contiguous in one phase, are unchecked, and are not in Phase 0 or the final phase. Every earlier task is checked. None is tagged `[phase-gate]` or `[expect-fail]`.
3. Each has a well-formed `Context:` block with at least one `Edit` row.
4. The write set is the `Edit` and `Test` paths, other repository paths in the task text, and their derived generated targets and bundle copies. No pair overlaps under `Get-OverlappingPathPair`. Append-only and mergeable paths are not exempt.
5. No `Match` or `Test` path of one task is in the write set of another.
6. No task writes a generator source, pack manifest, or shared surface.
7. An unreadable or unparseable plan, matrix, or config refuses the group.

The rule cannot see a dependency that the plan does not declare. The tag is the planner's statement that none exists. The phase gate on the merged tree is the check.

### Trial B: routine rule

A task is routine only when every condition holds:

1. Every path it writes is in one class: bundle copy (under `extensions/drm-harness/resources/`), generated target (a matrix entry with disposition `generated`), or documentation (`.md` outside `.claude/`, `.agents/`, `.codex/`, `.github/`, the harness-generation sources, and the bundles). Rule, skill, and agent Markdown changes agent behavior, so it is not documentation.
2. `task_trials.task_signals["<task id>"]` records every catalog signal name as JSON `true` or `false`, with no other name. The exact-set form follows `route_decision.signals`.
3. No floor signal is `true`. The command calls `Get-ComplexityFloor` for the band. It checks names first, because `Get-ComplexityFloor` ignores an unknown name and returns C1.
4. Copies and generated targets use C1; documentation uses C2. The model comes from `Resolve-DelegationModel`. If the band is not below the band of the current executor, the task is refused as not faster.

Each delegation gets its own `complexity_assessments` entry and `model_routing_receipts` entry under a task-specific phase, for example `S5_atomic_execution:P2-T3`. Existing validators compare entries by phase and have no uniqueness rule (`validate_model_routing_gate`; `Get-ModelRoutingReceiptEntryError`).

If the fast executor fails, the normal model finishes the unchecked tasks. The record counts that as rework.

### Refusal codes

| Code | Trial | Meaning |
|---|---|---|
| `TRIAL_OFF`, `TRIAL_FLAG_INVALID` | both | Not enabled, or not JSON `true` |
| `TRIAL_RUN_NOT_SUPPORTED` | both | Epic, parallel, remediation, or small-route run |
| `TRIAL_PLAN_INVALID`, `TRIAL_CONTEXT_MISSING` | both | Plan unreadable, unknown task, or no usable block |
| `TRIAL_CONFIG_UNREADABLE` | both | Matrix, blast-radius, or routing config unreadable |
| `TRIAL_TASK_NOT_ELIGIBLE` | A | Missing tag, wrong phase, not contiguous, or earlier task unchecked |
| `TRIAL_SHARED_FILE`, `TRIAL_SHARED_OUTPUT`, `TRIAL_DEPENDENCY` | A | The three refusals in the acceptance criteria |
| `TRIAL_SIGNALS_INVALID`, `TRIAL_FLOOR_SIGNAL` | B | Signals missing or unknown, or a floor signal present |
| `TRIAL_NOT_ROUTINE`, `TRIAL_NOT_FASTER` | B | Path outside the classes, or no lower band |

`Settle` uses `TRIAL_EXECUTOR_FAILED`, `TRIAL_WORKTREE_DIRTY`, `TRIAL_COMMIT_MISSING`, `TRIAL_UNDECLARED_WRITE`, and `TRIAL_MERGE_CONFLICT`.

### Trial A sequence and fallback

1. The normal executor runs a slice of every task before the group, if any are open. The item worktree must then be clean. Record its head as `<base>`.
2. Run `Check`. On refusal, continue sequentially.
3. Per task: `git -C <item> worktree add -b <item branch>-trial-<task id> <path> <base>`, then `Slice`.
4. Start the executors together. Each prompt carries `branch: <trial branch>` first, the canonical issue line, and the absolute slice path. While copies exist, every item delegation needs its own `branch:` label, because the issue line alone is ambiguous.
5. When all have returned, record each result, its commits, its worktree status, and `git diff --name-only <base>..<trial branch>`. Run `Settle`.
6. Merge one branch at a time, in plan order: `git -C <item> merge --no-ff --no-edit <trial branch>`. Check off a task in the master plan only after its merge, then commit the plan.
7. **A task failed**, left a dirty worktree, made no commit, or changed a file outside its write set: do not merge its branch. Other tasks still merge.
8. **A merge conflicts**: run `git -C <item> merge --abort` and stop merging. That task and all later ones fall back. Merges already made stay.
9. Run `Close` for every trial worktree. The normal executor then resumes the master plan, runs the unchecked tasks in order, and runs the phase gate.

No step resets, rebases, force-pushes, or deletes a branch. Unmerged commits stay on their trial branch, and the record names branch and head. After an interruption, resume runs `Close` from the record first, then treats unmerged tasks as fallbacks.

### Comparison report

| Measure | Source | Limit |
|---|---|---|
| Stage time | `stage-timing` evidence through `StageTiming.psm1` | Wall-clock, includes queueing; merge stage is absent |
| Trial time | Start and end per task and group, and worktree setup, in the record | Sum of task times minus group time is an estimate |
| Queue and run time | `queue_seconds`, `run_seconds` in the phase-gate result (`Invoke-PhaseGate.ps1`) | Covers phase gates only. An executor's own launcher run records no queue time (`Invoke-TestSuite.ps1`) |
| Usage | Operator-supplied JSON per delegation | No usage reader exists in the repository. Absent is shown as `not recorded`, never 0 |
| Conflicts, fallbacks | Record | None |
| Rework | Fallback tasks, and blocking findings through `ReviewFinding.psm1` | Findings are per item, not per task |

Queue time has its own row and is not subtracted silently. Issue #1336 measured 431 of 724 seconds of its concurrent phase gates as queueing, so Trial A may show little gain when its tasks run heavy suites.

Phase-gate results are gitignored, so `Record` copies the figures into committed evidence. A normal run without a record shows `not recorded` for queue time.

The report cannot show what the same item would have cost without the trial, and it cannot prove cause. It compares two different items and must say so.

## Acceptance Criteria Mapping

| Criterion | Design element |
|---|---|
| Both off by default | Flag rule; nothing is called without the key |
| A refuses shared file, output, dependency | Independence rules 4 to 6 |
| Conflict or failure falls back, no commit lost | Sequence steps 7 to 9; `Settle` |
| B never with a floor signal | Routine rules 2 and 3 |
| Comparison report per trial | `Record` and `Get-TaskTrialReport.ps1` |

## File Inventory

| Kind | Path |
|---|---|
| New | `scripts/dev-tools/TaskTrial.psm1` (flag, plan parsing, independence, routine rule) |
| New | `scripts/dev-tools/TaskTrialRecord.psm1` (settle, record, report) |
| New | `scripts/dev-tools/Invoke-TaskTrial.ps1`, `scripts/dev-tools/Get-TaskTrialReport.ps1` |
| New | Matching `*.Tests.ps1` under `tests/scripts/dev-tools/`, and one wording test under `tests/scripts/claude-runtime/` |
| New | One Python and one TypeScript test that the key is tolerated, next to the `stage_timing` tests |
| Edited | `.claude/skills/orchestrate/SKILL.md`: one short section with the flag lines, the tag, the sequence, "off when the command is absent", and the Codex gap |
| Mirror | `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`, byte-identical |
| Generated | None |

`scripts/dev-tools` is the smaller location. `StageTiming.psm1` lives there without a bundle copy, and the skill already names its report command. The choice avoids a pack-manifest entry, a bundle copy, and a tier entry for a new library. Destination repositories lack the command, so both trials stay off there.

`config/poshqc-coverage.json` lists `scripts` as a root, so the new files are in the coverage denominator without a config change.

**Codex gap.** Both trials are Claude-only. The executor topology, hooks, and model names here are Claude surfaces, and Codex uses separate routing receipts. `.agents/skills/orchestrate/SKILL.md` is unchanged unless a parity test requires a line.

**Pinned surfaces.** `PINNED_FROZEN_SURFACE_HASHES` covers the epic-orchestrator agent and the epic-orchestrate skill. This design edits neither.

## Existing Tests

No existing test was found whose asserted behavior must change. Many contract tests read the orchestrate skill, so the addition must leave existing wording intact. The closest are `StageTimingDocumentation.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `risk-scaled-route-contract.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, and `test_push_down_claude_resource_contracts.py`.

## Test Strategy

Use in-memory text and injected readers and writers. Use no temporary files, no real git, and no live delegation.

- **Flags:** absent, `true`, `false`, `"true"`, `1`, null, array, unknown name, and one trial on with the other off.
- **Disabled run:** with no key, `Check` returns `TRIAL_OFF` and no writer seam is called. The wording test pins that the skill calls the command only when the key is present.
- **Independence:** shared edit, directory over file, shared test, edit against match, generated target, bundle copy, manifest, missing tag, gap between tasks, no block, and a valid pair.
- **Settle:** both succeed; first fails and second succeeds, and the reverse; dirty worktree; no commit; undeclared write; conflict on the first and on the second merge; interrupted run.
- **Routine rule:** each class; mixed classes; rule Markdown; each floor signal; missing, unknown, and non-boolean signals; no lower band.
- **Receipts:** a checkpoint with a task-specific phase passes the existing validators.
- **Parser agreement:** the PowerShell row parser and the Python rule accept and reject the same shared fixture rows.
- **Report:** complete data, missing usage, missing queue data, and a missing baseline record.

Hook acceptance of the checkpoint copy can be tested with the existing hook functions and mocked worktree lists and checkpoint readers.

## Owner Decisions

1. **Checkpoint copy (blocks Trial A).** The preimplementation gate requires a ready checkpoint in the worktree being edited. The copy states true facts about the same item, which has already passed readiness. However, its purpose is to satisfy that gate in a second worktree, and the orchestrate skill says agents never hand-author a readiness checkpoint to pass the gate. Whether a tool-made copy is acceptable is the owner's choice.
   - *Accept:* build as described.
   - *Decline:* build the flag, `Check`, `Settle`, report, and Trial B, and leave Trial A execution out. The Trial A criteria would then not be fully met. The alternative is a reviewed gate change that recognizes trial worktrees, as a separate item.
2. **Worktree removal.** Trial worktrees accumulate until cleanup. Removal inside the run needs a gate change and is not proposed. Unmerged trial branches need manual review at cleanup.

No permission change is needed.

## Risks

- Queueing for the test lock may remove the time gain.
- A new worktree has no installed Node or Python dependencies. Setup time is recorded and counts against the trial.
- An undeclared dependency can pass the rule and fail at the phase gate.
- A leftover checkpoint copy makes issue-only resolution ambiguous. This denies calls and does not allow wrong ones.
- The fast model may cause rework that appears only at review.

## Rejected Alternatives

- **Change the gate to recognize trial worktrees:** wider change to a safety control; kept as the fallback for decision 1.
- **One orchestrator per task:** repeats the full lifecycle for each task.
- **Parallel executors in one worktree:** shared index, commits, and test output.
- **Cherry-pick instead of merge:** loses the link between trial commits and the merged result.
- **New plan section or validator rule for independence:** needs changes in two runtimes, and the tag already passes.
- **Merging inside the script:** hides git operations from the hooks.
- **Library under `.claude/lib`:** ships an unproven trial to destination repositories.
- **Classifying routine tasks by title verb:** a title does not prove which files change.

## Automation Feasibility

- Implementation, unit tests, and contract tests can run without human action, apart from owner decision 1.
- The item needs no live trial, credential, or external service.
- A later trial runs unattended after the kickoff line is given. Every refusal or failure leads to sequential execution.
- Manual parts are supplying usage figures, choosing the baseline item, reviewing unmerged trial branches, and any decision to adopt a trial.

## Pre-Mortem

- **Review checklists:** A reviewer may find a criterion covered only by prose. The plan must map each criterion to a named test and record the owner's answer on the checkpoint copy.
- **Coverage:** Entry scripts with untested branches can fall below the line threshold. Keep logic in the modules and test the entry scripts through injected seams.
- **Mirror parity:** Editing one copy of the orchestrate skill fails the bundle contract. Edit both in one task and run the push-down resource tests.
- **File size:** One module for all logic could pass the advisory tier. Use the two modules listed and check line counts at each phase gate.
- **Test isolation:** Tests that run git or write files would break the unit-test policy. Use injected readers, writers, and git results only.
- **CI-only behavior:** CI runs on other operating systems and in shards. Use ordinal comparison, forward-slash paths, and tests that do not depend on order.
- **Evidence:** A report that shows missing usage or queue time as zero would mislead. Show `not recorded`, and keep host paths out of committed records.

## Unverified Points

- The checkpoint-copy topology was derived by reading the hooks. It was not run.
- Whether an executor accepts a slice without Phase 0 and final-QA tasks when the prompt states that preflight has cleared.
- Whether the runtime reports token usage per delegation in a form that can be saved.
- Whether concurrent executors of one issue share any state beyond the run-unique scratch directory and the test lock.
- Whether a parity test requires a matching line in the Codex orchestrate skill.
