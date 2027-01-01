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
- The orchestrator writes `task_trials` only when a kickoff line is present. It never adds the key on resume. A resumed run whose checkpoint already holds the key follows `### Recovery after an interruption`.
- Without the key, the orchestrator does not call the trial command and S5 runs as it does today. The same applies when the plan has no trial candidate: no `[independent]` pair for Trial A and no task with recorded signals for Trial B.
- An epic child, a parallel item, a remediation cycle, and a small-path run are refused.

`Check` and `Slice` identify a supported run from the checkpoint. They refuse with `TRIAL_RUN_NOT_SUPPORTED` unless all of these hold:

| Fact | Required value | Run refused otherwise |
|---|---|---|
| `route_id` and `path_selected` | both the string `large` | small path, remediation, preparation, parallel, epic |
| `epic_mode`; `epic_context` | absent or JSON `false`; absent or `null` | epic child |
| `parallel_mode`; `parallel_slug` | absent or JSON `false`; absent or `null` | parallel item |
| `next_step` | `S5_atomic_execution` | a remediation cycle (`remediation.cycle_N.*`) or any other step |
| `-PlanPath` | the file named by `plan-path` beneath the worktree that holds the checkpoint | a remediation plan |

A parallel child that has not recorded `parallel_mode` cannot be recognized from the checkpoint. The kickoff line is therefore never passed to an epic child or a parallel item.

### Trial A: independence rule

The group has exactly two tasks. `Check` accepts it only when every condition holds:

1. Each task line carries `[independent]` directly after its ID. The planner adds the tag only when the orchestrator asks for it.
2. Both tasks are unchecked, adjacent, and in the same phase. The phase is neither Phase 0 nor the final phase, and every earlier task is checked.
3. Neither task is tagged `[phase-gate]` or `[expect-fail]`.
4. Each task has a well-formed `Context:` block with at least one `Edit` row.
5. The write sets do not overlap under `Get-OverlappingPathPair` of `BlastRadiusConflict.psm1`. Append-only and mergeable paths are not exempt.
6. No `Match` path of one task is in the write set of the other. A `Test` path is part of the write set, so condition 5 covers it.
7. Neither write set contains a generator source, a generated target, a pack manifest, or a shared surface of `config/blast-radius.json`.
8. Each task writes no more than three production files of one kind (Python or PowerShell), counting bundle copies.

A task's **write set** is its `Edit` and `Test` paths, every other repository path in its task text that no `Match` row of the task names, and the bundle copies of those paths. A path named in both an `Edit` and a `Match` row is a write. Paths below the feature folder are left out. The bundle copy of a path is the one that `Get-HarnessBundlePath` of `HarnessGeneration.psm1` returns.

For condition 7:

- A **generator source** is a `generated_from` path of `config/harness-parity-matrix.json` or a path below `scripts/harness-generation/sources/`.
- A **generated target** is a `target_paths` entry of a matrix feature with the disposition `generated`, or the bundle copy of one. The bundle copy of a `native` file, for example the orchestrate skill, is not a generated target.
- A **pack manifest** is a `.json` file below a `pack-manifests/` folder of the bundles.
- A **shared surface** is a path that `Resolve-BlastRadiusSharedSurface` returns. The list names two files below `extensions/`; it does not name the bundles as a whole.

`Check` reports the first failure in this order: flag, run, input, eligibility (conditions 1 to 3), `Context:` block, and then conditions 5 to 8.

Condition 8 exists because the batch-budget exemption needs a checkpoint in the worktree being edited, and a trial worktree has none. The batch-budget hooks are not changed.

The rule reads declared paths only. A dependency that the plan does not declare can be found only later, by the undeclared-write check, the merge, or the phase gate.

### Trial B: routine rule

`Check` accepts a task only when every condition holds:

