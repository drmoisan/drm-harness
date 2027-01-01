# parallel-task-and-model-trials - Plan

- **Issue:** #1337
- **Owner:** drmoisan, **Last Updated:** 2027-01-01T06-26
- **Status:** Ready for preflight
- **Work Mode:** full-feature, base branch `main`

## Required References

- Requirements: `spec.md` (AC-1 to AC-15) and `user-story.md` in this folder. The spec governs over the research.
- Policy: the order in the `policy-compliance-order` skill. Environment facts: the `execution-environment` skill.
- `<FEATURE>` is `.dev/active/1337-parallel-task-and-model-trials`. `SCRATCH` is `<session scratchpad>/issue-1337/`; every helper script and scratch file goes there, and evidence records the token, not a host path.

## Rules for Every Task

- Commit each task after its task check, and push after each phase gate. A phase gate passes on one clean pass of stages 1 to 6, with the direct dot-folder checks stated in its evidence. Task-check evidence is `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`.
- **Static checks below dot folders.** On this host the repository format and analyzer runs skip `.claude/` and `.codex/`, because `PoshQC.FileDiscovery.psm1` lists files without `-Force`. For each changed PowerShell file below those folders, run `Invoke-ScriptAnalyzer` with the repository settings and the formatter in check form directly on the file, and state this in the evidence. Do not change that module.
- **PowerShell.** Use an ordinal `Dictionary[string, object]` where keys are case-sensitive; do not use `[hashtable]::new(...)`. Test JSON booleans with `-is [bool]`. Accept the `DateTime` values that `ConvertFrom-Json` makes from date strings. Add no suppression. The blast-radius modules import each other with `-Force`, and loading `BlastRadiusConfig.psm1` or `BlastRadiusConflict.psm1` removes an earlier import of `BlastRadiusExtraction.psm1`. Each new module imports what it calls, `BlastRadiusExtraction.psm1` after the other two.
- **Tests.** Use in-memory text, mocks, and injected readers, writers, and process runners. Create no temporary file, worktree, or Git commit.
- **Scope.** No live trial, no permission, settings, validator, agent, Codex hook, launcher, or batch-budget change, and no new dependency.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baselines

- [x] [P0-T1] Record the static baselines for PowerShell, Python, and TypeScript in `<FEATURE>/evidence/baseline/static-baseline.<timestamp>.md`
  - Acceptance: the artifact holds, for each format, lint, and type-check step, the command, exit code, and finding count. It includes the direct analyzer and formatter results for the gate file, as `## Rules for Every Task` requires.
- [x] [P0-T2] Record the `Phase 0 baseline` of the four suites in `<FEATURE>/evidence/baseline/ci-baseline.<timestamp>.md` and `<FEATURE>/evidence/baseline/jest-baseline.<timestamp>.md`
  - `pester` and `pytest`: `Invoke-TestCadence.ps1 baseline` on the merge base of `origin/main` and `HEAD`. Only a `local-fallback` result permits one local run, with its reason code.
  - `jest` and `jest-extension`: one local coverage run each, because the root Jest configuration and the extension configuration both match the new test below `extensions/drm-harness/test/`.
  - Acceptance: the first artifact covers `pester` and `pytest`, and the second covers the other two. Each records pass and fail counts, repository-wide coverage, and elapsed seconds, and states that the new files have no pre-change figures.

### Phase 1 — Trial Rules

