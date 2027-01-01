# parallel-task-and-model-trials — Spec

- **Issue:** #1337
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T06-26
- **Status:** Draft
- **Version:** 0.1

## Overview

Two optional trials change how a standalone, large-route run executes plan tasks in S5:

- **Trial A (parallel tasks):** two independent tasks run at the same time, each in its own worktree, and their commits are merged into the item branch.
- **Trial B (routine model):** a routine task runs on a faster model when no complexity floor signal applies.

Both are off unless the kickoff turns them on. Each trial run produces a report that the owner uses to decide on adoption. This item delivers the mechanism and its tests. It runs no live trial and adopts neither trial as a default.

Research: `research/2027-01-01-parallel-task-and-model-trials-research.md`. Where this spec differs from the research, this spec governs.

## Behavior

### Turning a trial on

| Trial | Kickoff line | Checkpoint value |
|---|---|---|
| A | `Parallel task trial: true.` | `task_trials.parallel_tasks` is JSON `true` |
| B | `Routine model trial: true.` | `task_trials.routine_model` is JSON `true` |

- Only the JSON boolean `true` enables a trial. An absent key, `false`, `null`, a string, a number, or a malformed `task_trials` leaves it off.
- The orchestrator writes `task_trials` only when a kickoff line is present. It never adds the key on resume.
- Without the key, the orchestrator does not call the trial command and S5 runs as it does today.
- An epic child, a parallel item, a remediation cycle, and a small-path run are refused.

### Trial A: independence rule

The group has exactly two tasks. `Check` accepts it only when every condition holds:

1. Each task line carries `[independent]` directly after its ID. The planner adds the tag only when the orchestrator asks for it.
2. Both tasks are unchecked, adjacent, and in the same phase. The phase is neither Phase 0 nor the final phase, and every earlier task is checked.
3. Neither task is tagged `[phase-gate]` or `[expect-fail]`.
4. Each task has a well-formed `Context:` block with at least one `Edit` row.
5. The write sets do not overlap under `Get-OverlappingPathPair` of `BlastRadiusConflict.psm1`. Append-only and mergeable paths are not exempt.
6. No `Match` or `Test` path of one task is in the write set of the other.
7. Neither write set contains a generator source, a generated target, a pack manifest, or a shared surface of `config/blast-radius.json`.
8. Each task writes no more than three production files of one kind (Python or PowerShell), counting bundle copies.

A task's **write set** is its `Edit` and `Test` paths, every other repository path in its task text, and the bundle copies of those paths.

Condition 8 exists because the batch-budget exemption needs a checkpoint in the worktree being edited, and a trial worktree has none. The batch-budget hooks are not changed.

The rule reads declared paths only. A dependency that the plan does not declare can be found only later, by the undeclared-write check, the merge, or the phase gate.

### Trial B: routine rule

`Check` accepts a task only when every condition holds:

1. The task is unchecked, is not in Phase 0 or the final phase, and is not tagged `[phase-gate]` or `[expect-fail]`. Every earlier task is checked or is in the same accepted Trial A group.
2. `task_trials.task_signals["<task id>"]` records a JSON boolean for each signal in `model_policy` of `config/orchestration-routing.json`, with no missing or extra name.
3. No signal that the catalog marks as a floor signal is `true`. The list is read from the catalog and is not copied into code.
4. Its write set contains only documentation or only bundle copies. Documentation is a `.md` file outside `.claude/`, `.agents/`, `.codex/`, `.github/`, the harness-generation sources, and the bundles.
5. Its write set passes condition 7 of Trial A.
6. The model resolved for the task by `Get-ComplexityFloor` and `Resolve-DelegationModel -Agent atomic-executor` is faster than the model resolved for the normal S5 delegation.

Each trial delegation gets its own `complexity_assessments` and `model_routing_receipts` entry with a task-specific phase such as `S5_atomic_execution:P2-T5`. If the faster executor fails, the normal executor finishes the task, and the record counts it as rework.

A Trial B task runs in the item worktree, unless it is also part of an accepted Trial A group.

### Refusal codes

A refusal always means that the tasks run in sequence on the normal model. It never stops the run.