1. The task is unchecked, is not in Phase 0 or the final phase, and is not tagged `[phase-gate]` or `[expect-fail]`. Every earlier task is checked or is in the same accepted Trial A group. The tasks are in one accepted group when `task_trials.trial_branches` lists the trial branch of each.
2. `task_trials.task_signals["<task id>"]` records a JSON boolean for each signal in `model_policy` of `config/orchestration-routing.json`, with no missing or extra name.
3. No signal that the catalog marks as a floor signal is `true`. The list is read from the catalog and is not copied into code.
4. Its write set, without the paths that only a `Test` row names, is not empty and contains only documentation or only bundle copies. A `Test` row is required in every `Context:` block, so a named existing test does not make a task non-routine. A bundle-copy task names its source in a `Match` row. Documentation is a `.md` file outside `.claude/`, `.agents/`, `.codex/`, `.github/`, the harness-generation sources, and the bundles.
5. Its write set passes condition 7 of Trial A.
6. The model resolved for the task by `Get-ComplexityFloor` and `Resolve-DelegationModel -Agent atomic-executor` is faster than the model resolved for the normal S5 delegation.

For condition 6, the normal model and the Fable policy are the `model` and `fable_policy` of the last `model_routing_receipts` entry with agent `atomic-executor` and phase `S5_atomic_execution`. Without that entry the code is `TRIAL_INPUT_INVALID`. Faster means an earlier position in `model_policy.tier_order`. The band of the task is the floor of its `true` signals.

The conditions are evaluated in the order flag, run, input, 1, 2, 3, 4, 5, 6, and the first failure is reported.

Each trial delegation gets its own `complexity_assessments` and `model_routing_receipts` entry with a task-specific phase such as `S5_atomic_execution:P2-T5`. If the faster executor fails, the normal executor finishes the task, and the record counts it as rework.

A Trial B task runs in the item worktree, unless it is also part of an accepted Trial A group.

### Refusal codes

A refusal always means that the tasks run in sequence on the normal model. It never stops the run.

| Code | Action | Meaning |
|---|---|---|
| `TRIAL_OFF` | Check, Slice | The flag is absent or `false`; for `Slice`, both flags are |
| `TRIAL_FLAG_INVALID` | Check, Slice | The flag or `task_trials` has any other invalid value; for `Slice`, no flag is `true` and one is invalid |
| `TRIAL_RUN_NOT_SUPPORTED` | Check, Slice | Epic child, parallel item, remediation, or small path |
| `TRIAL_INPUT_INVALID` | Check, Slice, Settle | The plan, a `Context:` block, a configuration file, or the record cannot be read or parsed, or the record has no open group |
| `TRIAL_TASK_NOT_ELIGIBLE` | Check, Slice | Wrong group size, missing tag, task state, position, or excluded tag; for `Slice`, an invalid task list |
| `TRIAL_SHARED_FILE` | Check | The write sets overlap |
| `TRIAL_SHARED_OUTPUT` | Check | Generator source, generated target, pack manifest, or shared surface |
| `TRIAL_DEPENDENCY` | Check | One task reads a path that the other writes; a shared test path is `TRIAL_SHARED_FILE` |
| `TRIAL_FILE_LIMIT` | Check | Condition 8 of Trial A fails |
| `TRIAL_SIGNALS_INVALID` | Check | Signals are missing, extra, or not boolean |
| `TRIAL_FLOOR_SIGNAL` | Check | A floor signal is `true` |
| `TRIAL_NOT_ROUTINE` | Check | The task type is not routine, or the model is not faster |
| `TRIAL_EXECUTOR_FAILED` | Settle | The executor failed, left uncommitted changes, or made no commit |
| `TRIAL_UNDECLARED_WRITE` | Settle | The branch changed a path outside its write set |
| `TRIAL_INTERRUPTED` | Settle with `-Resume` | The run was interrupted before this branch was merged |
| `TRIAL_MERGE_CONFLICT` | none; the orchestrator records it | `git merge` exited non-zero |

### Normal tasks around a trial

An executor that receives the master plan runs every task and cannot stop earlier, because `validate-executor-output.ps1` blocks a stop while the advertised plan has an unchecked task. The orchestrator therefore gives the normal executor a **normal slice** for the tasks before and between trials.

`Slice` writes one normal slice for the task IDs in `-TaskId`. It refuses in the order flag, run, input, task list. It accepts the list only when:

1. at least one of the two flags is JSON `true`, so that a disabled run cannot use it;
2. the IDs are consecutive unchecked tasks in plan order. A checked task between them, such as a merged trial task, is passed over, but no unchecked task may be left out;
3. the first ID is the first unchecked task of the plan;
4. no task is in the final phase. The final phase always runs from the master plan.