- [ ] [P1-T1] Create `scripts/dev-tools/TaskTrialPlan.psm1`, the pure plan reader, with its tests
  - Context:
    - Edit: `scripts/dev-tools/TaskTrialPlan.psm1` | `ConvertFrom-TaskTrialPlan, Get-TaskTrialWriteSet, Format-TaskTrialSlice, Get-TaskTrialNextStep`
    - Match: `scripts/harness-generation/HarnessGeneration.psm1` | `Get-HarnessBundlePath`
    - Match: `.claude/lib/blast-radius/BlastRadiusExtraction.psm1` | `Get-PathFromLine`
    - Test: `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | `Describe 'TaskTrialPlan'`
  - Behavior: returns each task in order with its ID, phase, checked state, leading tags, verbatim text, and `Context:` rows, and marks a missing or malformed block. It ignores fenced text. `Get-PathFromLine` returns no folder path, and a root-level file only when `-RootSurface` names it, so the reader takes `Edit` and `Test` paths from the rows, passes the root surfaces of `config/blast-radius.json`, and adds folder paths that end in `/`. The write set follows the definition in the spec section "Trial A: independence rule". The formatter writes both kinds of slice, each with its own preamble from the spec section "Slice preambles", which also tells the executor to read the master plan for the rules, definitions, and inventory rows of the listed tasks, a heading for each phase, and the verbatim tasks. `Get-TaskTrialNextStep` returns the `next` steps of the spec section "API / CLI Surface" for each result, with the actual IDs, branches, and commands.
  - Acceptance: every P1-T1 row of the inventory passes, and the file is below the 500-line guidance.
- [ ] [P1-T2] Create `scripts/dev-tools/TaskTrial.psm1` with the flag, run, normal slice, and Trial A rules, with their tests
  - Context:
    - Edit: `scripts/dev-tools/TaskTrial.psm1` | `Get-TaskTrialFlagDecision, Get-TaskTrialRunDecision, Get-TaskTrialSliceDecision, Get-TaskTrialParallelDecision`
    - Match: `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | `Get-OverlappingPathPair`
    - Match: `.claude/lib/blast-radius/BlastRadiusConfig.psm1` | `Resolve-BlastRadiusSharedSurface`
    - Match: `config/harness-parity-matrix.json` | `features[].target_paths and generated_from`
    - Test: `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | `Describe 'TaskTrial parallel rules'`
  - Behavior: each function returns `allowed`, `code`, and `detail`. The order of evaluation and the run facts are those of the spec. The slice decision applies the four conditions of the spec section "Normal tasks around a trial". Inputs are parsed objects; the module reads no file.
  - Acceptance: every P1-T2 row of the inventory passes, each refusal test asserts its exact code, and the accepted group returns both write sets.
- [ ] [P1-T3] Add the Trial B rule to `scripts/dev-tools/TaskTrial.psm1`, with its tests
  - Context:
    - Edit: `scripts/dev-tools/TaskTrial.psm1` | `Get-TaskTrialRoutineDecision`
    - Match: `.claude/lib/model-routing/ModelRouting.psm1` | `Get-ComplexityFloor, Resolve-DelegationModel`
    - Match: `config/orchestration-routing.json` | `model_policy (complexity.signals, tier_order)`
    - Test: `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | `Describe 'TaskTrial routine rules'`
  - Behavior: reads the signal names, the floor flags, and the tier order from the parsed catalog and lists none of them in code. The normal model and the Fable policy come from the last S5 `atomic-executor` receipt.
  - Acceptance: every P1-T3 row of the inventory passes. The floor-signal test takes its cases from the repository catalog and asserts that it found at least one. The bundle-copy test uses the repository configuration files, which shows that AC-8 is reachable.
- [ ] [P1-T4] [phase-gate] Run the phase gate over the union of the phase's test selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`

### Phase 2 — Settlement, Report, and Command

- [ ] [P2-T1] Create `scripts/dev-tools/TaskTrialRecord.psm1` with the record reader and the settlement rule, with their tests
  - Context:
    - Edit: `scripts/dev-tools/TaskTrialRecord.psm1` | `ConvertFrom-TaskTrialRecord, Get-TaskTrialSettlement`
    - Test: `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | `Describe 'TaskTrialRecord settlement'`
  - Behavior: the settlement takes the last open Trial A group of the record and, for each branch, whether it exists, its status text, changed paths, commit count after the base, and whether its head is an ancestor of the item `HEAD`. It returns `merged`, `merge` in plan order, and `fallback` with `task_id`, `code`, and `detail`. Only the Git facts decide `merged`. With resume set, `merge` is empty and every other task falls back with `TRIAL_INTERRUPTED`. An invalid record, or one without an open group, gives `TRIAL_INPUT_INVALID`.
  - Acceptance: every P2-T1 row of the inventory passes.
- [ ] [P2-T2] Add the report to `scripts/dev-tools/TaskTrialRecord.psm1`, with its tests
  - Context:
    - Edit: `scripts/dev-tools/TaskTrialRecord.psm1` | `Format-TaskTrialReport`
    - Match: `scripts/dev-tools/StageTiming.psm1` | `Get-StageTimingSummary`
    - Match: `scripts/dev-tools/ReviewFinding.psm1` | `Get-ReviewFindingSet`
    - Test: `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | `Describe 'TaskTrialRecord report'`
  - Behavior: writes the six sections of the spec section "Report layout" in order. Every missing figure is `not recorded`. A total that includes a missing figure is also `not recorded`.
  - Acceptance: every P2-T2 row of the inventory passes.