| Code | Action | Meaning |
|---|---|---|
| `TRIAL_OFF` | Check | The flag is absent or `false` |
| `TRIAL_FLAG_INVALID` | Check | The flag or `task_trials` has any other invalid value |
| `TRIAL_RUN_NOT_SUPPORTED` | Check | Epic child, parallel item, remediation, or small path |
| `TRIAL_INPUT_INVALID` | Check, Settle | The plan, a `Context:` block, a configuration file, or the record cannot be read or parsed |
| `TRIAL_TASK_NOT_ELIGIBLE` | Check | Wrong group size, missing tag, task state, position, or excluded tag |
| `TRIAL_SHARED_FILE` | Check | The write sets overlap |
| `TRIAL_SHARED_OUTPUT` | Check | Generator source, generated target, pack manifest, or shared surface |
| `TRIAL_DEPENDENCY` | Check | One task reads or tests a path the other writes |
| `TRIAL_FILE_LIMIT` | Check | Condition 8 of Trial A fails |
| `TRIAL_SIGNALS_INVALID` | Check | Signals are missing, extra, or not boolean |
| `TRIAL_FLOOR_SIGNAL` | Check | A floor signal is `true` |
| `TRIAL_NOT_ROUTINE` | Check | The task type is not routine, or the model is not faster |
| `TRIAL_EXECUTOR_FAILED` | Settle | The executor failed, left uncommitted changes, or made no commit |
| `TRIAL_UNDECLARED_WRITE` | Settle | The branch changed a path outside its write set |
| `TRIAL_MERGE_CONFLICT` | none; the orchestrator records it | The merge conflicted |

### Trial A sequence and fallback

The orchestrator main session performs these steps. `<item>` and `<trial>` are absolute worktree paths.

1. Confirm that the item worktree is clean. Run `Check`. On any non-zero exit, run the tasks in sequence.
2. Record the base commit: `git -C <item> rev-parse HEAD`.
3. Write both branch names to `task_trials.trial_branches`.
4. For each task: `git -C <item> worktree add -b <item branch>-trial-<task id> <trial> <base>`. If this fails for either task, delegate neither and go to step 10.
5. Delegate both tasks at the same time, each with its slice plan. Each executor commits on its own branch.
6. Wait until both executors have finished, then run `Settle`. It lists the branches that can be merged. On a non-zero exit, merge nothing and go to step 10.
7. Merge the listed branches in plan order: `git -C <item> merge --no-ff --no-edit <trial branch>`.
8. On a conflict, run `git -C <item> merge --abort` and merge no further branch. That task and any later one fall back. An earlier merge stays.
9. Mark a task `[x]` in the master plan only after its branch is merged. Commit that change.
10. Set `trial_branches` to `[]`, which closes the gate leg.
11. Delegate the remaining unchecked tasks to the normal executor, in order, in the item worktree. The phase gate then runs as it does today.

Rules that protect committed work:

- A failed task does not prevent the merge of the other task.
- The sequence uses no reset, rebase, forced push, or branch deletion.
- Commits that are not merged stay on their trial branch. The record names the branch and its head.
- Trial worktrees remain until the owner runs `cleanup-merged-worktrees`.
- After an interruption, the orchestrator reads the record and `git worktree list`. A task that is not merged becomes a fallback, and step 10 applies.

A merge without a conflict does not prove that the combined code is correct. The phase gate tests the combined result, and a failure there is fixed as it is today.

### Trial delegations

Each Trial A prompt contains:

- `branch: <item branch>` as its only `branch:` label, and the canonical issue line;
- the trial worktree, by absolute path, as the place for every edit and commit;
- the slice plan as an absolute `plan-path`;
- the instruction to use `git -C <trial>` and the absolute launcher path, to name evidence files by task, and not to edit the master plan or any acceptance criterion.

The trial branch must be named without a `branch:` label, because a second label makes the target ambiguous for `Resolve-HookTargetWorktree`. The text `Trial branch: x` also counts as a label.

Findings from the code for this form:

| Check | Result |
|---|---|
| Model-routing gate | Resolves the item worktree through `Resolve-WorktreeItemTargetByBranch` and reads its receipts |
| Preimplementation gate, delegation | Uses the same item checkpoint; no new leg is needed |
| `validate-executor-output.ps1` | An absolute `plan-path` is evaluated first and is read in the registered worktree that contains it |

The slice plan holds the verbatim task text and `Context:` rows. `Check` writes it below `artifacts/orchestration/task-trials/` in the item worktree, which Git ignores. Every checkbox in it must be checked for the stop hook to pass.

### Preimplementation gate leg

**This changes an enforcement hook. The pull request description must state it, so that the owner can review it.**

