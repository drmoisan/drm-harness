# Code Review: confirmation of a root grant after its latch (#1355)

---

**Review Date:** 2027-01-01 (UTC)
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1355-expired-grant-pruning-allows-replay`
**Base Branch:** `main` (merge base `aec03726953ad71d9e765cb18b09387110dced05`)
**Head Branch:** `bug/expired-grant-pruning-allows-replay-1355` (`5d8d3c73ad2a643866ff7b060a6be306c90769fe`)
**Review Type:** Initial review

---

## Executive Summary

Since #1007, an expired root grant is removed together with its latch. A call that was suspended between its scan and its latch could therefore create a second latch for a grant that had already admitted a call. This branch closes that window.

**What changed:**
`consumeRootGrant` reads the grant file again after it creates the latch. When the file is absent, the call removes its latch and is refused with `AUTHORIZATION_EXPIRED`. When the read fails, the error propagates and the latch stays. The prune is unchanged except for a comment that records the dependency on its order. The doctor now also names an invalid grant that is bound to its own call.

**Top 3 risks:**
1. The Windows delete behavior that the argument uses is documented behavior and has no test (CR-3).
2. A server process of an older build that is still running does not confirm. The plan states this limit.
3. No CI run exists for the head; the branch has no pull request yet.

**PR readiness recommendation:** **Go** — the reviewer confirmed the ordering argument against the code and the Node adapter, and found no blocking defect. Merge remains subject to the CI gate.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `extensions/drm-harness/src/discovery-root-grant.ts` | `scanRootGrants`, `selectedInvalid ??=` | CR-1: the scan keeps only the first invalid grant bound to a call. With two such files, the doctor names one, and names the second only after the first is removed. | No action on this branch. If it matters in use, return a list. | AC-7 asks for the invalid grant of the call, and each doctor run makes progress. Two invalid grants for the same call need a repeated writer defect. | Reviewer reading of the scan and of `consumeOptionalRootGrant` |
| Info | `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | `consumeOptionalRootGrant`, `attempt` | CR-2: a failed confirmation read raises `DiscoveryAuthorityError`, which `attempt` does not convert. A doctor call then fails instead of answering `context-missing`. | No action. The behavior is fail-closed and documented. | The same already applied to a failed create of the latch, and the comment in `attempt` states that store failures propagate. | Reviewer reading; AC-4; T9 in `discovery-root-grant.interleaving.test.ts` |
| Info | `.dev/active/1355-expired-grant-pruning-allows-replay/plan.2026-12-31T22-38.md` | `## Single-Use Argument`, platform semantics | CR-3: the Windows delete-pending case rests on documentation. The tests use an in-memory store on every platform. | Keep the stated limit. No test is required, because unit tests may not use real files. | In that case the open fails with an access error, which the adapter maps to `AUTHORITY_IO`, so the call is not admitted. | `createNodeAuthorityStoreIO` in `discovery-authority.ts`; `ENOENT` alone becomes null |
| Info | `extensions/drm-harness/src/discovery-root-grant.ts` | `consumeRootGrant`, removal of the own latch | CR-4: an orphan latch remains after a crash, a failed removal, or a failed confirmation read of a removed grant. Nothing prunes orphan latches. | No action on this branch. | The grant name carries an 80-bit random nonce and is not used again, so the effect is one small leftover file for each such event. | T6 and T11; `Get-DiscoveryAuthorizationNonce` |
| Info | `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts` | `thrownBy`, `refusal` | CR-5: two small helpers also exist in `discovery-root-grant.scan.test.ts`. | Move them to the shared grant test support when either file is next changed. | The duplication is a few lines, and the executor recorded it. | `evidence/qa-gates/self-review.2027-01-01T04-12.md` |

No Blocker, Major, or Minor findings, and no file-size Warning. Logical lines of the changed covered files: 516, 432, 603, 629 and 308. None reaches the 700-line advisory tier.

---

## Implementation Audit

### TypeScript implementation audit

#### What changed well

- The fix uses the order of operations and no grace period. A suspended process or a wrong clock does not affect it.
- The confirmation calls `io.readText` directly. Using `readGrantText` would have turned a failed read into `undefined`, which is not null and would have admitted the call.
- The only production callers of `remove` on a grant or latch path are the prune and the new confirmation, and both act only when the grant is already gone.

#### Ordering argument, checked by the reviewer

1. `pruneExpiredRootGrants` removes the latch only when the removal of the grant returned. The Node adapter's `remove` returns when the file was deleted or was already absent.
2. The confirmation removes a latch only after the grant read as absent.
3. Therefore a latch disappears only after its grant. If a second exclusive create succeeds, the grant is gone before that create, and the later read cannot succeed.
4. When the confirmation of one call removes a latch that belongs to another call, no admission follows, because every later confirmation also finds the grant absent.

The argument needs that a grant name is never published twice. The name comes from 10 random bytes, and the native gate is the only writer of grants.

#### Type safety and API notes

- No exported signature changed. No `any` and no suppression was added.

#### Error handling and logging

- The new catch tolerates only `DiscoveryAuthorityError` from the latch removal and rethrows everything else. The refusal is raised in both tolerated cases.

---

## Test Quality Audit

The interleaving suite drives other processes through one-shot hooks in the injected store. The last test enumerates every schedule of two consumers and two prunes, one store operation at a time. Its prunes ignore expiry, so it makes no time assumption. Before the fix it reported schedules with two admissions.

### Reviewed test and QA artifacts

- `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts` — T1 to T14, one for each required interleaving, each error path, and the exhaustive search.
- `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` — one assertion now looks only at operations before the latch. It still proves that the scan ends before the first removal.
- `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` — the warning for the doctor's own invalid grant, and its order after skipped neighbours.
- `evidence/regression-testing/fail-before-interleaving.2027-01-01T04-00.md` — 13 expected failures and 1 pass on the unmodified source.
- `evidence/regression-testing/fail-before-doctor.2027-01-01T04-01.md` — 2 expected failures.

### Quality assessment prompts

- **Determinism:** fixed instants, no timer, file, or process.
- **Isolation:** a new in-memory store for each case; hooks are instance fields.
- **Speed:** the exhaustive search took 110 ms in the recorded run.
- **Diagnostics:** the exhaustive test prints the schedules that break the rule.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection |
| No unsafe subprocess or command construction | ✅ PASS | No process start was added |
| Input validation at boundaries | ✅ PASS | The strict decode is unchanged, and an invalid grant still refuses the call |
| Error handling remains explicit | ✅ PASS | Filtered catch; a failed confirmation never admits |
| Configuration / path handling is safe | ✅ PASS | The removed path is the latch that the same call created |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The five observations are non-blocking and need no change on this branch. The merge decision depends on a successful CI conclusion on the head, which the orchestrator verifies.