- [ ] [P2-T3] Create `scripts/dev-tools/Invoke-TaskTrial.ps1`, the command for `Check`, `Slice`, `Settle`, and `Report`, with its tests
  - Context:
    - Edit: `scripts/dev-tools/Invoke-TaskTrial.ps1` | `Invoke-TaskTrialEntry`
    - Match: `scripts/dev-tools/Get-ReviewFindingReport.ps1` | `exit codes and import form`
    - Test: `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | `Describe 'Invoke-TaskTrial'`
  - Behavior: the entry function takes an injected file reader, file writer, and process runner; dot-sourcing the script runs nothing. `Check` and `Slice` write slices only after acceptance, below `artifacts/orchestration/task-trials/` in the worktree that holds the checkpoint. `Settle`, with or without `-Resume`, runs only the read commands that the spec section "API / CLI Surface" lists, in the worktree that holds the record, except `git status`, which runs in the trial worktree. `rev-parse` uses `-q --verify`, because a missing name otherwise exits 128. An exit code of 1 from it and from `merge-base --is-ancestor` is an answer. A missing branch gets no further command. `Settle` exits 3 with `TRIAL_INPUT_INVALID` when it cannot use the record. The diff call adds `--no-renames`, so that the old path of a rename is checked against the write set. `Report` writes only to standard output.
  - Acceptance: every P2-T3 row of the inventory passes, including one test for each exit code from 0 to 3.
- [ ] [P2-T4] [phase-gate] Run the phase gate over the union of the phase's test selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`

### Phase 3 — Gate Leg, Instructions, and Tolerance

- [ ] [P3-T1] Create `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` and call it from the gate, with the bundle copies, the manifest entry, and the tests
  - Context:
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Get-OrchestrationTaskTrialResult`
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | `Invoke-OrchestrationPreimplementationGateDecision`
    - Edit: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1`
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1` | `BeforeAll`
    - Match: `.claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1` | `Get-OrchestrationReleaseReceiptResult`
    - Match: `.claude/hooks/hook-command-payload.ps1` | `Read-CommandLineInvocationSegment`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `Describe 'Task trial leg'`
  - Leg: parameters `FilePath`, `Command`, and `CheckpointPath`; result `Allowed` and `DenySuffix`. It declines with an empty suffix for a delegation, a blank checkpoint path, or a branch without `-trial-`, before it lists worktrees. It reads through `Get-OrchestrationGateBookkeepingWorktreeRoot`, `Get-EpicScopeWorktreeHeadBranch`, `Get-OrchestrationCleanupListingRecord`, `Get-WorktreeRunCheckpointPath`, and `Get-WorktreeRunCheckpointText`. An error is caught, written with `Write-Debug`, and declines with an empty suffix.
  - Command attribution: after conditions 1 to 3, a command must meet condition 4 of the spec section "Preimplementation gate leg". The leg reads it with the existing `Read-CommandLineInvocationSegment` and accepts exactly one record in one of the four forms, so that a second segment in the session root cannot pass. The launcher form without `env` gives one record that is marked opaque, which is expected. The value of `-m` or `-F` of `git commit` is neither a redirection nor an operand, so a quoted message with `<` and a message file below `SCRATCH` are accepted. Every other command declines with `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED`. The leg adds no parser of its own.
  - Gate: one guarded dot-source beside the parallel-records one, one call directly after `Get-OrchestrationParallelRecordsResult`, and `$trial.DenySuffix` directly after `$parallel.DenySuffix`. No function is added to the gate file.
  - New suite: it registers the gate's checkpoint seams with `Register-EpicStateBaselineMock` and has an `Invoke-EpicStateInterceptionProbe` test, because `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` requires both of every suite that loads the gate.
  - Existing tests. Updated: the ParallelRecords suite, whose test "(e)" asserts that the HEAD branch is not read; mock the new leg as not applicable in `BeforeAll`, as for the records-only leg. Unchanged, and must pass: `release-pull-request.Parity.Tests.ps1`, `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`, `enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1`, `hook-release-allowance-context.Parity.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, the other gate suites, and the two push-down manifest suites named in the inventory.
  - Acceptance: every P3-T1 row of the inventory passes, and both hook files are byte-identical to their bundle copies.
- [ ] [P3-T2] Add one task trial bullet to `## Hook Execution Context` of `.agents/skills/execution-environment/SKILL.md` and update the three copies
  - The bullet follows the parallel records bullet. It names the leg file and function, its place in the gate, the conditions, the rule that a command is one simple command in one of the four accepted forms, the four codes, the unchanged cases, and that Codex has no equivalent.
  - Run `Invoke-HarnessGeneration.ps1 -Surface skills` for the `.claude/` copy and its bundle copy, and copy the file to the Codex bundle. Restore no unrelated file; if the generator changes one, stop and report it.
  - Acceptance: `test_brief_copies_are_byte_identical` and the other tests of `test_execution_environment_brief_contracts.py` pass, `Invoke-HarnessGeneration.ps1 -Check` reports no drift, and the other suites that read the brief pass: the Parity suites for the release pull request, release merge, release allowance, operands, classify, and foreign legs, and the wording suites under `tests/scripts/claude-runtime/`.
