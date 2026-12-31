# orchestrator-stop-hook-blocks-waiting-on-children (Spec)

- **Issue:** #1333
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T11-29
- **Status:** Draft
- **Version:** 0.1

## Context
The orchestrator SubagentStop hook treats every stop as a claim of completion. It refuses two legitimate stops: an orchestrator that ends its turn to wait for a background child agent, and an orchestrator that has halted and recorded the halt truthfully. Each refusal forces another model turn, and orchestrators run sleep-and-poll loops, apparently to avoid the refusals.

Environment:
- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: background `Agent(orchestrator)` runs launched by `/parallel-plan`, `/epic-plan`, and standalone orchestrations
- Data source or fixture: 29 orchestrator transcripts from one session, 2026-12-30 to 2026-12-31

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low


## Repro & Evidence
Steps to Reproduce:
1. Launch an orchestrator that delegates to a background child agent, then ends its turn to wait for the child's completion notification.
2. Observe that the SubagentStop hook blocks the stop because later steps are pending.
3. Separately, let an orchestrator halt with a truthful `blocked_reason` and a `human_interaction` requirement whose response is `halt`, then end its turn.
4. Observe that the hook blocks the stop again on repeated attempts.

Expected:
- While a child agent launched by this orchestrator is still running, the stop is allowed as a pause. The child's completion notification resumes the parent.
- A truthful, structurally valid halt is allowed to stop, after at most one block that states the condition. It is never reported or recorded as completion.
- When no child is running and no halt is recorded, the full completion validation applies unchanged.

Actual:
388 stop refusals were counted across the orchestrator transcripts:

- 184 or more occurred while a child agent was still running. Most carried the preparation-route "not finished" validation errors.
- 203 occurred with no child running, on a checkpoint that recorded a halt. One run was refused 38 times and another 36 times.

1,203 of 1,887 orchestrator turns (64 percent) came after a refusal. Orchestrators also spent 12.3 hours in 372 sleep-and-poll Bash calls.

The hook header states that a non-repairable condition blocks once and that the re-entered stop is allowed when `stop_hook_active` is set. The repeated refusals on halted checkpoints do not match that statement.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `ROUTING_CONTRACT_BLOCKED: Checkpoint completion validation failed: blocked_reason is not ...`


## Scope & Non-Goals
- In scope:
- Out of scope / non-goals:
- Explicitly excluded systems, integrations, or datasets:

## Root Cause Analysis
- `.claude/hooks/validate-orchestrator-output.ps1` and its siblings have no notion of a running child.
- The routing-contract block (`validate-orchestrator-output-routing.ps1`) appears to be treated as repairable even when the checkpoint records a halt, so the `stop_hook_active` allowance does not apply.
- The refusals put pressure on an agent to record a false completion in order to end its turn. Agents reported declining to do so.
- The epic and parallel coordinator checks, the bundle copies, and the Codex counterparts may share the defect.


## Proposed Fix

### Design summary (what changes where):

### Boundaries and invariants to preserve:

### Dependencies or blocked work:

### Implementation strategy (what changes, not sequencing):
	
#### Files/modules to change:

#### Functions/classes/CLI commands impacted:

#### Data flow and validation changes:

#### Error handling and logging updates:

#### Rollback/feature-flag considerations (if applicable):

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

#### Required configuration keys and defaults:

#### Backward-compatibility expectations:

#### Performance constraints (latency/throughput/memory):

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
- Constraints (budget, performance, compatibility):
- External dependencies (services, libraries, releases):

## Data / API / Config Impact
- User-facing or API changes:
- Data or migration considerations:
- Logging/telemetry updates (if any):
- Compatibility notes (CLI flags, config schemas, versioning):

## Test Strategy
Seeded from issue:

- [ ] Derive "child still running" from evidence the orchestrator cannot assert for itself, such as the hook payload or the subagent transcript. A checkpoint field alone is not sufficient.
- [ ] Fail closed: when child state cannot be determined, apply the full validation.
- [ ] Allow a valid recorded halt to stop after at most one block.
- [ ] Unit coverage areas: child running; child completed; child failed or stopped; several children with one running; unreadable transcript; valid halt; malformed halt; false completion claim still blocked.
- [ ] Integration scenario to retest: a background orchestrator waits for a child and is resumed by its completion.
- [ ] Manual verification notes: compare refusal counts and sleep-and-poll time for one run before and after.

- Regression tests to add or update:
- Unit tests (pytest) for the fixed behavior and boundaries:
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
- Error handling and logging verification:
- Coverage impact and targets for changed lines/modules:
- Toolchain commands to run (format → lint → type-check → test):
- Manual validation steps (if required):


## Acceptance Criteria
- [ ] Repro steps now produce the expected behavior in all documented environments.
- [ ] Regression test(s) added and passing (list file path and test name).
- [ ] Edge cases and invalid inputs are handled with correct errors or fallbacks.
- [ ] No unintended behavior changes outside the defined scope.
- [ ] Required logs/telemetry updated and validated (if applicable).
- [ ] Performance constraints met or explicitly waived with rationale.
- [ ] Full toolchain pass completed (format → lint → type-check → test).
- [ ] Docs/config references updated to match the new behavior.

## Risks & Mitigations
- Technical or operational risks:
- Mitigations and rollbacks:

## Rollout & Follow-up
- Release/rollout steps:
- Post-fix monitoring or clean-up tasks:
- Links: issue, PRs, related docs
