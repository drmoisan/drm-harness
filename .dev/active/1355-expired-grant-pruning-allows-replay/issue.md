# expired-grant-pruning-allows-replay (Issue #1355)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1355-expired-grant-pruning-allows-replay/ (Issue #1355)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1355
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1355
- Last Updated: 2027-01-01
- Work Mode: minor-audit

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

## Acceptance Criteria

- [ ] AC-1: One root grant admits at most one call for every interleaving of `consumeRootGrant` and `pruneExpiredRootGrants`, including a crash between any two store operations. The guarantee follows from the order of the store operations (create the latch, then confirm the grant file; remove the grant, then the latch) and uses no time margin. The plan states the argument, including the Linux and Windows semantics of exclusive create, read, and delete.
- [ ] AC-2: A deterministic test drives the interleaving of "Steps to Reproduce" through the injected store seam. It fails on the code before the fix, the failing run is recorded under `evidence/regression-testing/`, and it passes after the fix.
- [ ] AC-3: Deterministic tests cover the neighbouring interleavings: a prune between the scan and the latch, a prune between the latch and the confirmation, a prune after the confirmation, two prunes at once, a prune interrupted between its two removals, and a consumer interrupted between the latch and the confirmation.
- [ ] AC-4: When the confirmation finds the grant file absent, the call is refused and leaves no latch of its own. When the confirmation read fails, the call is not admitted and the latch stays.
- [ ] AC-5: The results of #1007 hold: one malformed file does not refuse unrelated calls, the doctor reports skipped files, and expired grants are removed together with their latches.
- [ ] AC-6: No other production code, including the PowerShell modules under `.claude/lib/discovery-validation`, removes a root grant or its latch in an order that breaks AC-1. The search and its result are recorded under `evidence/other/`.
- [ ] AC-7: The doctor names a readable but invalid root grant that is bound to its own call (finding CR-2 of #1007) with the existing skip warning, and still answers `context-missing`.
- [ ] AC-8: The TypeScript toolchain of `extensions/drm-harness` passes, and each changed production file meets its coverage thresholds without a drop against the baseline.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