- [ ] [P3-T3] Add the section `## Task Trials (issue #1337)` to `.claude/skills/orchestrate/SKILL.md` and its bundle copy, with `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1`
  - Context:
    - Edit: `.claude/skills/orchestrate/SKILL.md` | `## Task Trials (issue #1337)`
    - Edit: `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` | `## Task Trials (issue #1337)`
    - Test: `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | `Describe 'Task trial skill contract'`
  - The section goes between `## Task Commit Cadence (issue #1274)` and `## Gate Denial Recording (issue #1274)` and has at most 30 lines. It states:
    - the two kickoff lines and keys; that the section applies only when the checkpoint holds the key, that the key is never added on resume, and that it never applies to an epic child or a parallel item; and that a missing command means off;
    - the order of S5: a normal slice before each trial, the check-off and commit by the orchestrator after each successful run, the closed earlier phase gates before `Check`, and the master plan after the last trial;
    - the Trial A sequence in short form, with the record commit before any worktree, the conditional merge abort, and the fallback. The steps in detail come from the `next` field of the command output;
    - the prompt content and its single `branch:` label, one command for each call, and the routing entries for each trial task;
    - the record, queue-time, and report steps, and the recovery: no running executor, `Settle -Resume`, the abort of a merge in progress, and fallbacks for unmerged tasks.
  - It points to the command help for schemas and codes.
  - Existing tests that read this skill stay unchanged and must pass: `StageTimingDocumentation.Tests.ps1`, `child-worktree-resume-recovery-skill-contract.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, `risk-scaled-route-contract.Tests.ps1`, `additive-index-wiring.test.ts`, and the Python suites that name the file. Use none of the swept cadence phrases.
  - Acceptance: every P3-T3 row of the inventory passes, and both copies are byte-identical.
- [ ] [P3-T4] Add tolerance tests for the checkpoint key `task_trials`: `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` and its Pester and Jest siblings
  - Context:
    - Edit: `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` | `test_python_validation_ignores_task_trials`
    - Edit: `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1` | `Describe 'Orchestrator-state task_trials tolerated key'`
    - Edit: `extensions/drm-harness/test/lib/validate/orchestrator-state-task-trials.test.ts` | `orchestrator-state task_trials tolerated key`
    - Match: `tests/scripts/dev_tools/test_stage_timing_checkpoint_key.py` | `test_python_plain_validation_ignores_stage_timing`
    - Match: `extensions/drm-harness/test/lib/validate/orchestrator-state-stage-timing.test.ts` | `checkpointText`
    - Test: `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` | `test_control_missing_required_key_is_still_reported_with_task_trials`
  - Behavior: a valid object, `null`, a string, and an object with non-boolean flags each give the same errors as no key, in plain mode and under completion. A control removes a required key, which shows that the validator ran. No validator changes.
  - Acceptance: every P3-T4 row of the inventory passes.
- [ ] [P3-T5] [phase-gate] Run the phase gate over the union of the phase's test selections and record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`

### Phase 4 — Final QA

- [ ] [P4-T1] Run format, lint, and type check for PowerShell, Python, and TypeScript, and the repository contract checks, and write `<FEATURE>/evidence/qa-gates/final-static-<language>.<timestamp>.md`
  - Acceptance: one artifact for each language records each command, exit code, and finding count, with no finding above the baseline. The PowerShell artifact includes the direct checks of the four hook files. Any rewrite restarts this phase.
- [ ] [P4-T2] Run the four suites with coverage, check the thresholds, and write `<FEATURE>/evidence/qa-gates/final-tests.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/coverage-delta.<timestamp>.md`
  - One `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, one `jest` run, and one `jest-extension` run. After a failure, fix it and restart at P4-T1.
  - Acceptance: the test artifact records zero failing tests, and for each suite pass type, tier, restart reason, trigger files, and duration seconds. The coverage artifact records baseline, post-change, and new-code coverage. Each new PowerShell file and the gate file reach at least 85 percent line coverage. Python and TypeScript reach at least 85 percent line and 75 percent branch coverage. The Jest figures do not drop against the local baseline. The comparison of `pester` and `pytest` with the CI baseline is left to S9, and the artifact says so.
- [ ] [P4-T3] Measure the net text size of the instruction changes and write `<FEATURE>/evidence/other/text-size.<timestamp>.md`
  - Acceptance: the artifact lists lines and words added and removed for each of the six skill files (two orchestrate copies and four brief copies), against the merge base. The orchestrate section adds at most 30 lines and the brief adds one bullet, for each copy. A larger figure is a failure and is shortened.
- [ ] [P4-T4] Reconcile the acceptance criteria, check them off, and write `<FEATURE>/evidence/qa-gates/ac-reconciliation.<timestamp>.md`
  - Acceptance: the artifact maps AC-1 to AC-13, AC-15, and the first five user-story criteria to passing tests, and each of these is checked in `spec.md` and `user-story.md`. AC-14 and the last user-story criterion stay unchecked and are listed as pending the pull request. The artifact confirms that the named test of every `TEST:` row ran and passed.
- [ ] [P4-T5] Run the self-review of the branch diff and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`: resolve the checklists through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and apply them to the diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: the artifact has one PASS, FAIL, or N/A row for each item, plus the rows "Superseded statements" and "Multi-runtime edge values", and no FAIL row. It records the selector names and no absolute path. A FAIL row is fixed, and the phase restarts at P4-T1.

