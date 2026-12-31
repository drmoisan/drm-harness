# Research: parallel-orchestrator cannot adopt an externally launched item child (Issue #1293)

- Issue: #1293 (bug, work mode full-bug)
- Branch: `bug/coordinator-cannot-adopt-external-child-1293`
- Inputs read: `.dev/active/1293-coordinator-cannot-adopt-external-child/issue.md`, `spec.md` (template, unfilled), `plan.2026-12-30T20-22.md` (template, unfilled), and the lifecycle record `.dev/potential/promoted/2026-12-10-coordinator-cannot-adopt-external-child.md` (identical content to `issue.md`).
- Out of scope: issue #1287 (the coordinator blocking on one child) and any event-driven coordinator redesign.
- Researcher limits: the `task-researcher` route has no Bash, so no `git`, `gh`, or test run was executed. Every finding below comes from Read, Grep, and Glob over the current tree. Items marked "orchestrator to confirm" need a Bash-capable agent.

## Question 1: Is the defect already fixed on the current tree?

**Answer: NO.** No operation, field, or procedure on the current tree registers an externally launched item child (agent id, worktree, launch origin) against an existing parallel item, and none resumes CI polling and merging for it.

Evidence:

- `.claude/lib/bash/mutate-parallel-run.sh` (`mpr_main`) dispatches only `admit`, `recolor`, `add-entry`, `close`, `close-entry`, and `requeue-entry`. `remove-parallel-item.sh` and `abandon-parallel-item.sh` cover removal. No subcommand registers a launch.
- The `mutations[].op` enum is closed at `{add, remove, close, requeue}` (`.claude/rules/parallel-orchestration.md`, invariant 16 and `## Enum Ownership (F6/F7/F8 consume, never extend)`).
- A Grep for `agent_id|external_launch|launched_by|launch_origin|adopted` across `scripts/dev_tools/*.py`, `extensions/drm-harness/src/lib/validate/*.ts`, `.claude/lib/orchestrator-state/*.psm1`, `.claude/lib/bash/*.sh`, `.claude/lib/parallel-admission/*`, `.claude/skills/parallel-*/SKILL.md`, `.claude/agents/parallel-*.md`, and `.claude/hooks/enforce-epic-merge-gate*.ps1` matched only unrelated surfaces: `issue_adoption` (GitHub issue adoption, issue #849), the per-feature `agent_id` receipt key, and the drift-halt note that `worktree_created_at` is the "adopted start-of-execution marker". No parallel item field records an external launch.
- `## Parallel-Level Checkpoint` of `.claude/skills/parallel-orchestrate/SKILL.md` and `## Checkpoint Persistence` of `.claude/agents/parallel-orchestrator.md` list the declared optional item fields as `mergeable_conflicts_resolved`, `preparation_status`, `plan_hash`, `base_commit`, and `band_source`. Both surfaces state "add no field to it that the rule file does not declare". No launch-origin field is declared.
- `## Per-Item Merge to Main (Merge-on-Green)` step 2 starts "On child completion": the coordinator acts only on the completion of a child it spawned. Nothing directs it to poll an item it did not spawn.
- `## Nesting Depth` (in both `parallel-orchestrate` and `parallel-run`) already sanctions a main-session launch: "the main session itself launches each per-item `Agent(orchestrator)` with the same delegation prompt the coordinator would have sent". That fallback does not say how the coordinator records or merges an item launched this way. The current tree therefore documents a supported external launch and has no adoption path for it.

## Question 2: How a launched child is recorded today, and what an adopted child needs

### Current recording (coordinator-launched child)

The source is `## Per-Item Branch and Worktree Lifecycle` step 4 and `## Parallel-Level Checkpoint` of `.claude/skills/parallel-orchestrate/SKILL.md`, and `## Checkpoint Persistence` of `.claude/agents/parallel-orchestrator.md`:

- At spawn (`Agent(orchestrator, isolation: "worktree", run_in_background: true)`), the coordinator sets `merge_status: worktree_created` and records `worktree_path`, `branch_name`, `pr_number`, `pr_url`, and the lifecycle timestamps. `worktree_created_at` is the start marker that Layer 2 (`ITEM_START_TIMESTAMP_FIELD` in `scripts/dev_tools/_parallel_orchestrator_state_cohort_barrier.py`) and drift halt read.
- Transition chain: `not_started` to `worktree_created` (spawn), `worktree_created` to `pr_open` (child reports its PR), `pr_open` to `ci_green` (durable confirmation after child DONE), `ci_green` to `merged` (confirmed merge, with `merge_commit_sha` and `merged_at`), and `merged` to `worktree_removed`.
- Item `state` moves to `in_flight` when the item starts. The pinning invariant in `## Mutation Protocol (F6)` treats `in_flight` as pinned.
- The CI fields live in the child's own per-feature checkpoint (`<worktree>/artifacts/orchestration/orchestrator-state.json`: `step9_status`, `ci_gate.head_sha`, `ci_gate.conclusion`, `blocked_reason`, `review_mode`, `review_outcomes`). The parent reads them in step 2 (the "Turn gap" and "Concurrent review" paragraphs) and does not copy them into `items[]`.
- No agent id is recorded. Run Closing substep 1 still refers to "the item's own agent" when it decides whether to run `git worktree unlock`.
- The bash mutation library writes nothing. Its entry points "decide; they never apply" (`## Mutation Protocol (F6)`). The coordinator writes the checkpoint itself with its `Write(artifacts/orchestration/**)` and `Edit(artifacts/orchestration/**)` grants.

### Fields an adopted child needs

| Field | Source at adoption | Why |
|---|---|---|
| `state: in_flight` | re-derived | Pinning, slot counting, Layer 2 `_has_started` |
| `merge_status: worktree_created` or `pr_open` | `gh pr list --head <branch_name> --state open` | Enters the existing transition chain |
| `worktree_path` | `git worktree list --porcelain`, matched on `branch refs/heads/<branch_name>` | Turn-gap child-checkpoint read; worktree-removal gates (`Test-WorktreeRunRecordedPathMatchesTarget`) |
| `branch_name` | already on the item (pushed by `parallel-planner`) | Removal-gate branch fallback (issue #1163) |
| `pr_number`, `pr_url` | `gh pr list` / `gh pr view` | Merge gate parallel branch resolves the parallel checkpoint by `pr_number` |
| `worktree_created_at` | launch time from the main session's adopt notice, otherwise the adoption time | Layer 2 temporal reading |
| `external_launch` (new, tolerated) | adopt notice | `{ origin: "main_session", agent_id, adopted_at, basis }`. Gives the agent identity that Run Closing substep 1 needs for the worktree lock and gives an auditable record of the launch origin |

Writer: the coordinator (`parallel-orchestrator`) with its existing write grants. No bash mutation op writes any of these fields today, and none is needed (see `## Recommended Approach`).

## Question 3: Merge eligibility and why a standalone authorization was required

Merge-gate behavior, verified in `.claude/hooks/enforce-epic-merge-gate.ps1` (`Invoke-EpicMergeGateDecision`, `Test-ParallelCheckpointAllowsMerge`) and `.claude/hooks/enforce-epic-merge-gate-resolution.ps1` (`Resolve-EpicMergeGateRunTarget`):

1. For an explicit-number `gh pr merge <N>`, the gate calls `Resolve-EpicMergeGateRunTarget -Kind parallel -PrNumber <N>`. That function calls `Resolve-WorktreeRunTargetByRecord -Kind parallel -RecordField pr_number`, which finds the live worktree whose `parallel-orchestrator-state.json` records that number. The lookup is not limited to the session root, so a merge issued from the main session resolves the coordinator's checkpoint once the item records `pr_number`.
2. `Test-ParallelCheckpointAllowsMerge` allows the merge only when `route_id == "parallel"`, an `items[]` entry has `pr_number` equal to `<N>`, and that entry has `merge_status == "ci_green"`. It reads no other item field, so a tolerated extra item field does not change its result.
3. The green-CI standalone branch (`enforce-epic-merge-gate-green-ci.ps1`, issue #997) declines a per-feature checkpoint that carries `parallel_mode: true` or a non-blank `parallel_slug`. The kickoff contract (`## Parallel-Mode Kickoff Parameter` element 1) tells every parallel child to record both keys. A main-session launch that uses the kickoff prompt, as `## Nesting Depth` prescribes, therefore produces a child that the green-CI branch excludes.
4. The only remaining allow is `standalone_merge_authorizations`, which is evaluated last.

Why the reported merge needed an authorization record: the coordinator had no `pr_number` and no `ci_green` for the externally launched item, so branch 3 declined. The child carried the parallel markers, so the green-CI branch also declined. The authorization record was the only remaining allow. This is consistent with the code paths above. The destination checkpoint itself was not available to verify it.

Minimal change: no hook change is required. When the coordinator records the adopted item's `pr_number` and, after the existing step-2 durable confirmation, `merge_status: ci_green`, the existing parallel branch allows the coordinator's `gh pr merge --merge <PR>`. The required change is procedural: the coordinator must (a) register the item and (b) treat durable state, not a completion notification, as the completion signal for an item it did not spawn. The concurrent-review join, the Turn-gap rule, the `headRefOid == ci_gate.head_sha` check, and the merge-confirmation polling (`Invoke-MergeConfirmationParser.ps1`) then apply unchanged.

## Question 4: Cohort-barrier violations and how an adopted child is counted

How violations are recorded (verified):

- Layer 1: `.claude/hooks/enforce-parallel-cohort-barrier.ps1` activates when `subagent_type == "orchestrator"` and the prompt contains `Parallel mode: true`. It does not check the caller agent type, so a main-session launch that carries the kickoff marker is gated before it starts. It denies with `PARALLEL_COHORT_BARRIER_BLOCKED` through `Test-ParallelCohortBarrierClear` in `enforce-parallel-cohort-barrier-helpers.ps1`.
- Layer 2: `validate_cohort_barrier_ordering` in `scripts/dev_tools/_parallel_orchestrator_state_cohort_barrier.py` is called inside the F7 seam of `validate_parallel_orchestrator_state_text`, and the TypeScript port is `parallel-orchestrator-state-cohort-barrier.ts`. It appends `PARALLEL_COHORT_BARRIER_VIOLATION: <a> ran concurrently with conflicting <b>` per edge under three readings: structural (same current-generation cohort), status (`_has_started(later)` while the earlier item is not `merged` or `worktree_removed`), and temporal (`merged_at(earlier) > worktree_created_at(later)`). These are validator errors, so they block the `parallel-orchestrator` SubagentStop. No checkpoint field records a violation. The token exists only as a validator message.

Implication for the reported run: a main-session launch that passed Layer 1 was barrier-clear when it started, and a Layer 2 status reading cannot fire for it later, because a merged neighbour stays merged. The three "violations" in the issue are therefore either the coordinator's own classification of launches it did not perform, or launches made without the kickoff marker. The destination checkpoint and transcript are not available, so the cause is unknown.

Recommended counting rule:

- An adopted item is not exempt from Layer 2, and no validator change is made. Exempting it would hide a real overlap of conflicting work.
- Before registering, the adoption procedure evaluates the same per-edge predicate that Layer 1 applies, against durable state. When the predicate holds, the external launch is not a violation, and the coordinator must not report it as one.
- When the predicate does not hold, the coordinator does not register the item. It reports the overlap and leaves the decision to the operator (for example `/parallel-remove` or waiting for the predecessor to merge). Registering it would make Layer 2 block the coordinator's stop with no in-run remedy. This is a planning decision with a disclosed trade: the overlap stays outside the checkpoint until the operator acts.
- An adopted item counts as in flight for `max_concurrency` slot filling from the moment it is registered. Adoption is never refused for exceeding the cap: the child is already running, and `max_concurrency` is a throughput throttle (`## Concurrency Bound (A7)`). The coordinator starts no new item until a slot frees.
- Adoption appends no `mutations[]` entry. It changes no membership and no cohort assignment, and the `op` enum is closed.

## Question 5: Candidate approaches, recommendation, and files

### Recommended Approach: coordinator-side adoption procedure plus one tolerated item field

Add a `###` subsection, `### Adopting an Externally Launched Item (issue #1293)`, under `## Per-Item Branch and Worktree Lifecycle` of the `parallel-orchestrate` skill. It sits next to the existing `### Resuming a Stopped Item (issue #1274)`, and a `###` heading does not disturb `top_level_headings` in `parallel_orchestrator_surface_test_support.py`. The subsection defines:

1. **Trigger.** A main-session message naming `issue_num` (with the agent id, worktree path, and launch time when known), or a coordinator scheduling pass, resume (Startup Protocol step 4), or Run Closing re-derivation that finds an item whose `branch_name` is checked out in a live worktree or has an open PR while the checkpoint shows `merge_status` absent or `not_started`. The second trigger applies the existing Cache Doctrine ("the commands win") to items the coordinator did not spawn.
2. **Preconditions.** An `items[]` record with that `issue_num` exists and is not `withdrawn`, `blocked`, or `merged`. New items still enter through `/parallel-add`. Exactly one live worktree holds `refs/heads/<branch_name>`, and at most one open PR has that head. Otherwise halt and report.
3. **Barrier check.** Apply the per-edge predicate of `## Cohort Barrier and Max-Concurrency Slot Filling` to durable state. If it fails, do not register (see Question 4).
4. **Write.** Set `state: in_flight`, `merge_status` (`worktree_created`, or `pr_open` when a PR is open), `worktree_path`, `pr_number`, `pr_url`, `worktree_created_at`, and `external_launch { origin: "main_session", agent_id, adopted_at, basis }`. Regenerate `parallel-status.md`, which the existing item-transition boundary already requires.
5. **Resume polling and merging.** For an item that carries `external_launch`, the completion signal in `## Per-Item Merge to Main (Merge-on-Green)` step 2 is durable state read at each scheduling pass: the child checkpoint at `worktree_path` (`step9_status`, `ci_gate.head_sha`, `review_outcomes`) and `gh pr checks` through `Invoke-CiGateParser.ps1`. Steps 2 to 4 then apply unchanged, including `ci_green` and `gh pr merge --merge <PR>` through the gate's parallel branch, with no `standalone_merge_authorizations` record.
6. **Run Closing.** `external_launch.agent_id` identifies "the item's own agent" for the worktree-lock test of substep 1. Orchestrator to confirm the runtime lock-reason format; it was not verified here.

Justification:

- It needs no enum, validator, hook, or bash change. Item records already tolerate extra keys: the Python and TypeScript validators have no closed item key set (Grep for closed-key patterns in `scripts/dev_tools/*parallel*` and `extensions/drm-harness/src/lib/validate/parallel-*.ts` found none), and the `mergeable_conflicts_resolved` and `observed_resolution` precedents are tolerated-not-validated.
- It keeps one checkpoint writer, the running coordinator. A separately forked adopt skill would write the same checkpoint concurrently with it.
- The merge path already works once the fields are recorded (Question 3).

Rejected alternatives:

- **`adopt` mutation op in `mutate-parallel-run.sh`.** It extends the closed `mutations[].op` enum, which `## Enum Ownership` forbids without a rule amendment, and it would need changes to the Python authority (`_parallel_mutation_entries.py`, `_parallel_orchestrator_state_mutations.py`), the TypeScript port (`parallel-state-records.ts`), the bash library, and the parity corpora. Adoption is also not a membership change, and the library never writes state, so a new op would still not register anything.
- **New `/parallel-adopt` forked skill.** It adds a second concurrent checkpoint writer (lost-update risk against the running coordinator's in-memory state) and the new-skill overhead: bundle copy, `pack-manifests/core.json`, a `config/harness-parity-matrix.json` entry, and the skill-bundle contracts. It also still depends on the coordinator re-reading the checkpoint. It may be reconsidered after #1287.
- **Merge-gate relaxation** (allow a main-session merge of a parallel item without `ci_green`). It weakens a fail-closed gate, and Question 3 shows it is unnecessary.
- **Event-driven coordinator.** Out of scope (#1287).

### Production files that change (recommended set)

| File | Change | Mirror or generation |
|---|---|---|
| `.claude/skills/parallel-orchestrate/SKILL.md` | New `###` adoption subsection; one sentence in Merge-on-Green step 2 for `external_launch` items; add `external_launch` to the declared optional item fields in `## Parallel-Level Checkpoint`; one sentence in `## Nesting Depth` (the fallback launches are registered by the adoption subsection) | Byte-identical bundle copy `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (hand-edited; no generator source) |
| `.claude/agents/parallel-orchestrator.md` | `## Checkpoint Persistence`: add `external_launch` to the declared optional item fields; Startup Protocol step 4 or `## Cohort Scheduling`: reconcile externally launched items by the skill subsection | Bundle copy `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`. Single-ecosystem Claude agent (parity matrix disposition `native`), so it is hand-edited; the Codex generator check does not render it (orchestrator to confirm with `generate_codex_agent_variants.py --check`) |
| `scripts/harness-generation/sources/rules/parallel-orchestration.md` (source) | Declare `items[].external_launch` as a tolerated-not-validated item field, in the existing `scope-and-backward-compatibility` section so `parallel-orchestration.json` `sections` needs no change | Generated targets `.claude/rules/parallel-orchestration.md` and `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md`, written by `Invoke-HarnessGeneration.ps1` (`HarnessGeneration.psm1` maps `.claude/` targets to the `claude-customizations` bundle). Do not hand-edit the targets |

Optional, not recommended for minimal scope: the `## Nesting Depth` sentence in `.claude/skills/parallel-run/SKILL.md` (plus its bundle copy). The `parallel-orchestrate` skill governs the procedure, and `parallel-run` defers to it ("This skill adds no procedure of its own").

Not changed: `.claude/hooks/enforce-epic-merge-gate*.ps1` (and Codex twins), `scripts/dev_tools/validate_parallel_orchestrator_state.py` and its helpers, `extensions/drm-harness/src/lib/validate/parallel-*.ts`, `.claude/lib/bash/*.sh`, `.claude/lib/parallel-admission/*`, `config/harness-parity-matrix.json`, `pack-manifests/core.json`, and the `execution-environment` brief. No fact the brief states changes: no hook, CI job, tool route, or batch-budget rule.

`.agents/` copies: none. The parity matrix lists `.agents/skills/parallel-*/SKILL.md` as `target_paths`, but a Glob for `.agents/skills/parallel*/**` matched nothing, so no `.agents` parallel skill exists to keep in sync.

### Existing tests that pin these files (run after the edit)

- `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py` with `parallel_orchestrator_surface_expectations.py` and `parallel_orchestrator_surface_test_support.py`: level-2 heading sequence of the skill and agent (`SKILL_HEADINGS`, `AGENT_HEADINGS`, `RESERVED_HEADINGS` last) and section fragments. A `###` heading is safe. `PINNED_FROZEN_SURFACE_HASHES` pins only `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md`, so it is unaffected.
- `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py`: the agent `tools:` list. No tool is added; the procedure uses the existing `Bash(git *)` and `Bash(gh *)` grants.
- `tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py`: section-scoped `issue_adoption` text. Name the new field `external_launch`, not `adoption`, to avoid confusion with `issue_adoption`.
- `tests/scripts/dev_tools/test_skill_bundle_contract_repo.py`, `test_parallel_complexity_routing_contracts.py`, `test_parallel_issue_combination_contracts.py`, `test_parallel_mutation_admission.py`, `test_ci_gate_all_checks_contracts.py`, `test_completion_gate_documentation_contracts.py`, `merge_queue_documentation_expectations.py`, `test_orchestrator_state_remediation_docs.py`, `test_bash_command_shape_surfaces.py`, `test_claude_rules_frontmatter.py`, and `test_push_down_codex_and_agents_customizations.py`: these read the skill or agent.
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`: byte equality of each `.claude` file with its bundle copy.
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`: the generated rule equals its source rendering.
- Pester suites that read the skill or agent: `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `planner-worktree-removal-contract.Tests.ps1`, `regeneration-path-skill-contract.Tests.ps1`, `checkpoint-hygiene-skill-contract.Tests.ps1`, `child-worktree-resume-recovery-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `fable-policy-authority-wording.Tests.ps1`, `owner-directives-skill-contract.Tests.ps1`, `parallel-orchestrate-run-closing.Tests.ps1`, and `agent-memory-skill-contract.Tests.ps1`; also `tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1` and `enforce-parallel-drift-gate.Tests.ps1`. The Run Closing suite does not pin the "lock reason" sentence (Grep found no match), and the recommended design leaves substep 1 text unchanged.

### New tests (test strategy, no code written)

- **Fail-before regression (Pester):** a new `tests/scripts/claude-runtime/parallel-external-launch-skill-contract.Tests.ps1`. It is section-scoped like `child-worktree-resume-recovery-skill-contract.Tests.ps1` and asserts, in both copies of the skill, the agent, and the generated rule: the adoption subsection heading, the `external_launch` field name, the durable-state completion signal for adopted items, the barrier check before registration, and the statement that no `standalone_merge_authorizations` record is needed. It fails on the current tree.
- **Merge-path regression (Pester):** a new `tests/scripts/claude-hooks/enforce-epic-merge-gate.ParallelExternalLaunch.Tests.ps1`. It mocks `Get-ParallelOrchestratorCheckpointContent` and the resolution seam the same way `enforce-epic-merge-gate.Tests.ps1` does (the suite with 10 `Test-ParallelCheckpointAllowsMerge` references), and asserts that an item carrying `external_launch` with `merge_status: ci_green` and a matching `pr_number` is allowed with no `standalone_merge_authorizations` key, and that the same item at `pr_open` is denied. This passes on the current tree, because no hook changes, so it is a guard and not the fail-before test. Record the fail-before for this acceptance item through a `fail-before-exception.<timestamp>.md` dossier that points to the skill-contract suite, or treat the skill-contract suite as the fail-before.
- **Tolerance (pytest):** one case in `tests/scripts/dev_tools/test_validate_parallel_state_tolerated_edge_fields.py` (pattern of `test_orchestrator_state_accepts_observed_resolution`): a checkpoint item carrying `external_launch` validates with zero errors and produces no `PARALLEL_COHORT_BARRIER_VIOLATION` when the barrier holds.
- Launcher suites touched: `pester` (two new files plus the pinning suites) and `pytest` (one case plus the surface contract suites). `jest`, `jest-extension`, and the bats/shell suite are not touched, because no TypeScript or bash file changes.

## Question 6: Smallest viable scope and file-size flags

Minimal production set: the three edited sources plus their two hand-edited bundle copies and the two generated rule targets. In total that is three hand-authored edits (skill, agent, rule source), two hand-mirrored bundle copies, and the generator output.

File size: every production file in the set is Markdown, which `## File Size Limit` of `.claude/rules/general-code-change.md` exempts. No PowerShell, Python, TypeScript, or bash production file changes, so no file is near the 800-line hard limit and the batch-budget hooks (PowerShell and Python production files only) are not engaged. The new test files are small. Keep the merge-gate case in its own new file rather than growing `enforce-epic-merge-gate.Tests.ps1`, whose current length was not measured here.

## Numeric Derivation Evidence

Not applicable. This research proposes no numeric count, enumeration, or population as a `spec.md` acceptance criterion. All proposed criteria are presence or behavior assertions.

## Behavior Semantics

- Success: an item launched outside the coordinator, with a barrier-clear start, is registered with `external_launch`. It reaches `ci_green` through the coordinator's durable confirmation and is merged by the coordinator's `gh pr merge --merge <PR>` through the parallel branch of the merge gate, with no `standalone_merge_authorizations` record. It is removed in Run Closing.
- Failure or halt conditions: no `items[]` record for the issue; the item is `withdrawn`, `blocked`, or `merged`; zero or several live worktrees or open PRs for `branch_name`; the barrier predicate fails. In each case, register nothing and report.
- Ordering: adoption happens before any `ci_green` write for that item. The barrier check comes before registration. Merge-on-Green steps 2 to 4 order is unchanged.
- Edge cases: an adopt notice for an item already registered by the coordinator itself is idempotent and changes nothing. An item adopted after its PR merged by another route goes straight to `merged` with `merge_commit_sha` and `merged_at` from `gh pr view`, per the Cache Doctrine. An unknown launch time records the adoption time as `worktree_created_at`, which can understate an earlier overlap; the barrier check at adoption is the control for that.

## Automation Feasibility

All steps are automatable:

- Editing the skill, agent, rule source, and bundle copies: Edit/Write.
- Regenerating the rule targets: `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, then `-Check`, through a `sh` launcher under `SCRATCH`.
- Running the pinning and new suites: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <paths>` and `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest`.

The only step that needs a live runtime is end-to-end confirmation of the Run Closing worktree-lock reason format for a main-session-launched agent. It is not a merge condition, and the unit and contract suites do not depend on it.

## Pre-Mortem

- Review checklists: a reviewer may read `external_launch` as an unvalidated schema extension that contradicts "add no field the rule file does not declare". Mitigation: the plan declares the field in the rule source (scope-and-backward-compatibility section) in the same change, cites the `mergeable_conflicts_resolved` tolerated-not-validated precedent, and states that no enum member is added.
- Coverage: not applicable. No PowerShell, Python, TypeScript, or bash production file changes, so no per-file coverage changes. The new tests exercise unchanged code (the merge gate and the validator), and the existing coverage of those files must not regress.
- Mirror parity: the skill and agent each have a hand-edited bundle copy that `test_push_down_claude_resource_contracts.py` requires to be byte-identical, and the rule has two generated targets that `HarnessGeneration.RepoGate.Tests.ps1` requires to equal the source rendering. Mitigation: one task edits each pair together, runs `Invoke-HarnessGeneration.ps1` for the rule (never hand-editing `.claude/rules/parallel-orchestration.md`), and runs both contract suites plus `-Check`. The `execution-environment` brief needs no update because no fact it states changes.
- File size: not applicable for blocking. All production edits are Markdown, which is exempt. Place the new Pester tests in new files rather than appending to large existing suites.
- Test isolation: the new merge-gate test must mock the checkpoint read seam (`Get-ParallelOrchestratorCheckpointContent`) and the resolution seam, with no temporary files, no global state, and no live `gh` or `git`, and must restore every mock-scoped value so `Invoke-PoshQCLeakScan` finds no leak.
- CI-only behavior: the new file under `tests/scripts/claude-hooks/` also runs in `poshqc / PowerShell hook suites (Linux)` on a case-sensitive file system. Use `Join-Path`, forward-slash relative paths, exact file-name case, and no drive-letter fixtures. The skill-contract test must read files by repository-relative path and must not diff against `origin/main`.
- Evidence: the merge-path regression passes before the change, so it cannot provide fail-before evidence by itself. Mitigation: designate the skill-contract suite as the fail-before test, record its failing run under `<FEATURE>/evidence/regression-testing/`, and, if the plan names the merge-gate test as a regression test for the "merged without a standalone authorization record" criterion, add a `fail-before-exception.<timestamp>.md` dossier with `WhyFailingRunImpossible` and the alternative proof.

## Open Items for the Orchestrator

- Confirm with `gh issue view 1293` that the issue body matches `issue.md` (researcher has no `gh`).
- Confirm the Claude Code worktree lock-reason format names the agent id, for Run Closing substep 1.
- Confirm that `.claude/agents/parallel-orchestrator.md` is outside the Codex generator's scope (`generate_codex_agent_variants.py --check`).
