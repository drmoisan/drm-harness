# orchestrator-stop-hook-blocks-waiting-on-children (Issue #1333)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1333-orchestrator-stop-hook-blocks-waiting-on-children/ (Issue #1333)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1333
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1333
- Last Updated: 2026-12-31

- Work Mode: full-bug

## Summary
The orchestrator SubagentStop hook treats every stop as a claim of completion. It refuses two legitimate stops: an orchestrator that ends its turn to wait for a background child agent, and an orchestrator that has halted and recorded the halt truthfully. Each refusal forces another model turn, and orchestrators run sleep-and-poll loops, apparently to avoid the refusals.

## Environment
- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: background `Agent(orchestrator)` runs launched by `/parallel-plan`, `/epic-plan`, and standalone orchestrations
- Data source or fixture: 29 orchestrator transcripts from one session, 2026-12-30 to 2026-12-31

## Steps to Reproduce
1. Launch an orchestrator that delegates to a background child agent, then ends its turn to wait for the child's completion notification.
2. Observe that the SubagentStop hook blocks the stop because later steps are pending.
3. Separately, let an orchestrator halt with a truthful `blocked_reason` and a `human_interaction` requirement whose response is `halt`, then end its turn.
4. Observe that the hook blocks the stop again on repeated attempts.

## Expected Behavior
- While a child agent launched by this orchestrator is still running, the stop is allowed as a pause. The child's completion notification resumes the parent.
- A truthful, structurally valid halt is allowed to stop, after at most one block that states the condition. It is never reported or recorded as completion.
- When no child is running and no halt is recorded, the full completion validation applies unchanged.

## Actual Behavior
388 stop refusals were counted across the orchestrator transcripts:

- 184 or more occurred while a child agent was still running. Most carried the preparation-route "not finished" validation errors.
- 203 occurred with no child running, on a checkpoint that recorded a halt. One run was refused 38 times and another 36 times.

1,203 of 1,887 orchestrator turns (64 percent) came after a refusal. Orchestrators also spent 12.3 hours in 372 sleep-and-poll Bash calls.

The hook header states that a non-repairable condition blocks once and that the re-entered stop is allowed when `stop_hook_active` is set. The repeated refusals on halted checkpoints do not match that statement.

## Logs / Screenshots
- [ ] Attached minimal logs or screenshot
- Snippet: `ROUTING_CONTRACT_BLOCKED: Checkpoint completion validation failed: blocked_reason is not ...`

## Impact / Severity
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes
- `.claude/hooks/validate-orchestrator-output.ps1` and its siblings have no notion of a running child.
- The routing-contract block (`validate-orchestrator-output-routing.ps1`) appears to be treated as repairable even when the checkpoint records a halt, so the `stop_hook_active` allowance does not apply.
- The refusals put pressure on an agent to record a false completion in order to end its turn. Agents reported declining to do so.
- The epic and parallel coordinator checks, the bundle copies, and the Codex counterparts may share the defect.

## Proposed Fix / Validation Ideas
- [ ] Derive "child still running" from evidence the orchestrator cannot assert for itself, such as the hook payload or the subagent transcript. A checkpoint field alone is not sufficient.
- [ ] Fail closed: when child state cannot be determined, apply the full validation.
- [ ] Allow a valid recorded halt to stop after at most one block.
- [ ] Unit coverage areas: child running; child completed; child failed or stopped; several children with one running; unreadable transcript; valid halt; malformed halt; false completion claim still blocked.
- [ ] Integration scenario to retest: a background orchestrator waits for a child and is resumed by its completion.
- [ ] Manual verification notes: compare refusal counts and sleep-and-poll time for one run before and after.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
