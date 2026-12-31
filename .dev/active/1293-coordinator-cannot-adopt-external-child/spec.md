# coordinator-cannot-adopt-external-child (Spec)

- **Issue:** #1293
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T20-22
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)
- **Design basis:** `.dev/active/1293-coordinator-cannot-adopt-external-child/research/research.2026-12-31T01-26.md`

## Context

`parallel-orchestrator` has no supported way to adopt an item child orchestrator that the main session launched. `## Nesting Depth` of the `parallel-orchestrate` skill already sanctions a main-session launch of a per-item `Agent(orchestrator)` with the coordinator's delegation prompt, but no procedure, checkpoint field, or merge path covers an item launched that way. When the coordinator is blocked on one child and the main session launches other item children to keep the owner's schedule, the coordinator cannot track or merge them.

Environment:
- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-run` with three items, in a destination repository; the main session launched two item children in their prepared worktrees
- Data source or fixture: not applicable

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Severity rationale: a supported fallback (`## Nesting Depth`) produces items the coordinator cannot merge; the only workaround is a `standalone_merge_authorizations` record, which is a manual policy declaration outside the parallel merge path.

## Repro & Evidence

Steps to Reproduce:
1. Start a parallel run and let the coordinator block on one child.
2. From the main session, launch the child orchestrators of other items in their prepared worktrees.
3. Let those items open pull requests and reach green CI.

Expected:
- The coordinator registers the externally launched child against its existing item, records its agent id and worktree, and resumes CI polling and merging for it through the existing parallel merge path.

Actual:
- The coordinator received no completion notice for the externally launched children and has no field for an adopted child.
- It asked by message for their pull-request numbers and head SHAs, and asked to be told about merges.
- It recorded the run as having three cohort-barrier violations.
- When the main session merged such an item, it needed a `standalone_merge_authorizations` record, because the coordinator's merge path does not cover it.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: three recorded cohort-barrier violations for items launched by the main session.

Verified on the current tree (research Question 1): no operation, item field, or procedure registers an externally launched child; `mutate-parallel-run.sh` dispatches no registration subcommand; the `mutations[].op` enum is closed; the declared optional item fields of the skill and the agent contain no launch-origin field; and Merge-on-Green step 2 acts only "On child completion" of a child the coordinator spawned.

## Scope & Non-Goals

- In scope:
  - A coordinator-side adoption procedure, as a new subsection `### Adopting an Externally Launched Item (issue #1293)` under `## Per-Item Branch and Worktree Lifecycle` of `.claude/skills/parallel-orchestrate/SKILL.md`.
  - One tolerated, not-validated item field `items[].external_launch` with the shape `{ origin: "main_session", agent_id, adopted_at, basis }`, declared in the parallel-orchestration rule source and in the declared optional item field lists of the skill and the agent.
  - A durable-state completion signal for adopted items in `## Per-Item Merge to Main (Merge-on-Green)` step 2.
  - A reconciliation pointer in `.claude/agents/parallel-orchestrator.md` that directs the coordinator to the skill subsection.
  - Regression and guard tests (Pester skill-contract suite, Pester merge-gate guard suite, one pytest tolerance case).
- Out of scope / non-goals:
  - Issue #1287 (the coordinator blocking on one child) and any event-driven coordinator redesign.
  - Any hook change, including `.claude/hooks/enforce-epic-merge-gate*.ps1`, `.claude/hooks/enforce-parallel-cohort-barrier*.ps1`, and the Codex twins.
  - Any validator change: `scripts/dev_tools/validate_parallel_orchestrator_state.py` and its helpers, and the TypeScript port under `extensions/drm-harness/src/lib/validate/`.
  - Any bash library change under `.claude/lib/bash/` or `.claude/lib/parallel-admission/`.
  - Any TypeScript production change.
  - A new `adopt` mutation op, a new `/parallel-adopt` skill, or a merge-gate relaxation (rejected alternatives, research Question 5).
  - `.claude/skills/parallel-run/SKILL.md` (it defers to `parallel-orchestrate` and adds no procedure).