## Requirement Test Inventory

- R-001 | Absent key and JSON `false` give `TRIAL_OFF` for both trials | P1-T2 | TEST: refuses an absent or false flag with TRIAL_OFF
- R-002 | `null`, string, number, array, and malformed `task_trials` give `TRIAL_FLAG_INVALID` | P1-T2 | TEST: refuses every non-boolean flag with TRIAL_FLAG_INVALID
- R-003 | Each run fact (small, remediation, preparation, parallel, and epic route, `path_selected`, `epic_mode`, `epic_context`, `parallel_mode`, `parallel_slug`) gives `TRIAL_RUN_NOT_SUPPORTED` | P1-T2 | TEST: refuses each unsupported run fact
- R-004 | A `next_step` other than S5 and a plan other than the recorded one are refused | P1-T2 | TEST: refuses a remediation step and a different plan
- R-005 | Tasks, tags, checked state, and phases are read, and fenced text is ignored | P1-T1 | TEST: reads tasks and ignores fenced text
- R-006 | A missing or malformed `Context:` block, or one without an `Edit` row, is marked | P1-T1 | TEST: marks a missing or malformed Context block
- R-007 | The write set holds `Edit`, `Test`, and other text paths, and the bundle copies for each customization root | P1-T1 | TEST: builds the write set with bundle copies
- R-008 | A path only in a `Match` row is a read; a path in both an `Edit` and a `Match` row is a write | P1-T1 | TEST: separates reads from writes
- R-009 | Paths below the feature folder are left out | P1-T1 | TEST: leaves feature-folder paths out of the write set
- R-010 | The trial slice has its preamble, a phase heading, and the verbatim task with its checkbox | P1-T1 | TEST: formats a slice with the preamble and the verbatim task
- R-011 | A group of one or three tasks is refused | P1-T2 | TEST: refuses a group that does not have two tasks
- R-012 | A missing tag, a tag not directly after the ID, and the tags `[phase-gate]` and `[expect-fail]` are refused | P1-T2 | TEST: refuses a missing or excluded tag
- R-013 | A checked, non-adjacent, cross-phase, Phase 0, or final-phase task and an unchecked earlier task, including a phase gate, are refused | P1-T2 | TEST: refuses each ineligible task position
- R-014 | A bad `Context:` block and a checkpoint without `branch` give `TRIAL_INPUT_INVALID` | P1-T2 | TEST: refuses a malformed Context block or a missing branch with TRIAL_INPUT_INVALID
- R-015 | Overlapping write sets, including a shared test, an append-only path, and a folder containing a file, give `TRIAL_SHARED_FILE` | P1-T2 | TEST: refuses overlapping write sets
- R-016 | A `Match` path written by the other task gives `TRIAL_DEPENDENCY` in both directions | P1-T2 | TEST: refuses a declared dependency in either direction
- R-017 | A generator source, generated target, its bundle copy, pack manifest, and shared surface each give `TRIAL_SHARED_OUTPUT` | P1-T2 | TEST: refuses each shared output class
- R-018 | Three production files pass and four of one kind fail with `TRIAL_FILE_LIMIT`, counting bundle copies and not tests | P1-T2 | TEST: applies the production file limit at three and four
- R-019 | One independent group is accepted | P1-T2 | TEST: accepts two independent tasks
- R-020 | The first failure in the specified order is reported | P1-T2 | TEST: reports the first failing condition
- R-021 | Trial B refuses an ineligible state, phase, or tag, and accepts an earlier unchecked task only in the same listed group | P1-T3 | TEST: applies routine eligibility and the group exception
- R-022 | A missing, extra, case-variant, and non-boolean signal gives `TRIAL_SIGNALS_INVALID` | P1-T3 | TEST: refuses invalid task signals
- R-023 | Each floor signal of the repository catalog gives `TRIAL_FLOOR_SIGNAL` | P1-T3 | TEST: refuses each catalog floor signal
- R-024 | A code task, a mixed task, a skill document, and a task that writes only a test give `TRIAL_NOT_ROUTINE` | P1-T3 | TEST: refuses a task that is not routine
- R-025 | A shared output in a routine task gives `TRIAL_SHARED_OUTPUT` | P1-T3 | TEST: refuses a routine task with a shared output
- R-026 | A documentation task whose `Test` row names an existing test is accepted | P1-T3 | TEST: accepts a documentation task
- R-027 | A bundle copy of a native file is accepted against the repository configuration | P1-T3 | TEST: accepts a bundle copy with the repository configuration
- R-028 | An equal or slower model gives `TRIAL_NOT_ROUTINE` | P1-T3 | TEST: refuses a model that is not faster
- R-029 | A missing S5 receipt gives `TRIAL_INPUT_INVALID` | P1-T3 | TEST: refuses when the S5 receipt is missing
- R-030 | One failed and one successful executor give one merge and one `TRIAL_EXECUTOR_FAILED` fallback | P2-T1 | TEST: merges the successful branch when the other executor failed
- R-031 | A dirty worktree and a branch without commits give `TRIAL_EXECUTOR_FAILED` | P2-T1 | TEST: falls back for a dirty worktree and an empty branch
- R-032 | A path outside the write set gives `TRIAL_UNDECLARED_WRITE`; paths below the evidence folder are exempt | P2-T1 | TEST: falls back for an undeclared write and exempts evidence
- R-033 | Two successful branches are listed in plan order | P2-T1 | TEST: lists merges in plan order
- R-034 | Invalid JSON, a wrong schema version, and a missing key give `TRIAL_INPUT_INVALID` | P2-T1 | TEST: rejects an invalid record
- R-035 | The report has the six sections in order, for a Trial A and a Trial B record with non-trial delegations | P2-T2 | TEST: renders the six sections for each trial
- R-036 | A missing figure, and a total that includes one, show `not recorded` | P2-T2 | TEST: shows missing figures as not recorded
- R-037 | Queue time has its own row, and a recorded 0 stays 0 | P2-T2 | TEST: reports queue time separately and keeps zero
- R-038 | Conflicts and fallbacks show task, code, branch, and head; rework shows fallback tasks and blocking findings | P2-T2 | TEST: reports conflicts, fallbacks, and rework
- R-039 | S5 time comes from stage timing and is `not recorded` without it | P2-T2 | TEST: reads S5 time from stage timing
- R-040 | The limits section states the lock, causation, and sample limits | P2-T2 | TEST: states the comparison limits
- R-041 | A disabled, invalid, or refused trial exits 3 and calls no writer | P2-T3 | TEST: exits 3 and writes nothing when refused
- R-042 | An accepted check exits 0, writes each slice below the task-trials folder, and returns every output field | P2-T3 | TEST: writes slices and returns the accepted result
- R-043 | `Settle` exits 0 with a fallback, and its Git calls are only the listed read commands, with and without `-Resume` | P2-T3 | TEST: settles with read-only git calls
- R-044 | A Git failure exits 1 | P2-T3 | TEST: exits 1 when a process fails
- R-045 | `Report` exits 0 with Markdown and 1 for unreadable input, and calls no writer | P2-T3 | TEST: reports to standard output and exits 1 on unreadable input
- R-046 | Each missing or invalid argument exits 2 | P2-T3 | TEST: exits 2 for invalid arguments
- R-047 | An unreadable plan, checkpoint, or configuration exits 3 with `TRIAL_INPUT_INVALID` | P2-T3 | TEST: refuses unreadable input with TRIAL_INPUT_INVALID
- R-048 | The gate allows a Write, an Edit, and each of the four command forms, with and without the `env -u VIRTUAL_ENV` prefix where it is accepted, in a listed trial worktree | P3-T1 | TEST: allows each call type in a listed trial worktree
- R-049 | A checkpoint in W keeps the deny with `TASK_TRIAL_CHECKPOINT_PRESENT` | P3-T1 | TEST: denies when the trial worktree holds a checkpoint
- R-050 | Not ready, flag not `true`, branch not listed, `trial_branches` not an array of strings, and wrong prefix each keep the deny with `TASK_TRIAL_ITEM_NOT_ELIGIBLE` and a detail | P3-T1 | TEST: denies each ineligible item condition
- R-051 | Two qualifying items keep the deny with `TASK_TRIAL_ITEM_AMBIGUOUS` | P3-T1 | TEST: denies an ambiguous item
- R-052 | Each disabled flag value and an absent key give the same decision, and an absent key gives the same deny text | P3-T1 | TEST: keeps the decision and deny text without an active trial
- R-053 | A reader error and invalid checkpoint JSON leave today's deny text | P3-T1 | TEST: keeps the deny text after a reader error
- R-054 | A delegation, an injected checkpoint, and a branch without `-trial-` list no worktree | P3-T1 | TEST: declines early without listing worktrees
- R-055 | A prunable worktree and W itself are not item candidates | P3-T1 | TEST: ignores prunable worktrees and the target itself
- R-056 | The leg runs after the parallel records leg and before the release receipt leg, and its suffix is in the same place | P3-T1 | TEST: places the leg and suffix after parallel records
- R-057 | The gate and the new hook equal their bundle copies, and the manifest lists the new hook | P3-T1 | TEST: matches the bundle copies and the manifest
- R-058 | The manifest is complete and closed over dependencies | P3-T1 | TEST: test_push_down_claude_pack_manifest_completeness.py and test_push_down_pack_manifest_dependency_closure.py
- R-059 | The gate loads the new file under the dependency guard | P3-T1 | TEST: hook-dependency-guard-completeness.Tests.ps1
- R-060 | The four brief copies are byte-identical and keep the contract facts | P3-T2 | TEST: test_brief_copies_are_byte_identical
- R-061 | The skill section applies only when the key is present, never adds it on resume, and excludes epic and parallel runs, and a missing command means off | P3-T3 | TEST: limits the section to runs with the key
- R-062 | Any non-zero merge exit is a fallback, the abort runs only when `MERGE_HEAD` exists, and the section requires the kept earlier merge, the kept trial branch, and sequential completion | P3-T3 | TEST: states the merge failure fallback
- R-063 | The section gives no reset, rebase, forced-push, or branch-deletion command | P3-T3 | TEST: gives no destructive command
- R-064 | The section states the single branch label, the slice path, and the trial worktree for delegations | P3-T3 | TEST: states the delegation content
- R-065 | The section has at most 30 lines and equals its bundle copy | P3-T3 | TEST: keeps the section short and mirrored
- R-066 | The section names the record, queue-time, routing, and report steps, with the record committed before any worktree is created | P3-T3 | TEST: states the record and report steps
- R-067 | The Python validator tolerates valid and malformed `task_trials` | P3-T4 | TEST: test_python_validation_ignores_task_trials
- R-068 | The PowerShell validator tolerates valid and malformed `task_trials` | P3-T4 | TEST: OST-PLAIN-IGNORES-TASK-TRIALS
- R-069 | The TypeScript validator tolerates valid and malformed `task_trials` | P3-T4 | TEST: ignores task_trials in plain mode and under requireComplete
- R-070 | The pull request states the gate change (AC-14) | P4-T4 | NO-TEST: PR-dependent; verified by reading the pull request body before the merge
- R-071 | The harness completion notice supplies usage figures | P2-T2 | NO-TEST: the harness supplies them at run time; R-036 covers their absence
- R-073 | The normal slice has its own preamble, which includes Phase 0 and phase gates, one heading for each phase, and every verbatim task | P1-T1 | TEST: formats a normal slice across phases with its own preamble
- R-074 | The `next` steps of each result are complete and in order, use the actual IDs and branches, and contain no destructive Git command | P1-T1 | TEST: returns the next steps for each result
- R-075 | A list of consecutive unchecked tasks from the first one is accepted, including Phase 0, a phase gate, and a checked task passed over, with one or both flags on | P1-T2 | TEST: accepts a normal slice list
- R-076 | A list that leaves out an unchecked task, or has a wrong order, unknown or checked task, later start, or final-phase task gives `TRIAL_TASK_NOT_ELIGIBLE` | P1-T2 | TEST: refuses each invalid slice list
- R-077 | `Slice` is refused with `TRIAL_OFF` when both flags are off, `TRIAL_FLAG_INVALID` when none is on and one is invalid, and `TRIAL_RUN_NOT_SUPPORTED` for an unsupported run | P1-T2 | TEST: refuses a slice without an enabled trial or supported run
- R-078 | An accepted `Slice` exits 0 and writes one file; a refused one exits 3 and calls no writer | P2-T3 | TEST: writes a normal slice or exits 3 without writing
- R-079 | A branch is `merged` only when its head is an ancestor of `HEAD` and it has a commit after the base, whatever the record says | P2-T1 | TEST: decides merged tasks from Git facts
- R-080 | With resume, unmerged tasks get `TRIAL_INTERRUPTED` and `merge` is empty, also when no branch or worktree exists or an outcome is `succeeded` or `null` | P2-T1 | TEST: resumes with fallbacks for every unmerged task
- R-081 | The last open Trial A group is used, and a record without one gives `TRIAL_INPUT_INVALID` | P2-T1 | TEST: selects the last open group
- R-082 | `Settle -Resume` reports `merge_in_progress`, lists the abort first in `next` only then, and exits 0 when no trial branch exists | P2-T3 | TEST: reports a merge in progress and a missing branch on resume
- R-083 | A chained session-root segment before or after the `git -C` segment, a pipe, a substitution, and a shell payload keep the deny with `TASK_TRIAL_COMMAND_NOT_ATTRIBUTED` or the earlier target denial | P3-T1 | TEST: denies a command with a second segment in each order
- R-084 | A missing or relative `-C`, another global option or prefix, a redirection, a `..` segment, `npx --prefix`, a Poetry tool outside the list, and a script other than the launcher are not allowed | P3-T1 | TEST: denies each command outside the accepted forms
- R-085 | The section states the normal slice before each trial, the check-off by the orchestrator, the closed earlier phase gates, and the master plan after the last trial | P3-T3 | TEST: states the order of normal tasks and trials
- R-086 | The section states the recovery: no running executor, `Settle -Resume`, the abort before other work, merged tasks checked off, and the others as fallbacks | P3-T3 | TEST: states the recovery after an interruption
- PF-001 | The old path of a rename is checked against the write set | P2-T3 | TEST: lists changed paths without rename detection
- PF-002 | The new modules and the repository modules they import load in one session, and every imported command resolves | P2-T3 | TEST: loads the real modules together
- PF-003 | A folder path and a configured root-level file named only in the task text are in the write set | P1-T1 | TEST: includes folders and root-level files named in the text
- PF-005 | Both slice preambles tell the executor to read the master plan for its rules, definitions, and inventory rows | P1-T1 | TEST: names the master plan rules in both preambles
- PF-006 | `Settle` exits 3 with `TRIAL_INPUT_INVALID` for an unreadable or invalid record or one without an open group | P2-T3 | TEST: exits 3 when the record cannot be used
- PF-007 | The branch and `MERGE_HEAD` lookups use `-q --verify`, and a missing branch gets no further Git command | P2-T3 | TEST: looks up a missing branch quietly and stops there
- PF-008 | A `git commit` with `<` in a quoted message and one with a message file outside W are allowed | P3-T1 | TEST: allows a commit message with angle brackets and a message file
- PF-004 | The new gate suite meets the checkpoint isolation rules | P3-T1 | TEST: enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1

