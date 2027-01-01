# expired-grant-pruning-allows-replay (Issue #1355)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1355-expired-grant-pruning-allows-replay/ (Issue #1355)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1355
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1355
- Last Updated: 2027-01-01
## Summary

Since PR #1353 (issue #1007), expired discovery root grants are removed together with their latches. Three overlapping calls around the expiry instant can let one single-use grant admit two identical calls.

## Environment

- OS/version: any
- Python version: not applicable (Node.js)
- Command/flags used: discovery calls that consume a root grant through `consumeRootGrant`
- Data source or fixture: one current grant that is about to expire

## Steps to Reproduce

Found by reading the code in the review of #1007 (finding CR-1). No test reproduces it yet.

1. Process A scans the grant directory just before `expires_at`. It selects the grant and sees no latch.
2. Process B consumes the same grant and creates the latch.
3. Process C runs after `expires_at` and removes the grant and its latch.
4. Process A creates the latch. The exclusive create succeeds because the latch no longer exists.

## Expected Behavior

One grant admits at most one call, whatever the timing of other processes.

## Actual Behavior

In the sequence above, processes A and B are both admitted with the same grant. Before #1007 no code removed a latch, so the exclusive create always detected the second use.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: none; the finding comes from the order of the scan, the prune, and the exclusive create

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

The sequence needs three overlapping calls, and both admitted calls have the same digest. The single-use guarantee is an authorization property, so it must not depend on timing.

## Suspected Cause / Notes

- `extensions/drm-harness/src/discovery-root-grant.ts`: `consumeRootGrant`, `pruneExpiredRootGrants`, and the later `createExclusive` of the latch.
- The review suggested two options: prune only after a grace period past `expires_at`, or confirm after creating the latch that the grant file still exists. Each must be checked against every interleaving. A grace period alone is a timing assumption, because a process can be suspended for longer than the period.
- Related finding CR-2 of the same review: when the unreadable grant belongs to the doctor call itself, the doctor does not name the file, and the file is never pruned. Include it if it stays small; otherwise record it as out of scope.

## Proposed Fix / Validation Ideas

- [ ] Add a deterministic test that drives the interleaving above through the injected store seam, and that fails on the current code.
- [ ] Cover the neighbouring interleavings: prune between scan and latch, prune between latch and the confirmation, and two prunes at once.
- [ ] Keep the results of #1007: one malformed file does not refuse unrelated calls, and expired grants do not accumulate without limit.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
