# parallel-coordinator-event-loop-gaps (Spec)

- **Issue:** #1356
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01
- **Status:** Approved for planning
- **Version:** 0.2

## Context
The coordinator event loop of the parallel run (issue #1287, PR #1352) leaves several events undefined. In its first real run, a pull request merged outside the coordinator left the item's review records behind, and the coordinator had to add its own watcher.

Environment: Debian 13 (Linux 6.12); `/parallel-run` with an open run and one item in flight (#1007, PR #1353); run `open-bugs-20261230`, 2026-12-31.

Impact / Severity: Medium. Records can be lost from `main`, and a run can stop making progress without a report.

Terms: **skill** is `.claude/skills/parallel-orchestrate/SKILL.md`; **agent** is `.claude/agents/parallel-orchestrator.md`; **loop** is the skill section `### Coordinator Event Loop (issue #1287)`; **sweep** is the check of every in-flight item that runs on each event.

## Repro & Evidence
Steps to Reproduce:
1. Start one item in an open parallel run and let its child open a pull request.
2. Merge the pull request outside the coordinator as soon as CI is green, while the child is still recording its review.
3. Let the coordinator handle the events until no item is in flight.

Expected: the procedure defines one reaction for every event that can occur, and the coordinator never waits for an event that cannot arrive.

Actual, observed in the run:
- No event reports that a child opened a pull request. The coordinator added its own watcher.
- The child pushed review files, stage timing, and its last acceptance criterion after the outside merge, so they are not on `main` (commit `593fe272a`, pushed after merge commit `505d8db04`).
- No waiting value is defined for an open run with no item in flight. The coordinator recorded `await_admission_or_close` on its own.

Actual, found by reading: the coordinator can wait without end when a merge confirmation expires, a pull request is closed without a merge, a child halts before it opens a pull request, or an item waits for a blocked neighbour.

## Scope & Non-Goals
- In scope: the text of the skill and the agent, their bundle copies, the event-loop contract test, and one acceptance test per validator language.
- Out of scope / non-goals: any hook, validator source, schema, enum, rule, settings, or script change; any edit to the `orchestrate` or `atomic-plan-contract` skill; adopting children launched by the main session (issue #1293).
- Explicitly excluded systems, integrations, or datasets: Codex, `.agents`, and `.github`. They contain no counterpart of this skill or agent, although the issue text mentions one.

## Root Cause Analysis
- The loop lists wake sources instead of events with reactions. Its watchers need an existing pull request and have no stated time limit, so they cannot detect a new pull request.
- The loop ends only when every item is terminal. An item that cannot advance never becomes terminal, so this rule cannot be met.
- The outside-merge case has no check for work that is missing from `main`.

## Proposed Fix

### Design summary (what changes where):
The loop gets one event table, one timer, a stopped-item rule, and an exit rule. Every other section and the agent point to the table instead of stating a second reaction.

**Event table.** Each event has exactly one reaction. The skill may shorten the wording but keeps every event. "Returned" means the child is not running.

| Event | Reaction | Recorded values |
|---|---|---|
| Pull request opened | Record it. The CI rows below apply from this sweep on. | `pr_number`, `pr_url`, `merge_status: pr_open` |
| CI green, child returned, all merge conditions met | Merge by the existing merge procedure. | `merge_status: ci_green`; enqueue time in `completed_steps` |
| CI green or failed, child returned, its own CI gate or another merge condition not met | Re-delegate the child once to resume at its CI gate (existing turn-gap rule). | `merge_status: pr_open` |
| CI pending with the child returned, or an issued merge not confirmed, 90 minutes or less | Read again at the next event; do not merge again. | First-seen time of the head, or enqueue time, in `completed_steps` |
| CI pending, child returned, more than 90 minutes since the head was first seen | Stopped item, reason `ci_pending_timeout`. | `merge_status: pr_open` |
| Merge command issued, confirmation pending, more than 90 minutes | Stopped item, reason `awaiting_merge_queue`. | `merge_status: ci_green` |
| Merge command issued, merge confirmed | Record the merge by the existing procedure. | `state: merged`, `merge_status: merged`, `merge_commit_sha`, `merged_at` |
| Merge conflict, or pull request left the merge queue | Apply the existing conflict or merge-group CI procedure, including its limit. | As that procedure states |
| Merge command refused or failed without a conflict | Stopped item, reason `merge_command_failed`. | `merge_status: ci_green` |
| CI result, outside merge, or closure of its pull request while the child is running | Do not merge. Wait for the child to return. | `merge_status: pr_open`; the change in `completed_steps` |
| Merged by someone else, child returned, no work left over | Confirm by ancestry, then record the merge. | `state: merged`, `merge_status: merged`, `merge_commit_sha`, `merged_at` |
| Merged by someone else, child returned, work left over | List the work, then re-delegate the child once to open one follow-up pull request. | `merge_status: pr_open`; the list in `completed_steps` |
| Closed without merge, child returned | Stopped item, reason `pr_closed`. | `merge_status: pr_open` |
| Child returned, no pull request exists | Stopped item, reason `child_halted`. | `merge_status: worktree_created` |
| Child returned `AGENT_TOOL_UNAVAILABLE:` | Halt the run by the existing startup rule. | `blocked_reason: spawn_agent_unavailable` |
| Re-delegated child returned without progress | Stopped item, reason `no_progress`. This row takes precedence over a second re-delegation. | `merge_status` unchanged |
| Child running, and its branch head, pull request, and checkpoint `last_updated` all unchanged for 3 hours | Report it once as `child_silent`; do not start a second child. | `completed_steps` entry with the time of the last change |
| Item reached an existing terminal block | Release its slot and report it. | `blocked_ci_loop_limit` or `blocked_drift`, as today |
| Item waits for a stopped or blocked neighbour | Keep it held and report the neighbour's number. | `merge_status: not_started` |
| Message from the owner or the launching agent | Act on it before the next wait is armed. | As the message requires |
| Timer ended, no item changed | Arm the timer again when its conditions hold. | None |
| Nothing can advance, open run, nothing stopped, blocked, or held | Report and end the turn. | `next_step: await_admission_or_close` |
| Nothing can advance, stopped, blocked, or held items remain, either mode | Report each item, its reason, and the command that continues it; end the turn. | `next_step: await_owner_decision` |
| Every non-withdrawn item merged, closed run | Run Closing, as today. | Existing values |

"Without progress" means the same pull request head and the same gate result as before the re-delegation, or work still left over with no follow-up pull request.

**Timer (D1).** One background `sleep 1200` (20 minutes) serves the whole run. It is armed at the end of a sweep only when none is running and at least one item is in flight and not stopped. It replaces the watcher per pull request. Its end is an event and runs the same sweep.

**Sweep lookup (D2).** For each in-flight item the sweep runs `gh pr list --head <branch> --state all --json number,state,url` and uses the entry with the highest number.

**Outside merge (D3).**
- Kickoff element 1 carries a standing instruction: if its pull request was merged before its work was finished, the child finishes and pushes the work, opens one further pull request from the same branch to `main` when the branch still holds work that is not on `main`, and runs S9 on that pull request. The re-delegation carries the same instruction.
- After the child returns, the coordinator lists the work left over: `git fetch origin main`, then `git log --no-merges --format=%h --name-status <merged headRefOid>..<branch> ^origin/main`, then `git -C <worktree> status --porcelain`. A failed command is not an empty result.
- The follow-up pull request passes the normal gates. The skill states in one sentence why the records-only route is not used: it refuses `spec.md`, plan files, changed evidence, and code, and it is closed while the child works.

**Stopped item (D4).** The item keeps `state: in_flight` and its recorded `merge_status`. The reason goes into `completed_steps`. Its slot is released, conflicting neighbours stay held, other lanes continue, and the item is reported. A later sweep that finds a changed pull request state, head, or CI result handles that change as a new event. On a resume through `/parallel-run` or `/parallel-add`, each stopped item is swept again as a new event, and its child may be re-delegated once, subject to a free slot. `/parallel-remove` with `abandon` or `detach` is the other exit. Items at an existing terminal block keep their present rules.

**Exit (D5).** The coordinator ends its turn with a report when no child is running, no merge confirmation is inside its 90 minutes, no CI result is pending for an open pull request that the loop still handles, and no item can start. It does not claim completion. An item at `blocked_ci_loop_limit` or `blocked_drift` counts as blocked; `/parallel-remove` rejects it, so the report does not offer that command for it.

### Boundaries and invariants to preserve:
- The merge conditions, the per-edge barrier, the background-only launch rule, and the remediation limits do not change.
- `next_step: event_loop` stays the value while the loop waits. No value names a single item.
- The kickoff prompt keeps its present elements; only text inside element 1 is added.
- `state: blocked` is not used for a stopped item, because it would remove the withdrawal route and the protection of conflicting neighbours.

### Dependencies or blocked work:
None.

### Implementation strategy (what changes, not sequencing):
Replace or merge existing text. Do not add a second statement of a reaction.

#### Files/modules to change:
- The skill: loop, slot rule, kickoff element 1, merge steps 2 and 3, and the checkpoint sentence on the pull request fields.
- The agent: `"Bash(sleep *)"` in the tools list (required by the permission contract test), startup step 4, and a shorter `### Event Loop` that points to the skill.
- Their byte-identical copies under `extensions/drm-harness/resources/claude-customizations/.claude/`.
- `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`.
- `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state.py`, `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts`, and `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`.

#### Functions/classes/CLI commands impacted:
None. `/parallel-run` and `/parallel-add` resume through the changed procedure text.

#### Data flow and validation changes:
None (D6). `next_step` is a free string in the validators, so both new values are already accepted. The tests pin this.

#### Error handling and logging updates:
Each stopped item has a reason in `completed_steps` and in the report.

#### Rollback/feature-flag considerations (if applicable):
Revert the commit. No data migration is needed.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
The skill's event table is a Markdown table whose first column is the event. The contract test parses it.

#### Required configuration keys and defaults:
None. The timer (1200 seconds) and both limits (90 minutes) are stated in the skill.

#### Backward-compatibility expectations:
A checkpoint with an earlier `next_step` value resumes as today. A child launched before this change receives the outside-merge instruction through the re-delegation.

#### Performance constraints (latency/throughput/memory):
At most one timer runs. A change that no notification reports is found within about 20 minutes.

## Assumptions, Constraints, Dependencies
- Confirmed: GitHub keeps `headRefOid` at the merged head after later pushes (PR #1353). `--require-pr-creation-ready` does not read an existing `pr_gate`, so a second pull request from the same branch is possible. `gh pr close` succeeds on an already closed pull request.
- Constraint: the agent file does not grow, and the skill grows by at most 3,500 bytes (raised from 2,500 after the preflight draft showed that the table alone needs about 3,600).
- External dependencies: none added.

## Data / API / Config Impact
- User-facing: the coordinator's end report names stopped and held items and the command that continues each one.
- Data, migration, and schema: no change.
- Permissions: the agent's tools list gains `"Bash(sleep *)"`. `.claude/settings.json` does not change.

## Test Strategy
- Regression test: the event-loop contract suite, with superseded assertions replaced. It fails on the unchanged text and passes after the change. It verifies the text; it does not run a coordinator.
- Validator cases: one per language. They record existing behavior, so they also pass before the change.
- Negative cases: a duplicate event, a missing required event, or an empty reaction cell fails the table test.
- Isolation: checkpoints are built in memory; no temporary files.
- Coverage: no production code changes. The baseline and final figures are recorded and must not fall.
- Toolchain: format, lint, type check, and test for PowerShell, Python, and TypeScript, plus `Invoke-HarnessGeneration.ps1 -Check`.
- Manual validation: none.

## Acceptance Criteria
"Contract suite" is `tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1`. It checks the repository copies and the bundle copies.

- [x] AC1: The skill's event table contains every event of the event table in this spec. Each event is unique and has one non-empty reaction. Verified by a contract suite test that parses the table.
- [x] AC2: The loop states one background `sleep 1200` for the whole run, armed only when none is running and an item is in flight and not stopped, and the agent's tools list contains `"Bash(sleep *)"`. Verified by the contract suite and `test_parallel_orchestrator_permission_contracts.py`.
- [x] AC3: The sweep finds each in-flight item's newest pull request with `gh pr list --head <branch> --state all --json number,state,url`, highest number first. Verified by the contract suite.
- [x] AC4: For an outside merge, kickoff element 1 and the re-delegation carry the child instruction, the left-over check starts at the merged `headRefOid`, and the route is one follow-up pull request from the same branch. The reason for not using the records-only route is stated. Verified by the contract suite.
- [x] AC5: The stopped-item rule states the kept `state: in_flight`, the reason in `completed_steps`, the released slot, the held neighbours, the report, and the exits by resume and `/parallel-remove`. Verified by the contract suite.
- [x] AC6: CI pending and merge confirmation each have a 90-minute limit with a recorded start and a named reason (`ci_pending_timeout`, `awaiting_merge_queue`). Verified by the contract suite.
- [x] AC7: The exit rule states all its conditions, `next_step: await_admission_or_close`, `next_step: await_owner_decision`, and that completion is not claimed. Verified by the contract suite.
- [x] AC8: The per-pull-request watcher wording ("at most one per open pull request", "re-arm one watcher per open pull request", and `gh pr checks <PR> --watch` or `gh run watch` as a wake source) is absent from the skill and the agent. Verified by the contract suite.
- [x] AC9: The agent's `### Event Loop` and startup step 4 refer to the skill's loop and state the same timer, stopped-item rule, and exit values, with no conflicting reaction. Verified by the contract suite.
- [x] AC10: The Python and TypeScript validators and the PowerShell stop hook each accept a checkpoint with `next_step: await_admission_or_close`, one with `next_step: await_owner_decision`, and a stopped item at `state: in_flight`. Verified by new cases in `test_validate_parallel_orchestrator_state.py`, `parallel-orchestrator-state-core.test.ts`, and `validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`.
- [x] AC11: The bundle copies of the skill and the agent are byte-identical to their sources. Verified by the contract suite and `test_push_down_claude_resource_contracts.py`.
- [x] AC12: The other contract suites that read the changed files, as listed in the research record under "File List", pass without edits. Verified by running those pytest and Pester suites.
- [x] AC13: The net size change in bytes of the skill and of the agent is recorded in `evidence/qa-gates/`. The agent does not grow, and the skill grows by at most 3,500 bytes. Verified by comparing `git cat-file -s` at the merge base and at the head.
- [x] AC14: The updated contract suite fails on the unchanged skill and agent text and passes after the change. Verified by the recorded fail-before run and pass-after run in `evidence/regression-testing/`.
- [x] AC15: The branch changes no hook, validator source, schema, enum, rule, or settings file, and does not change the `orchestrate` or `atomic-plan-contract` skill. Verified by `git diff --name-only origin/main...HEAD`.
- [x] AC16: The full toolchain for PowerShell, Python, and TypeScript and `Invoke-HarnessGeneration.ps1 -Check` pass in one clean pass, and coverage does not fall below the baseline. Verified by the records in `evidence/qa-gates/`.

## Risks & Mitigations
- A child that runs without ever returning keeps the run open, because a coordinator cannot stop a running child. The timer makes this visible: after 3 hours without a change the item is reported as `child_silent` in the checkpoint.
- The contract test checks text, not coordinator behavior. Mitigation: observe the next real run with several items in flight.
- Two sections could again state different reactions. Mitigation: the table is the only place that states them.
- A follow-up pull request costs one more CI run and holds conflicting neighbours until it merges. This is accepted, because no work is lost.

## Rollout & Follow-up
- Release/rollout steps: merge to `main`; the next push-down delivers the bundle copies.
- Post-fix monitoring: check the first run that has several items in flight, or an outside merge, against the event table.
- Links: issue #1356, issue #1287, PR #1352, PR #1353, `research/research.2027-01-01T04-15.md`.