Phase 0 tasks, `[phase-gate]` tasks, and `[expect-fail]` tasks are allowed. The file is `artifacts/orchestration/task-trials/slice.<first id>.<last id>.md`. It holds the preamble for normal slices (`### Slice preambles`), the heading of each phase, and the verbatim tasks.

The order of S5 in a run with a trial candidate:

1. Run `Slice` for every unchecked task before the next candidate, and delegate the slice to the normal executor in the item worktree. Skip this step when there is no such task.
2. After the run returns successfully, the orchestrator marks the tasks of the slice `[x]` in the master plan and commits. The executor does not edit the master plan.
3. Run the trial. Tasks that were refused or fell back are normal tasks again and join the next slice.
4. Repeat for the next candidate. When no candidate is left, delegate the master plan itself to the normal executor, which runs every remaining task, as today.

If a slice run does not return successfully, only the tasks that are `[x]` in the slice and committed are marked in the master plan. The others stay normal tasks.

**Phase gates.** A trial never starts while an earlier phase gate is open. The slice run ends only when each of its phase gates is closed, including one that ran concurrently, because its checkbox must be `[x]`. Before `Check`, the orchestrator also requires `Invoke-PhaseGate.ps1 check` to exit 0. `Check` refuses when any earlier task, including a `[phase-gate]` task, is unchecked.

### Trial A sequence and fallback

The orchestrator main session performs these steps. `<item>` and `<trial>` are absolute worktree paths.

1. Confirm that the item worktree is clean and that earlier phase gates are closed. Run `Check`. On any non-zero exit, the tasks are normal tasks.
2. Read the base commit with `git -C <item> rev-parse HEAD`. Write the trial record with the base, both trial branches, and `null` outcomes, and commit it. Nothing is created or delegated before this commit.
3. Write both branch names to `task_trials.trial_branches`.
4. For each task: `git -C <item> worktree add -b <item branch>-trial-<task id> <trial> <base>`. If this fails for either task, delegate neither, record both as `TRIAL_EXECUTOR_FAILED`, and go to step 9.
5. Delegate both tasks at the same time, each with its slice plan. Each executor commits on its own branch.
6. Wait until both executors have finished. Write each outcome and head to the record, commit it, and run `Settle`. It lists the branches that can be merged. On a non-zero exit, merge nothing and go to step 9.
7. Merge the listed branches in plan order: `git -C <item> merge --no-ff --no-edit <trial branch>`.
8. On any non-zero exit, run `git -C <item> merge --abort` only when `git -C <item> rev-parse -q --verify MERGE_HEAD` succeeds, and merge no further branch. That task and any later one fall back. An earlier merge stays.
9. Mark each merged task, and no other, `[x]` in the master plan. Complete the group in the record with `merged`, `fallback_code`, and `ended_at`. Commit both files.
10. Set `trial_branches` to `[]`, which closes the gate leg.
11. Continue with `### Normal tasks around a trial`. The phase gate then tests the merged result.

### Recovery after an interruption

A group is open while its `ended_at` is `null`. Because the record is committed before any worktree exists, recovery also works when no trial worktree or branch was created.

When a resumed run has an open Trial A group:

1. Confirm that no trial executor is still running. Wait for one that is.
2. Run `Settle -Resume`. It changes nothing. It reports `merge_in_progress` when `MERGE_HEAD` exists in the item worktree, and the orchestrator then runs `git -C <item> merge --abort` before any other work.
3. `Settle` decides from Git which tasks are merged, not from the record. A branch counts as merged only when its head is an ancestor of the item `HEAD` and it has at least one commit after the base. A branch that does not exist is not merged.
4. Every task that is not merged becomes a fallback with `TRIAL_INTERRUPTED`, whatever its recorded outcome. `-Resume` lists no branch for merging.
5. Perform steps 9 to 11 of the sequence above.

An interrupted normal slice or Trial B slice needs no `Settle` call. The tasks that are `[x]` in the slice and committed are marked in the master plan, and the others become normal tasks. An open Trial B group is closed in the record.

Rules that protect committed work:

- A failed task does not prevent the merge of the other task.
- The sequence uses no reset, rebase, forced push, or branch deletion.
- Commits that are not merged stay on their trial branch. The record names the branch and its head.
- Trial worktrees remain until the owner runs `cleanup-merged-worktrees`.

