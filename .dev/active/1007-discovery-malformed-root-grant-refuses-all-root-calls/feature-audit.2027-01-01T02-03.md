# Feature Audit: tolerant root grant scan and atomic grant writes (#1007)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls`
**Base Branch:** `main`
**Head Branch:** `bug/discovery-malformed-root-grant-refuses-all-root-calls-1007`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `41ca98c19af3b6f52705d4edb71502be41c58204`)
- **Head branch/commit:** `bug/discovery-malformed-root-grant-refuses-all-root-calls-1007` (commit `c54a18b263f515b2a5487b04d02d89c457d2cfa5`)
- **Merge base:** `41ca98c19af3b6f52705d4edb71502be41c58204`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: `artifacts/pester/pester-junit.xml`, `artifacts/pester/powershell-coverage.xml`, `extensions/drm-harness/coverage/lcov.info`
- **Feature folder used:** `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 45 files. The PR context artifacts carry the reviewed head, so they were not refreshed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source, section `## Acceptance Criteria`

### Acceptance criteria

1. A root call whose own grant is valid is admitted and latched beside an undecodable `.json` neighbour, and `skipped` names that neighbour with a reason.
2. A selected file that fails strict decode refuses the call with `AUTHORIZATION_RECORD_INVALID` naming the file, and no latch is written.
3. The four other refusals keep their codes, and each message carries the skipped suffix only when files were skipped.
4. Each decodable grant with `expires_at <= now` is removed together with its latch, and its name appears in `pruned`.
5. Current and not-yet-valid grants are not pruned, and a replay of a consumed grant is refused with `AUTHORIZATION_CONSUMED`, whether or not the grant has expired.
6. A `DiscoveryAuthorityError` prune failure is reported without changing the outcome; any other removal error propagates.
7. Files whose names do not end in `.json` are neither read nor reported as skipped.
8. A non-grantable call still throws `AUTHORIZATION_REQUEST_INVALID` with no store operation recorded.
9. With a valid doctor grant and a malformed unrelated grant, the doctor reports the verified capability and exactly one skip warning with the specified fields.
10. The doctor emits a skip warning for each skipped file on the refused path as well as on the admitted path.
11. `Write-DiscoveryStoreFileAtomic` stages before publishing, uses a non-`.json` stage, never replaces, throws on an existing destination, and on failure removes the stage and rethrows the original error.
12. `WriteText` delegates to the helper with a `<path>.staging-<nonce>` path, and the store key set is unchanged.
13. Existing root-decision assertions on `RecordPath` and `$store.Writes` pass unchanged.
14. The `consumeRootGrant` and `Get-DiscoveryDefaultStore` docblocks state the new contracts.
15. The test "rejects a malformed grant in the partition instead of skipping it" is replaced and no longer exists.
16. Each PowerShell module copy is byte-identical to its source, and the manifest, publication, and push-down contract tests pass.
17. Per-file coverage meets the 90% line and 75% branch entries for the two TypeScript files and 85% lines for `DiscoveryRootGrant.psm1`.
18. No new or changed test creates temporary or real files.
19. Fail-before evidence shows the admission test failing with `AUTHORIZATION_RECORD_INVALID`.
20. `consumeToolAuthorization`, `DiscoveryStartRecord.psm1`, and `repo-automation-service-discovery.ts` are unchanged on the branch.
21. The full toolchain loop passes for TypeScript and PowerShell in a single clean pass.

---

## Acceptance Criteria Evaluation