A trial worktree holds no checkpoint, so today's gate denies its edits. The orchestrate skill prohibits a checkpoint made only to pass the gate, so no checkpoint is copied. A new Claude-only leg is used instead.

The leg runs in the single-feature branch of `enforce-orchestration-preimplementation-gate.ps1`, directly after `Get-OrchestrationParallelRecordsResult`, and only when the gate would otherwise deny. It applies to Write, Edit, and command calls, not to delegations. It allows the call only when all of these hold:

1. The target worktree W holds no orchestrator-state checkpoint.
2. Exactly one live registered worktree holds an item checkpoint that
   - passes `Test-OrchestrationReady`,
   - has `task_trials.parallel_tasks` equal to JSON `true`, and
   - lists W's checked-out branch in `task_trials.trial_branches`, an array of strings.
3. W's branch starts with that checkpoint's `branch` value followed by `-trial-`.

W is the worktree whose checkpoint the gate already tried to read:

| Call | W |
|---|---|
| Write or Edit | The registered worktree that contains the absolute `file_path`; a relative path means the session root |
| `git -C <path> …` | The worktree of `<path>`; absolute operands in another worktree make the target ambiguous |
| Launcher | The worktree of the absolute `run-test-suite.sh` path; a relative path means the session root |

An ambiguous or underivable target is denied before the leg, as today.

In every other case the decision and deny text stay the same, with one exception. When W's branch is recognizable as a trial branch of a live item checkpoint with `task_trials`, the leg appends ` Task trial leg not applied: <CODE>: <detail>`:

| Code | Meaning |
|---|---|
| `TASK_TRIAL_CHECKPOINT_PRESENT` | W holds its own checkpoint |
| `TASK_TRIAL_ITEM_NOT_ELIGIBLE` | The item is not ready, the flag is not `true`, or the branch is not listed or has the wrong prefix; the detail names which |
| `TASK_TRIAL_ITEM_AMBIGUOUS` | More than one item checkpoint qualifies |

A checkpoint without `task_trials` never changes a decision or a deny text. The leg does not throw: an unreadable input or an error leaves today's deny.

The leg is a policy-level control, not a security control. Any process that can write the item checkpoint can enable it.

## Inputs / Outputs

- **Inputs:** the kickoff lines, the item checkpoint, the master plan, `config/orchestration-routing.json`, `config/blast-radius.json`, `config/harness-parity-matrix.json`, the pack manifests, and the usage figures in each delegation's completion notice.
- **Outputs:** slice plans (ignored by Git), one trial record, and one report.
- **Compatibility:** `task_trials` is an unknown top-level key that the checkpoint validators tolerate, as they do `stage_timing`. The portable handoff drops it, so the trial is off after a handoff.

## API / CLI Surface

`scripts/dev-tools/Invoke-TaskTrial.ps1` has three actions:

| Call | Output |
|---|---|
| `-Action Check -Trial parallel\|routine -PlanPath <abs> -CheckpointPath <abs> -TaskId <id>[,<id>]` | JSON: `allowed`, `code`, `detail`, and per task `task_id`, `write_set`, `slice_path`, `model`, `band` |
| `-Action Settle -RecordPath <abs>` | JSON: `merge` (branches in plan order) and `fallback` (`task_id`, `code`, `detail`) |
| `-Action Report -FeatureFolder <abs>` | Markdown report on standard output |

| Exit | Meaning |
|---|---|
| 0 | Proceed. `Settle` also returns 0 when it lists a fallback |
| 1 | A process failed, or `Report` could not read its input |
| 2 | Invalid arguments |
| 3 | The trial is off or refused; the JSON names the code |

- `Check` writes only slice plans, and only when it accepts the tasks.
- `Settle` finds each trial worktree through `git worktree list`. It reads `git status --porcelain` and `git diff --name-only <base>..<trial branch>`. It changes nothing. Paths below `<FEATURE>/evidence/` are exempt from the undeclared-write check.
- `Report` writes nothing.

## Data & State

### Checkpoint

```json
"branch": "feature/example-1",
"task_trials": {
  "parallel_tasks": true,
  "routine_model": true,
  "trial_branches": ["feature/example-1-trial-P2-T3", "feature/example-1-trial-P2-T4"],
  "task_signals": { "P2-T5": { "docs_or_comment_only": true, "concurrency_or_ordering": false } }
}
```

The `task_signals` example is shortened; a real entry holds every catalog signal. The #1337 checkpoint has a top-level `branch` key, but the key is not documented as required. A Trial A run must record it.