A merge without a conflict does not prove that the combined code is correct. The phase gate tests the combined result, and a failure there is fixed as it is today.

### Trial delegations

Each Trial A prompt contains:

- `branch: <item branch>` as its only `branch:` label, and the canonical issue line;
- the trial worktree, by absolute path, as the place for every edit and commit;
- the slice plan as an absolute `plan-path`;
- the instruction to issue one command for each call, to use `git -C <trial>` and the absolute launcher path, to name evidence files by task, and not to edit the master plan or any acceptance criterion.

The trial branch must be named without a `branch:` label, because a second label makes the target ambiguous for `Resolve-HookTargetWorktree`. The text `Trial branch: x` also counts as a label.

Findings from the code for this form:

| Check | Result |
|---|---|
| Model-routing gate | Resolves the item worktree through `Resolve-WorktreeItemTargetByBranch` and reads its receipts |
| Preimplementation gate, delegation | Uses the same item checkpoint; no new leg is needed |
| `validate-executor-output.ps1` | An absolute `plan-path` is evaluated first and is read in the registered worktree that contains it |

A **trial slice** holds the verbatim task text and `Context:` rows of one task. `Check` writes it as `artifacts/orchestration/task-trials/slice.<task id>.md` in the item worktree, which Git ignores. Every checkbox in a slice must be checked for the stop hook to pass.

A Trial B task also runs from a trial slice, with the item worktree as its place of work. After it succeeds, the orchestrator marks the task `[x]` in the master plan and commits.

### Slice preambles

The executor contract does not require Phase 0 or final QA tasks in a plan, but it tells the executor to meet the plan's final QA criteria, to check off acceptance criteria, and to return an `AC Status Summary`. Each slice therefore starts with a fixed preamble, and the delegation prompt repeats it. Both kinds state:

- The slice is an extract of the named master plan, which has passed preflight. This is an execution run, not a preflight run.
- The executor stops after the tasks of the slice. It checks them off in the slice and edits neither the master plan nor any acceptance criterion. Evidence goes to the master plan's feature folder in the worktree where the run works.
- Final QA and the acceptance-criteria check-off belong to the master plan and are not part of this run.
- The final report carries the slice `plan-path`, the commands with PASS or FAIL for each language, and an `AC Status Summary` that reports every criterion as unchanged.

The kinds differ in one statement:

| Kind | Statement |
|---|---|
| Trial slice | Phase 0 and the phase gates are not part of this run. The task's own check is. |
| Normal slice | Each listed task is carried out in full, including Phase 0 and phase-gate tasks. A phase gate covers all tasks of its phase in the master plan, including tasks that ran outside this slice. Each phase gate, including a concurrent one, is closed before the run ends. |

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
4. A command is one simple command that is fully attributed to W, as defined below.

**Attribution (condition 4).** `Get-OrchestrationGateCommandTargetOperand` returns only the paths that a command names, so it does not report a second segment that runs in the session root. The leg therefore checks the raw command itself and declines text that the shell and a word reader could split differently.

**Plain-text rule.** A command is read only when all of these hold:

1. It has no control character, and so no line break, and no backslash, backtick, or `$`, in or out of quotes.
2. Outside quotes it has only ASCII letters, digits, spaces, and the characters `_ . / : = @ , + % -`.
3. Every quote is closed, and a double-quoted part has no `!`.

Any other character inside quotes, such as `<`, `>`, or a non-ASCII letter, is text. A chained, piped, or substituted command, and a shell payload, is therefore declined, even when every part names W. The executor can issue one command for each call. A commit message of several lines needs `git -C <path> commit -F <file>`. The command must have one of these forms, where `<path>` is absolute and lies in W:

| Form | Requirement |
|---|---|
| `git -C <path> add …` or `git -C <path> commit …` | `git` is the first word, and `-C <path>` is its only global option |
| `sh <path> <suite> …` | `<path>` is the `run-test-suite.sh` launcher of W |
| `poetry -C <path> run …` or `poetry --directory <path> run …` | no other option before `run`, and the next word is `black`, `ruff`, or `pyright` |
| `npm --prefix <path> run …` | no other npm option before `run` or after it; the words after `--` belong to the script |

The last three forms may follow `env -u VIRTUAL_ENV`. No other prefix or variable assignment is accepted. `npx --prefix` is not accepted, because it does not change the working directory. Any other command is declined.