- Explicitly excluded systems, integrations, or datasets: `config/harness-parity-matrix.json`, `pack-manifests/core.json`, and the `execution-environment` brief are unchanged; no fact the brief states changes.

## Root Cause Analysis

The run manifest, the checkpoint model, and the coordinator procedure model only children the coordinator launched itself:

1. Registration: worktree path, PR number, and `merge_status: worktree_created` are recorded only at the coordinator's own spawn (`## Per-Item Branch and Worktree Lifecycle` step 4). An item launched by the main session keeps `merge_status` absent or `not_started`.
2. Completion signal: Merge-on-Green step 2 is triggered by the completion notification of a spawned child. A child the coordinator did not spawn produces no notification to the coordinator, so the coordinator never reaches the durable CI confirmation that writes `ci_green`.
3. Merge path: the parallel allow-branch of the merge gate (`Test-ParallelCheckpointAllowsMerge`) requires an `items[]` entry with a matching `pr_number` and `merge_status == "ci_green"`. With neither recorded, it declines. The green-CI standalone branch excludes a child that carries `parallel_mode: true` or `parallel_slug`, which every kickoff-prompt child records. `standalone_merge_authorizations` is therefore the only remaining allow.
4. Barrier reporting: with no adoption procedure, the coordinator classified launches it did not perform as cohort-barrier violations. A main-session launch carrying the kickoff marker is already gated by Layer 1 (`enforce-parallel-cohort-barrier.ps1`), so a launch that started was barrier-clear at start; the reported violations were the coordinator's classification, not validator output, or launches without the marker. The destination checkpoint is not available, so the exact cause is unknown.

No hook or validator defect is involved. Once the item records `pr_number` and reaches `ci_green` through the coordinator's durable confirmation, the existing parallel merge branch allows the merge.

## Proposed Fix

### Design summary (what changes where):

1. `.claude/skills/parallel-orchestrate/SKILL.md` (and its byte-identical bundle copy):
   - New subsection `### Adopting an Externally Launched Item (issue #1293)` under `## Per-Item Branch and Worktree Lifecycle`, placed beside `### Resuming a Stopped Item (issue #1274)`, defining the procedure in the section "Adoption procedure" below.
   - Merge-on-Green step 2: one statement that, for an item carrying `external_launch`, the completion signal is durable state read at each scheduling pass, not a completion notification.
   - `## Parallel-Level Checkpoint`: `external_launch` added to the declared optional item fields.
   - `## Nesting Depth`: one statement that items launched by the main-session fallback are registered by the adoption subsection.
2. `.claude/agents/parallel-orchestrator.md` (and its byte-identical bundle copy):
   - `## Checkpoint Persistence`: `external_launch` added to the declared optional item fields.
   - Startup Protocol or `## Cohort Scheduling`: a statement that the coordinator reconciles externally launched items by the skill's adoption subsection.
3. `scripts/harness-generation/sources/rules/parallel-orchestration.md` (source), in the existing `scope-and-backward-compatibility` section: declaration of `items[].external_launch` as an optional, tolerated, not-validated item field that adds no enum member. Regenerated into `.claude/rules/parallel-orchestration.md` and `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`. The generated targets are never hand-edited.

### Adoption procedure (normative content of the new subsection):