### Trial record

The orchestrator writes `<FEATURE>/evidence/other/task-trial.<timestamp>.json` and commits it. It contains no absolute path.

| Key | Content |
|---|---|
| `schema_version`, `issue-num` | `1` and the issue number |
| `trials` | The two flag values |
| `groups[]` | `trial`, `base`, `started_at`, `ended_at`, `tasks[]` |
| `groups[].tasks[]` | `task_id`, `branch`, `head`, `write_set`, `setup_seconds`, `outcome` (`succeeded` or `failed`), `merged`, `fallback_code` |
| `refusals[]` | `trial`, `task_ids`, `code`, `detail` |
| `delegations[]` | `task_ids`, `trial` (`parallel`, `routine`, `both`, or `none`), `model`, `band`, `tokens`, `tool_calls`, `duration_seconds` |
| `suite_runs[]` | `task_id` or `phase`, `suite`, `queue_seconds`, `run_seconds` |

- `delegations` includes the sequential S5 delegations of the same run, so trial and non-trial tasks can be compared. The harness reports the figures in each completion notice.
- A missing figure is `null` and is shown as `not recorded`, never as 0.

### Queue time

- **Phase gates:** `Invoke-PhaseGate.ps1` already reports `queue_seconds` and `run_seconds` for each suite.
- **Executor test runs:** the launcher prints no queue time. Its record `artifacts/test-execution/run-scope.<suite>.json` has `started_utc`, taken after the lock is acquired, and `completed_utc`. The executor reads the clock directly before the call. Queue time is `started_utc` minus that reading, including launcher start-up. The launcher is not changed.
- The next run of the same suite overwrites that record, so the executor copies the figures into its task evidence after each run.
- Exit 75 is a queue timeout and writes no record. The whole wait is then queue time.
- If the clock reading or the record is missing, the value is `not recorded`.

### Report layout

The orchestrator saves the output as `<FEATURE>/evidence/other/task-trial-report.<timestamp>.md`.

1. **Result:** trials enabled, tasks run in each trial, refusals by code.
2. **Time:** S5 time from the stage-timing evidence, time of each group, sum of its executor times, worktree setup, and, in its own row, queue time.
3. **Usage:** one row for each delegation, trial and non-trial, with model, tokens, tool calls, and duration.
4. **Conflicts and fallbacks:** task, code, branch, and head.
5. **Rework:** fallback tasks, and the run's blocking review findings read through `ReviewFinding.psm1`.
6. **Limits:** the statements in `## Constraints & Risks` that affect the comparison.

## Constraints & Risks

- **The machine lock can remove the gain of Trial A.** #1336 measured 431 of the 724 seconds of its concurrent phase gates as launcher queue time. Parallel executors use the same lock.
- **The report does not prove cause.** Trial and non-trial tasks differ in size and content. Blocking findings are counted for the run, not for each task.
- **Few tasks may qualify.** The refusal of shared surfaces and manifests is likely to exclude much harness work.
- **Destinations do not have the command.** It stays in `scripts/dev-tools/` and is not pushed down. The skill section tells the orchestrator to treat a missing command as off.
- **Claude only.** Codex has no equivalent of this trial.
- **Branch hooks are not active during development.** Hooks for isolated agents run `main`'s copies, so Pester tests are the evidence for the gate leg before merge.
- **Errors:** an unreadable or invalid input refuses the trial. An error in the gate leg keeps the deny. An error in the record or report does not stop the run; the orchestrator reports it.

### Owner decisions

| Decision | When |
|---|---|
| Accept the change to the preimplementation gate | Review of this pull request |
| Choose the items for live trials | After merge |
| Adopt, change, or remove each trial | After the reports of live trials |
| Remove leftover trial worktrees and branches | After each trial |

## Implementation Strategy

### New files

- `scripts/dev-tools/TaskTrial.psm1`: pure rules for flags, independence, routine tasks, slices, and settling
- `scripts/dev-tools/TaskTrialRecord.psm1`: pure record parsing and report text
- `scripts/dev-tools/Invoke-TaskTrial.ps1`: file and process access
- `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`: pure predicates with injected worktree-list and checkpoint readers
- Pester tests for each, under `tests/scripts/dev-tools/` and `tests/scripts/claude-hooks/`

### Changed files and copies