**Operand rule.** In every form, an operand is declined when it has a `..` segment or an absolute path outside W, whether it is quoted or not. A path can start at the beginning of an operand or later in it, for example after `=`, `,`, or a space, or after the letters of a one-hyphen option. An unclear case is declined: `-osub/x` is, and `-o sub/x` is the accepted spelling. Only the value of `-m`, `--message`, `-F`, or `--file` of `git commit` is not an operand, and only before a `--` word.

W is the worktree whose checkpoint the gate already tried to read:

| Call | W |
|---|---|
| Write or Edit | The registered worktree that contains the absolute `file_path`; a relative path means the session root |
| `git -C <path> …` | The worktree of `<path>`; absolute operands in another worktree make the target ambiguous |
| Launcher | The worktree of the absolute `run-test-suite.sh` path; a relative path means the session root |
| `poetry -C`, `poetry --directory`, or `npm --prefix` | The worktree of the option's path |

An ambiguous or underivable target is denied before the leg, as today.

In every other case the decision and deny text stay the same, with one exception. When W's branch is recognizable as a trial branch of a live item checkpoint with `task_trials`, the leg appends ` Task trial leg not applied: <CODE>: <detail>`:

| Code | Meaning |
|---|---|
| `TASK_TRIAL_CHECKPOINT_PRESENT` | W holds its own checkpoint |
| `TASK_TRIAL_ITEM_NOT_ELIGIBLE` | The item is not ready, the flag is not `true`, or the branch is not listed or has the wrong prefix; the detail names which |
| `TASK_TRIAL_ITEM_AMBIGUOUS` | More than one item checkpoint qualifies |
| `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED` | Conditions 1 to 3 hold, but condition 4 does not; the detail asks for one command in an accepted form |

A branch is recognizable when a live item checkpoint with a `task_trials` object lists it in `trial_branches` or when it starts with that checkpoint's `branch` followed by `-trial-`.

The leg reads W's branch first. When that name does not contain `-trial-`, it lists no worktree and reads no checkpoint. A listed branch without `-trial-` therefore keeps today's deny text, because condition 3 can never hold for it. Worktrees that Git reports as prunable, and W itself, are not item candidates.

A checkpoint without `task_trials` never changes a decision or a deny text. The leg does not throw: an unreadable input or an error leaves today's deny.

The leg is a policy-level control, not a security control. Any process that can write the item checkpoint can enable it.

## Inputs / Outputs

- **Inputs:** the kickoff lines, the item checkpoint, the master plan, `config/orchestration-routing.json`, `config/blast-radius.json`, `config/harness-parity-matrix.json`, the pack manifests, and the usage figures in each delegation's completion notice.
- **Outputs:** slice plans (ignored by Git), one trial record, and one report.
- **Compatibility:** `task_trials` is an unknown top-level key that the checkpoint validators tolerate, as they do `stage_timing`. The portable handoff drops it, so the trial is off after a handoff.

## API / CLI Surface

`scripts/dev-tools/Invoke-TaskTrial.ps1` has four actions:

| Call | Output |
|---|---|
| `-Action Check -Trial parallel\|routine -PlanPath <abs> -CheckpointPath <abs> -TaskId <id>[,<id>]` | JSON: `allowed`, `code`, `detail`, `next`, and per task `task_id`, `branch`, `write_set`, `slice_path`, `model`, `band` |
| `-Action Slice -PlanPath <abs> -CheckpointPath <abs> -TaskId <id>[,<id>…]` | JSON: `allowed`, `code`, `detail`, `next`, `slice_path`, `task_ids` |
| `-Action Settle -RecordPath <abs> [-Resume]` | JSON: `merged` (task IDs), `merge` (branches in plan order), `fallback` (`task_id`, `code`, `detail`), `merge_in_progress`, `next` |
| `-Action Report -FeatureFolder <abs>` | Markdown report on standard output |

`next` is an ordered list of steps for the orchestrator, with the actual task IDs, branch names, and Git commands. It carries the detail that the skill section leaves out:

| Result | Steps in `next` |
|---|---|
| `Check` accepted, Trial A | Steps 2 to 6 of the sequence |
| `Check` accepted, Trial B | Write the record, delegate the slice with the returned model, mark the task, close the group |
| `Check` or `Slice` refused | Treat the tasks as normal tasks |
| `Slice` accepted | Delegate the slice, mark its tasks in the master plan, commit |
| `Settle` | The abort of a merge in progress when there is one, each merge with its rule for a non-zero exit, and steps 9 to 11 |

