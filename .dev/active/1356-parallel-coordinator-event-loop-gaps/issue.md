# parallel-coordinator-event-loop-gaps (Issue #1356)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1356-parallel-coordinator-event-loop-gaps/ (Issue #1356)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1356
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1356
- Last Updated: 2027-01-01
- Work Mode: full-bug

## Summary

The coordinator event loop of the parallel run (issue #1287, PR #1352) leaves several events undefined. In its first real run, a pull request merged outside the coordinator left the item's review records behind, and the coordinator had to add its own watcher.

## Environment

- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: `/parallel-run` with an open run and one item in flight (#1007, PR #1353)
- Data source or fixture: run `open-bugs-20261230`, 2026-12-31

## Steps to Reproduce

1. Start one item in an open parallel run and let its child open a pull request.
2. Merge the pull request outside the coordinator as soon as CI is green, while the child is still recording its review.
3. Let the coordinator handle the events until no item is in flight.

## Expected Behavior

The procedure defines what the coordinator does for every event that can occur, and the coordinator never waits for an event that cannot arrive.

## Actual Behavior

Observed in the run:

- No event tells the coordinator that a child has opened a pull request. The coordinator added its own bounded watcher.
- The procedure does not cover a pull request merged by someone else while its child still works. The child pushed its review files, stage timing, and last acceptance criterion after the merge, so they are not on `main`.
- The loop ends when every item is terminal, but no waiting value is defined for an open run with no item in flight. The coordinator recorded `await_admission_or_close` on its own.

Found by reading in the review of #1287, not observed:

- The coordinator can wait without end when a merge confirmation expires, when a pull request is closed without a merge, when a child halts before it opens a pull request, or when an item waits for a blocked neighbour.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: commit `593fe272a` was pushed to the branch of #1007 after merge commit `505d8db04`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Records can be lost from `main`, and a run can stop making progress without a report.

## Suspected Cause / Notes

- The `Coordinator Event Loop (issue #1287)` section of `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/agents/parallel-orchestrator.md`, their bundle copies, and the Codex counterparts.
- The `next_step` vocabulary of the parallel checkpoint and its validators, if a new waiting value is added.
- The case that #1287 was written for, several items in flight at once, has not been exercised in a real run.

## Proposed Fix / Validation Ideas

- [ ] Define the event or the bounded check for a newly opened pull request.
- [ ] Define the handling of an outside merge: tell the child, list the commits that are not on `main`, and bring the records to `main` by a documented route.
- [ ] Define a waiting value for an open run with no item in flight.
- [ ] Define an exit or a report for each wait that can otherwise be endless.
- [ ] Extend the existing contract tests so that each event has exactly one defined reaction, and keep the added text short.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
