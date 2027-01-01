# parallel-coordinator-blocks-on-one-child (Spec)

- **Issue:** #1287
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T19-50
- **Status:** Approved for planning
- **Version:** 1.0
- **Work Mode:** full-bug (acceptance criteria source: this file only)
- **Design basis:** `.dev/active/1287-parallel-coordinator-blocks-on-one-child/research/research.2026-12-31T00-34.md`

## Context

The parallel coordinator (`parallel-orchestrator`) delegates a child `Agent(orchestrator)` per item and, in practice, waits on one item at a time. While it waits, it does not read queued messages (they arrive only at its next tool round), does not notice other items whose CI has gone green, and does not merge other items.

Environment:
- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-run` with three items, in a destination repository
- Data source or fixture: not applicable

Impact: a parallel run serializes on its slowest in-flight item. Owner directives sent during that time are not acted on, and green pull requests of other items stay unmerged until the main session intervenes.

## Repro & Evidence

Steps to Reproduce:
1. Start a parallel run with three items.
2. Let the coordinator delegate the child orchestrator of one item.
3. While that child runs, send the coordinator an owner directive, and let another item's pull request reach green CI.

Expected:
- The coordinator launches item children in the background and stays responsive.
- On each child completion or CI-green signal, it merges that item.
- It processes incoming messages between events.

Actual:
- The coordinator's `next_step` was `await_item_11_done` for over an hour.
- An owner scheduling directive sent mid-run waited in its queue the whole time.
- Item 13's pull request reached green CI and sat unmerged until the main session merged it by hand.

Logs:
- Coordinator checkpoint `next_step: await_item_11_done` for more than one hour.

Current-tree status: research section 1 confirms the defect is not fixed on the current tree. No parallel surface defines an event loop, names the events the coordinator reacts to, or fixes the `next_step` value while items are in flight.

## Scope & Non-Goals

- In scope:
  - Prose changes to the parallel coordinator skill and agent and their bundle copies (the four files listed under `#### Files/modules to change:`).
  - One new Pester contract suite, `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`, that pins the new wording in all four files.