## Pre-Mortem

- Review checklists: the change to an enforcement hook could be reported as undisclosed. P4-T5 walks the three templates, and AC-14 keeps the pull request statement pending until it is read.
- Coverage: error branches of the command and the leg could stay uncovered. The inventory has a row for each exit code, refusal code, and reader error, and P4-T2 checks each new file separately.
- Mirror parity: P3-T2 is the brief-update task for the execution-environment brief, in all four byte-identical copies. P3-T1 and P3-T3 update the hook, manifest, and orchestrate copies in the same task as their sources.
- File size: the plan reader, the rules, and the record are separate modules, and tests are split by rule group, so that each stays below the 500-line guidance. The gate grows by about three lines and stays far below the hard limit.
- Test isolation: final QA uses one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix. Gate tests mock every worktree and checkpoint read, so that they pass inside a worktree with any branch name.
- CI-only behavior: path separators and file order can differ on Windows, so paths are normalized to forward slashes and compared with ordinal rules. Local runs skip dot folders, so the direct checks of `## Rules for Every Task` cover them before CI does.
- Evidence: artifacts could carry host paths or a composed time. Each name uses a clock-read timestamp, and each artifact uses repository-relative paths and the token `SCRATCH`.

## Write Set

- `scripts/dev-tools/TaskTrial*.psm1` (create)
- `scripts/dev-tools/Invoke-TaskTrial.ps1` (create)
- `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (create)
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (modify)
- `.claude/skills/orchestrate/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `tests/scripts/dev-tools/TaskTrial*.Tests.ps1` (create)
- `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` (create)
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1` (create)
- `tests/scripts/dev_tools/test_task_trials_checkpoint_key.py` (create)
- `extensions/drm-harness/test/lib/validate/orchestrator-state-task-trials.test.ts` (create)

## Size Justification

The plan keeps 20 tasks. It exceeds the line guideline because the inventory has one row for each refusal, exit, and gate code, and because the preflight pass and its revision added rows for normal slices, recovery, and command attribution.

## Open Questions / Notes

- No entry in `.dev/engineering/process-reductions/` is needed: the trials remove no evidence, gate, or review. A trial task keeps its task check, and the phase gate tests the merged result. No parity-matrix entry is needed: the matrix records hook registrations, and the new file is a helper that an already registered hook loads.