| File | Change | Copies |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | One guarded dot-source, one call, one suffix | Claude bundle |
| `claude-customizations/pack-manifests/core.json` | Entry for the new hook file, which also gets a Claude bundle copy | none |
| `.claude/skills/orchestrate/SKILL.md` | One short section | Claude bundle |
| `execution-environment` brief, `## Hook Execution Context` | One bullet for the leg; its maintenance rule applies | `.agents/skills/` is the source; `.claude/skills/` and both bundles must stay byte-identical |

- The new suffix goes directly after `$parallel.DenySuffix`. Existing parity tests require the deny line to end with `+ $receipt.DenySuffix + $release.DenySuffix)`.
- Tests that `task_trials` is tolerated go beside the existing `stage_timing` tolerance tests in Python, PowerShell, and TypeScript.
- **Text growth target:** at most 30 lines in the orchestrate skill and one bullet in the brief, for each copy.
- **Not changed:** settings, permissions, validators, agents, Codex hooks, the launcher, `Invoke-PhaseGate.ps1`, and the batch-budget hooks.
- No new dependency and no new log file.

### Rollout

Both trials ship off. Rollback is to omit the kickoff lines; the leg then has no effect.

## Acceptance Criteria

- [ ] AC-1: Both trials are off by default. Pester unit tests show that an absent `task_trials`, JSON `false`, `null`, a string, a number, and a malformed object each make `Check` exit 3 and call no writer.
- [ ] AC-2: A disabled run behaves as today. Pester gate tests show the same decision with each disabled value as with no key, and the same deny text when the key is absent. A skill contract test shows that the trial section applies only when the key is present.
- [ ] AC-3: Trial A refuses tasks that share a file, a generated output, or a dependency. Pester unit tests cover each Trial A refusal code and one accepted group.
- [ ] AC-4: Trial A refuses a task that exceeds the production-file limit, counting bundle copies. Pester unit tests cover the limit and the first value above it.
- [ ] AC-5: When one executor fails and the other succeeds, `Settle` lists the successful branch for merging and the failed task as a fallback. Pester unit tests with an injected process runner cover this, a dirty worktree, a branch without commits, and an undeclared write.
- [ ] AC-6: A merge conflict falls back to sequential execution without losing committed work. A skill contract test requires the abort, the kept earlier merge, the kept trial branch, and sequential completion, and confirms that the section gives no reset, rebase, forced-push, or branch-deletion command.
- [ ] AC-7: Trial B is never used when a complexity floor signal applies. Pester unit tests read the floor signals from the routing catalog, set each one in turn, and expect `TRIAL_FLOOR_SIGNAL`. Missing, extra, and non-boolean signals are also refused.
- [ ] AC-8: Trial B accepts a routine task only when its resolved model is faster than the normal one. Pester unit tests cover an accepted documentation task, an accepted bundle-copy task, a non-routine task, and a model that is not faster.
- [ ] AC-9: The gate leg allows a Write, a `git -C` commit, and a launcher command in a listed trial worktree when every condition holds. Pester gate tests cover each call type.
- [ ] AC-10: The gate leg keeps the deny when any condition fails. Pester tests negate each condition separately, check the suffix code, and show that a reader error leaves today's deny text.
- [ ] AC-11: Each trial produces a comparison report with time, queue time, usage, conflicts, fallbacks, and rework. Pester unit tests render a record for each trial with trial and non-trial delegations, and show a missing figure as `not recorded`.
- [ ] AC-12: The checkpoint validators accept a checkpoint with `task_trials`. Python, Pester, and Jest tolerance tests cover valid and malformed values.
- [ ] AC-13: Mirrored files match their sources, and the new hook is in the pack manifest. The parity, manifest, and brief contract tests pass.
- [ ] AC-14: The pull request description states the preimplementation gate change. PR-dependent: verified by reading the pull request body after the pull request exists and before the merge.

## Definition of Done

- [ ] Every acceptance criterion is checked with evidence under `<FEATURE>/evidence/`.
- [ ] The full toolchain passes in one clean pass, and coverage meets the repository thresholds.
- [ ] The orchestrate skill, the brief, and all copies are updated.
- [ ] No setting or permission was changed, and no live trial was run.

## Seeded Test Conditions (from potential)

- [ ] Independence rule for shared, generated, and dependent files (AC-3)
- [ ] One executor fails while another succeeds (AC-5)
- [ ] Trial flags on, off, and invalid (AC-1, AC-2)

All tests use injected readers and process runners. They create no temporary files, worktrees, or Git commits.