- Out of scope / non-goals:
  - Adopting a child orchestrator launched by the main session (issue #1293). The event loop covers only items the coordinator launched and recorded in `items[]`.
  - Any change to hooks, scripts, validators, schemas, enums, rules, settings, or the agent `tools:` list.
  - The epic surface (`.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`), which is hash-pinned and is not edited.
  - `.claude/skills/parallel-run/SKILL.md` and its bundle copy, which delegate all behavior to `parallel-orchestrate` and need no change.
  - The `## Nesting Depth` main-session fallback, in which no coordinator runs.
- Explicitly excluded systems: Codex and `.agents` surfaces. No `.agents/skills/parallel-orchestrate/SKILL.md`, `.codex/agents/parallel-orchestrator*`, or `.github` parallel orchestrator agent exists (research section 4), so there is nothing to mirror.

## Root Cause Analysis

The parallel surfaces specify how an item is first launched (`run_in_background: true`) but do not specify what the coordinator does between launches and completions. The specific causes, with citations from research section 2:

1. **No specified event-driven coordinator loop.** No text on any parallel surface defines a loop over in-flight items, names the events the coordinator reacts to, or forbids blocking on one item.
2. **Merge reachable only after the item's own child returns.** `## Per-Item Merge to Main (Merge-on-Green)` step 2 starts "On child completion". Nothing directs the coordinator to re-read CI for an open item pull request whose child has not yet reported, so item 13's green pull request produced no action.
3. **Unbounded and 90-minute single-item polls.** The **Turn gap** paragraph polls `gh pr checks` "until the conclusion is terminal" with no instruction to service other items, and step 3 confirms the merge "Every 30 seconds, for at most 90 minutes" as an inline wait on one item.
4. **Re-delegations without `run_in_background: true`.** `## Per-Item Merge-Conflict Handling` and the turn-gap re-delegation do not restate the spawn parameters, so a re-delegation can be issued as a foreground, blocking `Agent` call.
5. **No trigger named for slot refill.** `## Cohort Barrier and Max-Concurrency Slot Filling` says "refill each freed slot" without naming the event that causes the refill.
6. **No `next_step` value for waiting.** `## Parallel-Level Checkpoint` lists `next_step` as a written field with no waiting value, so the coordinator composed the per-item value `await_item_11_done`, and agent `## Startup Protocol` step 4 resumes from that value with no defined loop to re-enter.

Runtime facts that shape the fix (research section 3): a background `Agent` call returns at once and its result arrives as a later completion notification; a CI transition on GitHub is not a notification; a background Bash command sends the coordinator a notification when it ends; and in `claude -p` and SDK runs a background nested subagent that outlasts its parent reports to the main conversation instead.

## Proposed Fix

### Design summary (what changes where):

Approach A of research section 7: specify a coordinator event loop in the skill and agent prose, using tools the agent already has (`Agent` with `run_in_background: true`, and `Bash(gh *)` for background watchers). Re-point the existing per-item procedure steps at the loop, and pin the wording with a new Pester contract suite. Approaches B (tick script plus hook) and C (`Bash(sleep *)` grant) are rejected for the reasons recorded in research section 7.

The fix is stated as the following numbered rules. Each rule is written into the skill subsection `### Coordinator Event Loop (issue #1287)` and summarized in the agent subsection `### Event Loop`.

- **R1 — Background launch and re-delegation only.** Every `Agent(orchestrator)` call for an item, the first spawn and every re-delegation (turn gap, merge conflict, merge-group CI failure), uses the spawn parameters of `## Parallel-Mode Kickoff Parameter`, including `run_in_background: true`. The coordinator never issues a foreground `Agent` call for an item.
- **R2 — Loop until every item is terminal.** After the first launch batch, the coordinator runs the event loop until every non-withdrawn item is terminal (`merge_status` `merged`, `worktree_removed`, `blocked_ci_loop_limit`, or `blocked_drift`, or `state` `withdrawn`). Each iteration handles one event and then re-evaluates every in-flight item.
- **R3 — Event sources.** The loop reacts to: (a) a child completion notification; (b) the completion of a background `gh pr checks <PR> --watch` armed for each open item pull request, or an equivalent bounded background wake source; (c) a due merge-confirmation re-read, woken by a bounded background wait (for example `gh run watch` on the merge-group run) or by the next other event; (d) an incoming message from the launching agent or the owner.
- **R4 — Per-event sweep of every open item.** On every event, regardless of which item produced it, the coordinator runs the durable `gh pr view` and `gh pr checks` re-read of `## Per-Item Merge to Main (Merge-on-Green)` step 2 for every item whose `merge_status` is `pr_open` or `ci_green`, merges each item that satisfies the existing `ci_green` conditions, and then refills freed slots under the per-edge barrier and `max_concurrency`. This sweep is the named trigger for slot refill. Existing gates (head SHA match, concurrent review join, CI-dependent check-offs, merge gate) are unchanged.
- **R5 — Process queued messages between events.** Every foreground command is kept short so a queued message is read at the next tool round. The coordinator acts on a message (scheduling, status request, or an owner directive recorded per the `owner-directives` skill) before arming the next wait.
- **R6 — No foreground wait on a single item.** No foreground command waits on one item. `--watch`, `gh run watch`, and merge-confirmation waits run only as bounded background Bash commands, at most one per open pull request. The turn-gap poll and the step 3 merge confirmation are per-event re-reads, not inline loops.
- **R7 — Never finish while an item is in flight.** The coordinator does not end its run while any item is non-terminal, and it keeps at least one wake source armed (a running child or a background watcher) at all times while it waits.
- **R8 — Fixed waiting `next_step`.** While waiting, the coordinator writes the single fixed value `next_step: event_loop`, with the in-flight set derivable from `items[]`. It never writes a per-item value such as `await_item_<n>_done`. Each handled event updates `last_updated` and appends a `completed_steps` entry.
- **R9 — Resume from durable state.** On resume with `next_step: event_loop`, the coordinator re-derives state from `git worktree list --porcelain`, `git branch`, and `gh pr view` (the existing cache doctrine of `.claude/rules/parallel-orchestration.md`), re-arms one watcher per open pull request, and re-enters the loop. Notifications are wake signals only; no decision is taken from notification content without the durable re-read.
- **R10 — 90-minute bound from recorded enqueue time.** The merge-confirmation bound of 90 minutes is measured from the enqueue time recorded in a `completed_steps` entry when `gh pr merge` was issued, and is evaluated at each per-event re-read; it is not a blocking wait. When the bound is exhausted, the existing `awaiting_merge_queue` outcome applies unchanged.

### Boundaries and invariants to preserve:

- Only `###` headings are added. No `##` heading is added to, removed from, or renamed in either file, so the `##` heading counts and order pinned by `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py` are unchanged.
- Every fragment pinned by `SECTION_OBLIGATION_CASES` in `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`, by `tests/scripts/dev_tools/merge_queue_documentation_expectations.py`, and by `MERGE_ON_GREEN_FRAGMENTS` in `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py` is preserved verbatim when the turn-gap and step 3 sentences are reworded.
- The fragments of `MERGE_ON_GREEN_SUPERSEDED` ("when the check conclusion must be re-read" and "its checks are green") are not introduced into the merge step of either skill copy.
- No new write target: any new sentence that records state names only `artifacts/orchestration/parallel-orchestrator-state.json` or `.dev/parallel/<slug>/...`, both already granted to the agent, so `test_parallel_orchestrator_permission_contracts.py::test_every_prescribed_parent_write_target_has_a_persona_write_grant` stays green.
- `### Run Closing` in both files is not edited; it starts only after the loop ends.
- Each source file and its bundle copy are byte-identical after the change (they are byte-identical on the current tree).
- `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md` are not edited (hash-pinned by `PINNED_FROZEN_SURFACE_HASHES`).

### Dependencies or blocked work:

- None blocking. Issue #1293 (adopting a child launched by the main session) is related and stays separate.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

Production (Markdown only):
1. `.claude/skills/parallel-orchestrate/SKILL.md`
2. `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`
3. `.claude/agents/parallel-orchestrator.md`
4. `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`

The set of four files is derived in `## Numeric Derivation Evidence` of the research record. None of the four is generated; each source and its bundle copy are edited together by hand.

Test:
5. `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` (new).

#### Functions/classes/CLI commands impacted:

Skill (`.claude/skills/parallel-orchestrate/SKILL.md` and bundle copy):
- Add `### Coordinator Event Loop (issue #1287)` at the end of `## Per-Item Branch and Worktree Lifecycle`, before `### Resuming a Stopped Item (issue #1274)`, carrying R1 to R10.
- `## Per-Item Merge to Main (Merge-on-Green)`: state that the per-item procedure runs as a handler inside the loop for every in-flight item on each event (R4); reword the **Turn gap** poll and the step 3 confirmation as bounded per-event re-reads (R6, R10); state that the turn-gap and merge-group CI failure re-delegations use `run_in_background: true` (R1).
- `## Per-Item Merge-Conflict Handling`: state that each re-delegation uses the spawn parameters of `## Parallel-Mode Kickoff Parameter`, including `run_in_background: true` (R1).
- `## Cohort Barrier and Max-Concurrency Slot Filling`: name the per-event sweep of the loop as the trigger for slot refill (R4).

Agent (`.claude/agents/parallel-orchestrator.md` and bundle copy):
- Add `### Event Loop` under `## Delegation Model`, summarizing R1 to R10 and citing the skill subsection by heading.
- Amend `## Startup Protocol` step 4 so that resume from `next_step: event_loop` re-derives durable state, re-arms watchers, and re-enters the loop (R9).

No CLI command, script, or function changes.

#### Data flow and validation changes:

- `next_step` takes the value `event_loop` while the coordinator waits. `next_step` is a free string under invariant 1 of `.claude/rules/parallel-orchestration.md`, so no validator, schema, or enum changes.
- The merge enqueue time used by R10 is recorded in a `completed_steps` entry, not in a new checkpoint field.

#### Error handling and logging updates:

- None beyond the existing outcomes. The `awaiting_merge_queue`, `not_queued`, `closed`, and conflict outcomes of step 3 keep their meaning; only the wait that reaches them changes from an inline poll to a per-event re-read.

#### Rollback/feature-flag considerations (if applicable):

- No feature flag. Rollback is a revert of the prose and the new test file.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- Checkpoint `artifacts/orchestration/parallel-orchestrator-state.json`: `next_step` is `event_loop` while any item is in flight and the coordinator is waiting; no per-item `await_item_*` value is written.
- Background watcher commands: `gh pr checks <PR> --watch` per open pull request, and `gh run watch` for a merge-group run, both run as background Bash commands under the existing `Bash(gh *)` grant.

#### Required configuration keys and defaults:

- None.

#### Backward-compatibility expectations:

- A checkpoint written before the change with a per-item `next_step` value remains valid; on resume, R9 re-derives durable state and re-enters the loop.
- The child orchestrator contract (`.claude/skills/orchestrate/SKILL.md`) is unchanged.

#### Performance constraints (latency/throughput/memory):

- The per-event sweep issues one `gh pr view` and one `gh pr checks` per open pull request per event. Watchers are bounded to one per open pull request (R6). No other constraint applies.

## Assumptions, Constraints, Dependencies

- Assumptions: the Claude Code runtime delivers a completion notification to the coordinator when a background subagent or a background Bash command ends (research section 3, quoted from the sub-agents documentation).
- Constraints: the research Q5 constraints listed under `### Boundaries and invariants to preserve:` apply. The new Pester file stays under 500 lines, reads committed files only, creates no file, starts no process, and leaves no global or environment state.
- External dependencies: none.

## Data / API / Config Impact

- User-facing or API changes: coordinator behavior during `/parallel-run` (responsiveness, merge timing). No command or flag changes.
- Data or migration considerations: none.
- Logging/telemetry updates: none.
- Compatibility notes: no config schema or versioning change; the bundle copies change with their sources.

## Test Strategy

- Regression test to add: `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`, modeled on `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`. It reads the two skill copies and the two agent copies with `Get-Content`, extracts `### Coordinator Event Loop (issue #1287)` and `### Event Loop`, and contains these `It` blocks (names are binding for traceability):
  - T1 `skill event-loop subsection exists in both skill copies`
  - T2 `agent event-loop subsection exists under Delegation Model in both agent copies`
  - T3 `every item launch and re-delegation names run_in_background true`
  - T4 `loop runs until every non-withdrawn item is terminal`
  - T5 `loop names child completion, background gh pr checks --watch, merge-confirmation re-read, and incoming messages as events`
  - T6 `every event re-reads CI of every open item and merges each green item`
  - T7 `slot refill is triggered by the per-event sweep`
  - T8 `queued messages are processed before the next wait is armed`
  - T9 `no foreground wait on a single item`
  - T10 `coordinator never finishes while an item is in flight and keeps a wake source armed`
  - T11 `waiting next_step is event_loop and no copy contains await_item_`
  - T12 `resume rebuilds from git and gh durable state and re-arms watchers`
  - T13 `90-minute merge-confirmation bound is measured from recorded enqueue time`
  - T14 `skill copies are byte-identical and agent copies are byte-identical`
- Fail-before / pass-after: the suite fails on the current tree (subsections and tokens absent) and passes after the change. Both runs are recorded under `.dev/active/1287-parallel-coordinator-blocks-on-one-child/evidence/regression-testing/` with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`; Pester counts are read from `artifacts/pester/pester-junit.xml`.
- Existing suites that must stay green without modification: `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`, `tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py`, `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py`, `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py`, `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`, `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`, and the other suites listed in research section 5 that read `parallel-orchestrate` text.
- Coverage impact: none on production code; the change adds no production PowerShell, Python, or TypeScript.
- Toolchain: PowerShell (Invoke-Formatter, PSScriptAnalyzer, Pester) for the new test file; the Python contract suites above for the pinned fragments; `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` to confirm no drift finding for the `shared` parity entry whose `.agents` target is absent.
- Manual validation: not required; runtime behavior is not mechanically testable in CI, and the contract suite proves the specified wording.

## Acceptance Criteria

- [x] AC1 (R1): Every first spawn and every re-delegation of an item `Agent(orchestrator)` in both skill copies (event-loop subsection, **Turn gap** paragraph, merge-group CI failure in step 3, and `## Per-Item Merge-Conflict Handling`) names `run_in_background: true`, and the event-loop subsection states that no foreground `Agent` call is issued for an item. Verified by T1 and T3.
- [x] AC2 (R2): The skill event-loop subsection states that the loop runs until every non-withdrawn item is terminal and names the terminal states `merged`, `worktree_removed`, `blocked_ci_loop_limit`, `blocked_drift`, and `withdrawn`. Verified by T4.
- [x] AC3 (R3): The skill event-loop subsection names child completion notifications, a background `gh pr checks <PR> --watch` per open pull request or an equivalent bounded background wake source, merge-confirmation re-reads, and incoming messages as the events of the loop. Verified by T5.
- [x] AC4 (R4): The skill states that on every event the coordinator re-reads CI of every item with `merge_status` `pr_open` or `ci_green` through the step 2 re-read, regardless of which item produced the event, and merges each item that meets the `ci_green` conditions; `## Per-Item Merge to Main (Merge-on-Green)` states that its procedure runs inside the loop. Verified by T6.
- [x] AC5 (R4): `## Cohort Barrier and Max-Concurrency Slot Filling` names the per-event sweep of the loop as the trigger for refilling a freed slot. Verified by T7.
- [x] AC6 (R5): The skill event-loop subsection states that foreground commands are kept short and that queued messages, including owner directives handled per the `owner-directives` skill, are processed before the next wait is armed. Verified by T8.
- [x] AC7 (R6): The skill states that no foreground command waits on a single item, that `--watch`, `gh run watch`, and merge-confirmation waits run only as bounded background commands, and that the turn-gap poll and the step 3 confirmation are per-event re-reads. Verified by T9.
- [x] AC8 (R7): The skill and agent event-loop subsections state that the coordinator does not finish while any item is non-terminal and keeps at least one wake source armed. Verified by T2 and T10.
- [x] AC9 (R8): The skill and agent state that the waiting `next_step` value is `event_loop`, and no skill or agent copy contains the string `await_item_`. Verified by T11.
- [x] AC10 (R9): Agent `## Startup Protocol` step 4 and the skill event-loop subsection state that resume from `next_step: event_loop` re-derives state from `git worktree list --porcelain`, `git branch`, and `gh pr view`, re-arms watchers for open pull requests, and re-enters the loop. Verified by T12.
- [x] AC11 (R10): Step 3 of `## Per-Item Merge to Main (Merge-on-Green)` states that the 90-minute merge-confirmation bound is measured from the enqueue time recorded in a `completed_steps` entry and evaluated at each per-event re-read, not as a blocking wait. Verified by T13.
- [x] AC12 (mirror parity): `.claude/skills/parallel-orchestrate/SKILL.md` is byte-identical to `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md`, and `.claude/agents/parallel-orchestrator.md` is byte-identical to `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md`. Verified by T14 and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`.
- [x] AC13 (regression evidence): `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1` has a recorded failing run on the pre-change tree and a recorded passing run after the change under `evidence/regression-testing/` of this feature folder.
- [x] AC14 (preserved contracts): Only `###` headings are added; `test_parallel_orchestrator_surface_contracts.py`, `test_completion_gate_documentation_contracts.py`, `test_ci_gate_all_checks_contracts.py::test_merge_on_green_always_rereads_every_check` (including absence of the `MERGE_ON_GREEN_SUPERSEDED` fragments), `test_parallel_orchestrator_permission_contracts.py`, and `parallel-orchestrate-run-closing.Tests.ps1` pass without modification.
- [ ] AC15 (scope): The branch diff changes no hook, script, validator, schema, rule, settings file, or agent `tools:` list, and does not edit `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`, or `.claude/skills/parallel-run/SKILL.md`; `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [x] AC16 (toolchain): The PowerShell toolchain (format, lint, Pester) passes in one clean pass on the new test file, and the new file is under 500 lines.

## Risks & Mitigations

- Technical risk: a reworded turn-gap or step 3 sentence drops a pinned fragment or reintroduces a superseded one. Mitigation: preflight grep of each pinning test for each rewritten sentence; AC14.
- Technical risk: source and bundle copies drift. Mitigation: edit each pair in one task; T14 and AC12.
- Operational risk: compliance with the loop is behavioral; the contract suite proves the wording, not runtime behavior. Mitigation: this matches every other coordinator procedure in the repository; a hook that denies foreground `Agent(orchestrator)` calls from `parallel-orchestrator` remains a possible follow-up if the prose loop proves insufficient.
- Rollback: revert the commit; no data or configuration migration is involved.

## Rollout & Follow-up

- Release/rollout: the bundle copies reach destination repositories on the next push-down release.
- Follow-up: issue #1293 (adopting an externally launched child). Optional future hook enforcement of R1 (research section 7, approach B).
- Links: issue https://github.com/drmoisan/drm-copilot/issues/1287; research `.dev/active/1287-parallel-coordinator-blocks-on-one-child/research/research.2026-12-31T00-34.md`.