1. **Trigger.** Either (a) a main-session message naming the item's `issue_num`, with the agent id, worktree path, and launch time when known; or (b) a coordinator scheduling pass, a resume (Startup Protocol), or a Run Closing re-derivation that finds an item whose `branch_name` is checked out in a live worktree or has an open PR while the checkpoint shows `merge_status` absent or `not_started`. Trigger (b) applies the existing Cache Doctrine (the commands win) to items the coordinator did not spawn.
2. **Preconditions.** An `items[]` record with that `issue_num` exists and its `state` is not `withdrawn`, `blocked`, or `merged`. New items still enter only through `/parallel-add`. Exactly one live worktree holds `refs/heads/<branch_name>` (from `git worktree list --porcelain`), and at most one open PR has that head (from `gh pr list --head <branch_name> --state open`). If any precondition fails, the coordinator registers nothing and reports the failed precondition.
3. **Barrier check before registration.** The coordinator evaluates the per-edge predicate of `## Cohort Barrier and Max-Concurrency Slot Filling` for the item against durable state. When the predicate holds, the external launch is not a cohort-barrier violation and the coordinator does not report it as one. When it fails, the coordinator does not register the item, reports the overlap, and leaves the decision to the operator (for example `/parallel-remove`, or waiting for the predecessor to merge). An adopted item receives no exemption from the Layer 2 validator invariant `PARALLEL_COHORT_BARRIER_VIOLATION`.
4. **Fields written.** `state: in_flight`; `merge_status: worktree_created`, or `pr_open` when an open PR exists; `worktree_path`; `pr_number` and `pr_url` when a PR exists; `worktree_created_at` (the launch time from the main-session notice, otherwise the adoption time); and `external_launch { origin: "main_session", agent_id, adopted_at, basis }`. `branch_name` is already on the item. The coordinator regenerates `parallel-status.md` at this item transition, as for any other.
5. **Completion signal.** For an item carrying `external_launch`, Merge-on-Green step 2 reads durable state at each scheduling pass: the child checkpoint at `worktree_path` (`step9_status`, `ci_gate.head_sha`, `review_outcomes`) and `gh pr checks` through `Invoke-CiGateParser.ps1`. Steps 2 through 4 then apply unchanged, including the concurrent-review join, the Turn-gap rule, and the `headRefOid == ci_gate.head_sha` check.
6. **Merge.** The coordinator writes `merge_status: ci_green` after the durable confirmation and merges with `gh pr merge --merge <PR>` through the existing parallel branch of the merge gate. No `standalone_merge_authorizations` record is written or required.
7. **Concurrency.** An adopted item counts as in flight for `max_concurrency` slot filling from registration. Adoption is never refused for exceeding the cap, because the child is already running and `max_concurrency` is a throughput throttle; the coordinator starts no new item until a slot frees.
8. **No mutation entry.** Adoption appends no `mutations[]` entry and changes no `mutations[].op` enum member, membership, or cohort assignment.
9. **Idempotency.** An adopt notice or reconciliation for an item already registered (by the coordinator's own spawn or an earlier adoption) changes nothing.
10. **Already-merged items.** An item whose PR merged by another route before adoption is recorded directly as `merge_status: merged`, `state: merged`, with `merge_commit_sha` and `merged_at` from `gh pr view`, per the Cache Doctrine.
11. **Run Closing.** `external_launch.agent_id` identifies "the item's own agent" for the worktree-lock decision of Run Closing substep 1. Substep 1 text is otherwise unchanged.

### Boundaries and invariants to preserve:

- The nine enums of `## Enum Ownership (F6/F7/F8 consume, never extend)` are unchanged; in particular `mutations[].op` stays closed.
- The coordinator remains the only writer of the parallel-orchestrator checkpoint; the main session does not write it.
- The merge gate remains fail-closed; no allow path is added or widened.
- Layer 1 and Layer 2 cohort-barrier enforcement apply to adopted items unchanged.
- The skill's level-2 heading sequence is unchanged; the new heading is level 3.
- `.claude/skills/parallel-orchestrate/SKILL.md` and `.claude/agents/parallel-orchestrator.md` stay byte-identical with their bundle copies; the generated rule targets equal the source rendering.

### Dependencies or blocked work:

- None blocking. Issue #1287 is related and independent; this fix does not depend on it.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

- `.claude/skills/parallel-orchestrate/SKILL.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (byte-identical copy)
- `.claude/agents/parallel-orchestrator.md`
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md` (byte-identical copy)
- `scripts/harness-generation/sources/rules/parallel-orchestration.md` (source)
- `.claude/rules/parallel-orchestration.md` and `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` (generated only)
- New test: `tests/scripts/claude-runtime/parallel-external-launch-skill-contract.Tests.ps1`
- New test: `tests/scripts/claude-hooks/enforce-epic-merge-gate.ParallelExternalLaunch.Tests.ps1`
- Updated test: `tests/scripts/dev_tools/test_validate_parallel_state_tolerated_edge_fields.py` (one added case)

#### Functions/classes/CLI commands impacted:

- None in production code. The procedure uses existing commands: `git worktree list --porcelain`, `gh pr list`, `gh pr view`, `gh pr checks`, `Invoke-CiGateParser.ps1`, `Invoke-MergeConfirmationParser.ps1`, and `gh pr merge --merge <PR>`, all within the agent's existing `Bash(git *)` and `Bash(gh *)` grants.

#### Data flow and validation changes:

- New optional item field `items[].external_launch`, written by the coordinator, read by the coordinator for the completion-signal choice and the Run Closing lock decision. No validator reads it.

#### Error handling and logging updates:

- Failed preconditions and a failed barrier check halt registration for that item and are reported by the coordinator with the failed condition named. No new error token is introduced.

#### Rollback/feature-flag considerations (if applicable):

- Documentation and test change only. Rollback is a revert of the change; a checkpoint carrying `external_launch` remains valid after a revert because the field is tolerated.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- `items[].external_launch`: object with `origin` (string, `main_session`), `agent_id` (string; the launched agent's id, or empty when unknown), `adopted_at` (ISO 8601 UTC date-time string), and `basis` (string describing the adoption trigger and the durable evidence used).

#### Required configuration keys and defaults:

- None.

#### Backward-compatibility expectations:

- A checkpoint without `external_launch` validates and behaves exactly as before. A checkpoint with it validates with zero errors in the Python and TypeScript validators, because item records have no closed key set.

#### Performance constraints (latency/throughput/memory):

- Adopted items add one child-checkpoint read and one `gh pr checks` evaluation per scheduling pass per adopted item; no new constraint is introduced.

## Assumptions, Constraints, Dependencies

- Assumptions: the main-session launch uses the kickoff prompt as `## Nesting Depth` prescribes, so the child records `parallel_mode` and `parallel_slug` and Layer 1 gates the launch. The Claude Code worktree lock reason identifies the agent id; this is unverified and is not a merge condition.
- Constraints: no hook, validator, bash, or TypeScript production change; byte parity of mirrored files; generated rule targets produced only by the generator.
- External dependencies: none.

## Data / API / Config Impact

- User-facing or API changes: the coordinator gains a documented adoption procedure; operators can notify the coordinator of a main-session launch by `issue_num`.
- Data or migration considerations: none; the new field is optional.
- Logging/telemetry updates: none.
- Compatibility notes: no enum, CLI flag, or validator contract changes.

## Test Strategy

- Regression tests to add or update:
  - Fail-before (Pester): `tests/scripts/claude-runtime/parallel-external-launch-skill-contract.Tests.ps1`, section-scoped in the manner of `child-worktree-resume-recovery-skill-contract.Tests.ps1`. It asserts, in both copies of the skill, the agent, and the generated rule, the required statements listed in the acceptance criteria. It reads files by repository-relative path and does not diff against `origin/main`. Its failing run on the current tree is recorded under `<FEATURE>/evidence/regression-testing/`.
  - Merge-path guard (Pester): `tests/scripts/claude-hooks/enforce-epic-merge-gate.ParallelExternalLaunch.Tests.ps1`, mocking `Get-ParallelOrchestratorCheckpointContent` and the resolution seam as `enforce-epic-merge-gate.Tests.ps1` does. This guard passes before the change because no hook changes; if the plan names it as the regression test for the merge criterion, a `fail-before-exception.<timestamp>.md` dossier points to the skill-contract suite as the fail-before proof.
  - Tolerance (pytest): one case in `tests/scripts/dev_tools/test_validate_parallel_state_tolerated_edge_fields.py`, following the `observed_resolution` tolerance pattern.
- Unit tests (pytest) for the fixed behavior and boundaries: the tolerance case above, plus the existing surface-contract suites.
- Edge cases and negative scenarios: the merge-gate guard covers the denied `pr_open` case; the skill-contract suite pins the precondition, barrier-refusal, idempotency, already-merged, and cap statements.
- Error handling and logging verification: not applicable beyond the denied merge case.
- Coverage impact: no production code file changes; coverage of the merge gate and validators must not regress.
- Toolchain commands: PowerShell and Python toolchain loops per `.claude/rules/general-code-change.md`; suites run through `.claude/skills/test-execution-policy/scripts/run-test-suite.sh` (`pester` and `pytest`); `Invoke-HarnessGeneration.ps1 -Check`.
- Existing pinning suites to keep green: `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`, `test_parallel_orchestrator_permission_contracts.py`, `test_parallel_issue_adoption_skill_contracts.py`, `test_skill_bundle_contract_repo.py`, `test_push_down_claude_resource_contracts.py`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, the `tests/scripts/claude-runtime/` suites that read the skill or agent (including `parallel-orchestrate-run-closing.Tests.ps1`, `parallel-scheduling-rule-wording.Tests.ps1`, and `parallel-gate-wording.Tests.ps1`), and `tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1`.
- Manual validation steps: none required for merge. End-to-end confirmation of the worktree lock-reason format is a follow-up observation.

## Acceptance Criteria

- [ ] `.claude/skills/parallel-orchestrate/SKILL.md` contains the heading `### Adopting an Externally Launched Item (issue #1293)` inside `## Per-Item Branch and Worktree Lifecycle`, and its level-2 heading sequence is unchanged (`test_parallel_orchestrator_surface_contracts.py` passes).
- [ ] The adoption subsection states the trigger: a main-session notice naming `issue_num`, and reconciliation during a scheduling pass, resume, or Run Closing when `branch_name` has a live worktree or an open PR while `merge_status` is absent or `not_started`.
- [ ] The adoption subsection states the preconditions: an existing `items[]` record whose `state` is not `withdrawn`, `blocked`, or `merged`; exactly one live worktree holding `branch_name`; at most one open PR for that head; and that a failed precondition registers nothing and is reported.
- [ ] The adoption subsection states that the per-edge cohort-barrier predicate is evaluated against durable state before registration, that a failed check registers nothing and is reported to the operator, that a passing check is not reported as a cohort-barrier violation, and that adopted items receive no validator exemption.
- [ ] The adoption subsection names the fields written: `state: in_flight`, `merge_status` (`worktree_created` or `pr_open`), `worktree_path`, `pr_number`, `pr_url`, `worktree_created_at`, and `external_launch` with `origin: "main_session"`, `agent_id`, `adopted_at`, and `basis`.
- [ ] `## Per-Item Merge to Main (Merge-on-Green)` step 2 states that, for an item carrying `external_launch`, the completion signal is durable state (the child checkpoint at `worktree_path` and `gh pr checks` through `Invoke-CiGateParser.ps1`) read at each scheduling pass.
- [ ] The skill states that an adopted item is merged with `gh pr merge --merge <PR>` through the existing parallel branch of the merge gate after `merge_status: ci_green`, and that no `standalone_merge_authorizations` record is written or required.
- [ ] The skill states that an adopted item counts as in flight for `max_concurrency` and that adoption is never refused for exceeding the cap.
- [ ] The skill states that adoption appends no `mutations[]` entry and changes no `mutations[].op` enum member.
- [ ] The skill states that adoption of an already-registered item changes nothing (idempotency), that an item whose PR already merged is recorded as `merged` with `merge_commit_sha` and `merged_at` from `gh pr view`, and that `external_launch.agent_id` identifies the item's own agent for the Run Closing worktree-lock decision.
- [ ] `## Parallel-Level Checkpoint` of the skill lists `external_launch` among the declared optional item fields, and `## Nesting Depth` states that fallback launches are registered by the adoption subsection.
- [ ] `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` is byte-identical to `.claude/skills/parallel-orchestrate/SKILL.md` (`test_push_down_claude_resource_contracts.py` passes).
- [ ] `.claude/agents/parallel-orchestrator.md` lists `external_launch` among the declared optional item fields in `## Checkpoint Persistence` and directs the coordinator to reconcile externally launched items by the skill's adoption subsection; its bundle copy under `extensions/drm-harness/resources/claude-customizations/.claude/agents/` is byte-identical, and its `tools:` list is unchanged (`test_parallel_orchestrator_permission_contracts.py` passes).
- [ ] `scripts/harness-generation/sources/rules/parallel-orchestration.md` declares `items[].external_launch` in its scope-and-backward-compatibility section as an optional, tolerated, not-validated item field that adds no enum member; `.claude/rules/parallel-orchestration.md` and its bundle copy equal the generator rendering, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [ ] New Pester suite `tests/scripts/claude-runtime/parallel-external-launch-skill-contract.Tests.ps1` asserts the adoption heading, the `external_launch` field name, the barrier check before registration, the durable-state completion signal, and the no-`standalone_merge_authorizations` statement across the skill, agent, and generated rule copies; a failing run on the pre-change tree and a passing run after the change are recorded under `<FEATURE>/evidence/regression-testing/`.
- [ ] New Pester suite `tests/scripts/claude-hooks/enforce-epic-merge-gate.ParallelExternalLaunch.Tests.ps1` passes and shows that `gh pr merge --merge <N>` for a parallel item carrying `external_launch` with `merge_status: ci_green` and matching `pr_number` is allowed with no `standalone_merge_authorizations` key, and that the same item at `merge_status: pr_open` is denied with `EPIC_MERGE_GATE_BLOCKED`; the suite uses mocks only (no temporary files, no live `gh` or `git`).
- [ ] A new case in `tests/scripts/dev_tools/test_validate_parallel_state_tolerated_edge_fields.py` shows that a parallel-orchestrator checkpoint whose item carries `external_launch` validates with zero errors.
- [ ] No file under `.claude/hooks/`, `.codex/hooks/`, `.claude/lib/bash/`, `.claude/lib/parallel-admission/`, `scripts/dev_tools/` (production), or `extensions/drm-harness/src/` changes on the branch.
- [ ] The existing pinning suites named in the Test Strategy pass, and the full PowerShell and Python toolchain loops complete in one clean pass.

## Risks & Mitigations

- Technical or operational risks:
  - A reviewer may read `external_launch` as an undeclared schema extension. Mitigation: the field is declared in the rule source in the same change, follows the `mergeable_conflicts_resolved` tolerated-not-validated precedent, and adds no enum member.
  - An unknown launch time records the adoption time as `worktree_created_at`, which can understate an earlier overlap for the Layer 2 temporal reading. Mitigation: the barrier check at adoption.
  - A barrier-failing external launch remains outside the checkpoint until the operator acts. This is a disclosed trade: registering it would block the coordinator's stop through Layer 2 with no in-run remedy.
  - Mirror drift between the skill or agent and its bundle copy. Mitigation: edit each pair together and run the byte-parity and generator checks.
- Mitigations and rollbacks: revert the change; checkpoints carrying the field remain valid.

## Rollout & Follow-up

- Release/rollout steps: merge to `main`; the bundle copies reach destinations through the normal push-down.
- Post-fix monitoring or clean-up tasks: confirm the Claude Code worktree lock-reason format for a main-session-launched agent; reconsider a dedicated adopt entry point after issue #1287.
- Links: issue #1293; related issue #1287; research `.dev/active/1293-coordinator-cannot-adopt-external-child/research/research.2026-12-31T01-26.md`.