No step in `next` contains a reset, rebase, forced push, or branch deletion.

| Exit | Meaning |
|---|---|
| 0 | Proceed. `Settle` also returns 0 when it lists a fallback |
| 1 | A process failed, or `Report` could not read its input |
| 2 | Invalid arguments |
| 3 | The trial is off or refused, or `Settle` cannot use the record; the JSON names the code and detail |

- `Check` and `Slice` write only slice plans, and only when they accept the tasks.
- `Settle` takes the last `parallel` group of the record that is open. It finds each trial worktree through `git worktree list`. It reads `git status --porcelain`, `git diff --name-only --no-renames <base>..<trial branch>`, the commit count after the base, `git merge-base --is-ancestor`, and `git rev-parse -q --verify` for the branch and `MERGE_HEAD`. Without `-q`, a missing name exits 128. It looks up the branch first and runs no other command for a branch that does not exist. An exit code of 1 from the last two commands is an answer, not a failure. It changes nothing. It runs Git in the worktree that holds the record, except that `git status` runs in the trial worktree. A `null` outcome counts as a failed executor. A branch that is already merged is listed in `merged` only. Paths below `<FEATURE>/evidence/` are exempt from the undeclared-write check.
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

The `task_signals` example is shortened; a real entry holds every catalog signal. The #1337 checkpoint has a top-level `branch` key, but the key is not documented as required. A Trial A run must record it; without it, `Check` refuses Trial A with `TRIAL_INPUT_INVALID`.

### Trial record

The orchestrator writes `<FEATURE>/evidence/other/task-trial.<timestamp>.json` before the first trial delegation, updates the same file, and commits each update. It contains no absolute path.

| Key | Content |
|---|---|
| `schema_version`, `issue-num` | `1` and the issue number |
| `trials` | The two flag values |
| `groups[]` | `trial`, `base`, `started_at`, `ended_at` (`null` while the group is open), `tasks[]` |
| `groups[].tasks[]` | `task_id`, `branch` (`null` for Trial B), `head`, `write_set`, `setup_seconds`, `outcome` (`succeeded`, `failed`, or `null` while it is unknown), `merged`, `fallback_code` |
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
2. **Time:** S5 time from the stage-timing evidence (`not recorded` until that file is written before the merge), time of each group, sum of its executor times, worktree setup, and, in its own row, queue time.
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

- `scripts/dev-tools/TaskTrialPlan.psm1`: pure plan parsing, write sets, both kinds of slice, and the `next` steps
- `scripts/dev-tools/TaskTrial.psm1`: pure rules for flags, supported runs, normal slices, independence, and routine tasks
- `scripts/dev-tools/TaskTrialRecord.psm1`: pure record parsing, settling, and report text
- `scripts/dev-tools/Invoke-TaskTrial.ps1`: file and process access
- `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`: pure predicates; the worktree list, branch, and checkpoint reads go through the gate's existing reader functions, which tests mock
- Pester tests for each, under `tests/scripts/dev-tools/` and `tests/scripts/claude-hooks/`

### Changed files and copies

| File | Change | Copies |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | One guarded dot-source, one call, one suffix | Claude bundle |
| `claude-customizations/pack-manifests/core.json` | Entry for the new hook file, which also gets a Claude bundle copy | none |
| `.claude/skills/orchestrate/SKILL.md` | One short section | Claude bundle |
| `execution-environment` brief, `## Hook Execution Context` | One bullet for the leg; its maintenance rule applies | `.agents/skills/` is the source. `Invoke-HarnessGeneration.ps1 -Surface skills` writes `.claude/skills/` and its bundle copy; the Codex bundle copy is copied by hand. All four stay byte-identical |