Jest test names below are in `discovery-root-grant.scan.test.ts` unless another file is named. All of them passed in the reviewer's selection run and in the final full run.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Admission beside an undecodable neighbour | PASS | "admits its own grant beside an undecodable neighbour and latches it" | launcher `jest` selection (reviewer) | Also asserts the grant file is unchanged |
| 2 | Selected malformed grant refuses | PASS | "refuses a selected grant that fails strict decode without latching" (3 cases) | launcher `jest` selection (reviewer) | |
| 3 | Codes and suffix | PASS | "appends the skipped suffix to a refusal only when files were skipped" (7 cases) | launcher `jest` selection (reviewer) | Compares the whole message with and without a neighbour |
| 4 | Expired grants pruned | PASS | "prunes an expired grant with its latch and lists it" | launcher `jest` selection (reviewer) | Includes `expires_at` equal to `now` |
| 5 | Retention and replay | PASS | "keeps current and not-yet-valid grants and refuses a replay as consumed"; "refuses a replay of a consumed, expired grant as consumed and prunes it" | launcher `jest` selection (reviewer) | Code review CR-1 describes a narrow race between processes; it does not affect the sequential replay that this criterion states |
| 6 | Prune failures | PASS | "reports a prune failure without changing the outcome"; "propagates a non-authority remove error out of consumeRootGrant" | launcher `jest` selection (reviewer) | |
| 7 | Ignored names | PASS | "ignores staging and latch names without reading them" | launcher `jest` selection (reviewer) | An orphan latch is not read; the latch of a selected grant is read by design |
| 8 | Non-grantable call | PASS | Existing test in `discovery-root-grant.test.ts`; the grantable check still precedes the scan | launcher `jest` selection (reviewer) | |
| 9 | Doctor with a malformed neighbour | PASS | "reports the verified capability and one skip warning beside a malformed unrelated grant" in `repo-automation-service-discovery.doctor.test.ts` | launcher `jest` selection (reviewer) | |
| 10 | Doctor refused path | PASS | "reports a skip warning on the refused path without a doctor grant" in the same file | launcher `jest` selection (reviewer) | Two skipped files give two warnings |
| 11 | Atomic helper contract | PASS | `Write-DiscoveryStoreFileAtomic` cases in `DiscoveryRootGrant.Tests.ps1`; evidence/qa-gates/final-pester.2027-01-01T01-57.md | read of `artifacts/pester/pester-junit.xml` | |
| 12 | `WriteText` delegation | PASS | "delegates the default WriteText to Write-DiscoveryStoreFileAtomic with a staging path" in `DiscoveryAuthorization.Tests.ps1` | read of `artifacts/pester/pester-junit.xml` | |
| 13 | Root-decision assertions unchanged | PASS | The diff of `DiscoveryAuthorization.Tests.ps1` changes no existing assertion; 0 failures in the final run | `git diff <merge-base>..HEAD -- tests` | |
| 14 | Docblocks | PASS | Reviewer reading of both docblocks; evidence/qa-gates/scope-boundary.2027-01-01T01-58.md | `git diff <merge-base>..HEAD` | |
| 15 | Old test replaced | PASS | evidence/qa-gates/scope-boundary.2027-01-01T01-58.md | `git diff <merge-base>..HEAD -- extensions/drm-harness/test` | |
| 16 | Identical copies and contract tests | PASS | Equal SHA-256 values; 76 parity tests passed in evidence/qa-gates/final-pester.2027-01-01T01-57.md | `sha256sum` of the six files | |
| 17 | Per-file coverage | PASS | 100%/100%, 94.32%/94.91%, and 100% lines | read of `extensions/drm-harness/coverage/lcov.info` and `artifacts/pester/powershell-coverage.xml` | |
| 18 | No temporary or real file | PASS | Reviewer diff inspection; absent-directory assertions before and after each default-seam call | `git diff <merge-base>..HEAD -- tests extensions/drm-harness/test` | |
| 19 | Fail-before evidence | PASS | evidence/regression-testing/fail-before.2027-01-01T01-21.md | read from evidence | |
| 20 | Out-of-scope files unchanged | PASS | The diff file list does not contain them | `git diff --stat <merge-base>..HEAD` | |
| 21 | Full toolchain loop | UNVERIFIED | Local stages passed in one clean pass: evidence/qa-gates/final-static-typescript.2027-01-01T01-46.md, final-static-powershell.2027-01-01T01-46.md, final-jest-extension.2027-01-01T01-48.md, final-pester.2027-01-01T01-57.md | `gh pr checks 1353` | CI-dependent: the integration stage runs in CI, which was pending at the time of writing. The item's orchestrator run owns the check-off at S9. This is not a remediation trigger |

---

## Summary

**Overall Feature Readiness:** PASS, with one CI-dependent criterion pending

**Criteria summary:**
- **PASS:** 20 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (CI-dependent)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None that needs a change on the branch. Criterion 21 waits for CI on the pull request head.

**Recommended follow-up verification steps:**

1. Confirm that CI concludes with success on the pull request head, then check off criterion 21 and re-verify CI on the resulting head (S9 CI gate).

---

## Acceptance Criteria Check-off

Criteria 1 to 20 were already checked in `spec.md` by the executor. The reviewer evaluated each one as PASS and made no change to the source file. Criterion 21 stays unchecked.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 21
- Checked off (delivered): 20
- Remaining (unchecked): 1
- Items remaining: "The full toolchain loop passes for TypeScript and PowerShell in a single clean pass." (pending CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 21 | 20 | 1 | Checkbox-backed; no newly checked item |
