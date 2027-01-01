# Code Review: tolerant root grant scan and atomic grant writes (#1007)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls`
**Base Branch:** `main` (merge base `41ca98c19af3b6f52705d4edb71502be41c58204`)
**Head Branch:** `bug/discovery-malformed-root-grant-refuses-all-root-calls-1007` (`c54a18b263f515b2a5487b04d02d89c457d2cfa5`)
**Review Type:** Initial review

---

## Executive Summary

One malformed file in `root-grants/` used to refuse every root call of a workspace, and nothing removed it. The change fixes both causes: the consumer no longer depends on unrelated files, and the writer no longer exposes a partly written file.

**What changed:**
`consumeRootGrant` scans the directory once, selects files by `tool`, `operation`, and `input_sha256`, and decodes strictly. A file that is not selected and cannot be decoded is skipped and reported; a selected one still refuses the call. Expired grants and their latches are removed after the scan. The doctor adds one warning per skipped file. `Write-DiscoveryStoreFileAtomic` stages and then publishes each file written through the default `WriteText` seam.

**Top 3 risks:**
1. CI had not concluded on the head, and no local Windows run of the non-replacing move exists.
2. Pruning a latch opens a very small replay window between processes (CR-1).
3. A malformed grant that is bound to a doctor call is not named in the doctor output (CR-2).

**PR readiness recommendation:** **Go** — the behavior matches the spec, the regression proof is recorded, and there is no blocking finding. Merge remains subject to the CI gate.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `extensions/drm-harness/src/discovery-root-grant.ts` | `consumeRootGrant`, scan to `createExclusive` | CR-1: a narrow replay window exists between processes. Process A scans a grant just before it expires and sees no latch. Process B consumes the grant. Process C runs after expiry and removes the grant and its latch. Process A then creates the latch successfully, so one grant admits two identical calls. | No action on this branch. If replay guarantees are tightened later, prune only after a grace period past `expires_at`, or confirm after latching that the grant file still exists. | Before this change no code removed a latch, so the exclusive create always detected the second use. The window needs three overlapping calls around the expiry instant, and both admitted calls have the same digest. | Reviewer reading of the scan, prune, and latch order; no test reproduces it |
| Info | `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | `consumeOptionalRootGrant`, refused path | CR-2: when the malformed file is bound to the doctor call itself, the scan reports it as `selectedInvalid`, and the doctor returns only `context-missing` without naming the file. Such a file is never pruned and refuses each identical call until it is removed by hand. | Consider a follow-up that adds a doctor finding for `selectedInvalid`. | The operator would not learn from the doctor which file to remove. The spec limits the warning to skipped files, and a truncated file cannot be selected, so the case needs a readable but invalid record. | Reviewer diff inspection; spec.md, Data flow step 5 |
| Info | `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` | `Write-DiscoveryStoreFileAtomic` | CR-3: a process that stops between staging and publishing leaves a `.staging-` file that nothing removes. | Keep the follow-up that spec.md already lists. | The consumer ignores the name, so the effect is limited to leftover files. The spec accepts this residual. | spec.md, Rollout & Follow-up; test "ignores staging and latch names without reading them" |

No Blocker, Major, or Minor findings. No covered file reaches the 700-line advisory tier; the largest is a test file of 625 lines.

---

## Implementation Audit

### TypeScript implementation audit

#### What changed well

- The latch state is read during the scan and before pruning, so a consumed and expired grant is still refused as consumed.
- The grant file is removed before its latch. An interrupted prune therefore leaves a harmless latch, not a reusable grant.
- Identity comparison uses strict equality on the raw values, so an array or other non-string value cannot select a file.
- `decodeRootGrant` keeps its messages while the scan shares the same decoder without using exceptions for control flow.

#### Type safety and API notes

- `ConsumedRootGrant` gains two read-only fields. Existing callers need no edit.
- No suppression and no `any` was added.

#### Error handling and logging

- Only `AUTHORITY_IO` read failures become skips, and only `DiscoveryAuthorityError` removal failures become reported prune failures. Everything else propagates, and tests cover both directions.
- A listing that cannot be computed leaves the doctor at `context-missing`, which keeps it diagnostic.
- On the refused doctor path the directory is scanned twice, because a refusal carries no result object. The cost is small, since expired grants are pruned by the first scan.

### PowerShell implementation audit

#### What changed well

- The stage is created exclusively with no sharing and then moved without replacement, so an existing record is never overwritten.
- The original error is rethrown even when removing the stage fails.
- The default seams stay one line each and are checked through their syntax tree and through failing calls on an absent directory.

#### API and safety notes

- The `Get-DiscoveryDefaultStore` key set and the record path are unchanged. Tool authorizations and observations written through the same seam become atomic as well, which the spec declares.
- A new nonce is used for each staging name, so removing a stage cannot remove another writer's file.
- The three copies of each module are byte-identical.

---

## Test Quality Audit

Two tests fail on the unmodified code for the reported reason and pass after the fix. The scan tests also assert the recorded store operations, which proves that the scan reads only and that pruning follows every read.

### Reviewed test and QA artifacts

- `extensions/drm-harness/test/discovery-root-grant.scan.test.ts` — covers selection, skips, suffixes, pruning, and failures.
- `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts` — covers both doctor paths.
- `extensions/drm-harness/test/discovery-store-test-helpers.ts` — failure injection by path; default behavior is unchanged.
- `tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1` — covers order, encoding, each failure, and the defaults.
- `tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1` — covers delegation and error propagation.
- `evidence/regression-testing/fail-before.2027-01-01T01-21.md` — two expected failures.

### Quality assessment prompts

- **Determinism:** fixed instants and references.
- **Isolation:** a new in-memory store for each case.
- **Speed:** 98 tests in 3.1 s in the reviewer's selection run.
- **Diagnostics:** refusal helpers fail with the actual error when the outcome differs.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Reviewer diff inspection; leak scan clean in `evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md` |
| No unsafe subprocess or command construction | ✅ PASS | No process start was added |
| Input validation at boundaries | ✅ PASS | A selected grant is still decoded strictly and fails closed |
| Error handling remains explicit | ✅ PASS | Filtered catches; failures are returned or rethrown |
| Configuration / path handling is safe | ✅ PASS | Removal targets are names returned by the directory listing, joined to the same directory |
| Mirrors byte-identical | ✅ PASS | Equal SHA-256 values for the three copies of each module |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The three observations are non-blocking and need no change on this branch. The merge decision still depends on a successful CI conclusion on the head, which the orchestrator verifies.