- The new suffix goes directly after `$parallel.DenySuffix`. Existing parity tests require the deny line to end with `+ $receipt.DenySuffix + $release.DenySuffix)`.
- `enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1` asserts that the gate reads no HEAD branch when a checkpoint exists. The new leg reads one, so that suite mocks the new leg as not applicable, as it already does for the records-only leg.
- Tests that `task_trials` is tolerated go beside the existing `stage_timing` tolerance tests in Python, PowerShell, and TypeScript.
- **Text growth target:** at most 30 lines in the orchestrate skill and one bullet in the brief, for each copy.
- **Not changed:** settings, permissions, validators, agents, Codex hooks, the launcher, `Invoke-PhaseGate.ps1`, and the batch-budget hooks.
- No new dependency and no new log file.

### Rollout

Both trials ship off. Rollback is to omit the kickoff lines; the leg then has no effect.

## Acceptance Criteria

- [x] AC-1: Both trials are off by default. Pester unit tests show that an absent `task_trials`, JSON `false`, `null`, a string, a number, and a malformed object each make `Check` and `Slice` exit 3 and call no writer.
- [x] AC-2: A disabled run behaves as today. Pester gate tests show the same decision with each disabled value as with no key, and the same deny text when the key is absent. A skill contract test shows that the trial section applies only when the key is present.
- [x] AC-3: Trial A refuses tasks that share a file, a generated output, or a dependency. Pester unit tests cover each Trial A refusal code and one accepted group.
- [x] AC-4: Trial A refuses a task that exceeds the production-file limit, counting bundle copies. Pester unit tests cover the limit and the first value above it.
- [x] AC-5: When one executor fails and the other succeeds, `Settle` lists the successful branch for merging and the failed task as a fallback. Pester unit tests with an injected process runner cover this, a dirty worktree, a branch without commits, and an undeclared write.
- [x] AC-6: A failed merge or an interruption falls back to sequential execution without losing committed work. A skill contract test requires the conditional abort, the kept earlier merge, the kept trial branch, sequential completion, and the recovery rules, and confirms that the section gives no reset, rebase, forced-push, or branch-deletion command. Pester unit tests show that `Settle -Resume` decides merged tasks from Git, and that it works when no worktree or branch exists.
- [x] AC-7: Trial B is never used when a complexity floor signal applies. Pester unit tests read the floor signals from the routing catalog, set each one in turn, and expect `TRIAL_FLOOR_SIGNAL`. Missing, extra, and non-boolean signals are also refused.
- [x] AC-8: Trial B accepts a routine task only when its resolved model is faster than the normal one. Pester unit tests cover an accepted documentation task, an accepted bundle-copy task, a non-routine task, and a model that is not faster.
- [x] AC-9: The gate leg allows a Write, a `git -C` commit, and a launcher command in a listed trial worktree when every condition holds. Pester gate tests cover each call type.
- [x] AC-10: The gate leg keeps the deny when any condition fails. Pester tests negate each condition separately, check the suffix code, and show that a reader error leaves today's deny text. They deny a command chained with a session-root segment in each order.
- [x] AC-11: Each trial produces a comparison report with time, queue time, usage, conflicts, fallbacks, and rework. Pester unit tests render a record for each trial with trial and non-trial delegations, and show a missing figure as `not recorded`.
- [x] AC-12: The checkpoint validators accept a checkpoint with `task_trials`. Python, Pester, and Jest tolerance tests cover valid and malformed values.
- [x] AC-13: Mirrored files match their sources, and the new hook is in the pack manifest. The parity, manifest, and brief contract tests pass.
- [x] AC-14: The pull request description states the preimplementation gate change. PR-dependent: verified by reading the pull request body after the pull request exists and before the merge.
- [x] AC-15: Normal tasks before and between trials run from their own slice, and a trial starts only after every earlier task and phase gate is closed. Pester unit tests cover the accepted and refused task lists and the preamble of each kind of slice. A skill contract test requires the order, the check-off by the orchestrator, and the master plan for the remaining tasks.

## Definition of Done

- [x] Every acceptance criterion is checked with evidence under `<FEATURE>/evidence/`.
- [x] The full toolchain passes in one clean pass, and coverage meets the repository thresholds.
- [x] The orchestrate skill, the brief, and all copies are updated.
- [x] No setting or permission was changed, and no live trial was run.

## Seeded Test Conditions (from potential)

- [x] Independence rule for shared, generated, and dependent files (AC-3)
- [x] One executor fails while another succeeds (AC-5)
- [x] Trial flags on, off, and invalid (AC-1, AC-2)

All tests use injected readers and process runners. They create no temporary files, worktrees, or Git commits.
