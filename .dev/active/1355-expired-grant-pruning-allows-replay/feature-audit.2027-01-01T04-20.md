# Feature Audit: confirmation of a root grant after its latch (#1355)

---

**Audit Date:** 2027-01-01 (UTC)
**Feature Folder:** `.dev/active/1355-expired-grant-pruning-allows-replay`
**Base Branch:** `main`
**Head Branch:** `bug/expired-grant-pruning-allows-replay-1355`
**Work Mode:** `minor-audit`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (merge base `aec03726953ad71d9e765cb18b09387110dced05`; `origin/main` is at `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`)
- **Head branch/commit:** `bug/expired-grant-pruning-allows-replay-1355` (commit `5d8d3c73ad2a643866ff7b060a6be306c90769fe`)
- **Merge base:** `aec03726953ad71d9e765cb18b09387110dced05`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: `extensions/drm-harness/coverage/lcov.info`
- **Feature folder used:** `.dev/active/1355-expired-grant-pruning-allows-replay`
- **Requirements source:** `issue.md`, section `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`, so that section is the only source.
- **Scope note:** full branch diff, 33 files. Five of them are records of #1007, carried by commit `4b4a5d249`. The PR context artifacts carry the reviewed head, so they were not refreshed. A trial merge with `origin/main` has no conflict.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `issue.md` — only source, section `## Acceptance Criteria`

### Acceptance criteria

1. AC-1: One root grant admits at most one call for every interleaving, including a crash between any two store operations. The guarantee follows from the order of operations and uses no time margin. The plan states the argument with the Linux and Windows semantics.
2. AC-2: A deterministic test drives the reported interleaving, fails before the fix with a recorded run, and passes after it.
3. AC-3: Deterministic tests cover the six neighbouring interleavings.
4. AC-4: An absent grant at the confirmation refuses the call and leaves no latch of its own. A failed confirmation read does not admit the call, and the latch stays.
5. AC-5: The results of #1007 hold.
6. AC-6: No other production code removes a root grant or its latch in an order that breaks AC-1, and the search is recorded.
7. AC-7: The doctor names an invalid root grant bound to its own call and still answers `context-missing`.
8. AC-8: The TypeScript toolchain passes, and each changed production file meets its thresholds without a drop.

---

## Acceptance Criteria Evaluation

T1 to T16 are the test names in `## Test Plan` of the plan. The reviewer confirmed that each named test exists and asserts what the plan states. All of them passed in the reviewer's selection run (138 tests, 9 suites).

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 single use in every interleaving | PASS | `consumeRootGrant` and `pruneExpiredRootGrants`; `## Single-Use Argument` of the plan; T13 and T14 | reviewer reading of the code and of `createNodeAuthorityStoreIO` | T14 searches every schedule of two consumers and two prunes; each visited state is also a crash state. The argument itself holds for any number of processes. Windows semantics rest on documentation (code review CR-3) |
| 2 | AC-2 reported interleaving | PASS | T1; evidence/regression-testing/fail-before-interleaving.2027-01-01T04-00.md; evidence/regression-testing/pass-after-interleaving.2027-01-01T04-05.md | launcher `jest` selection (reviewer) and `jest-extension` (evidence) | Before the fix both calls were `admitted` |
| 3 | AC-3 neighbouring interleavings | PASS | T2 (scan to latch), T3 (latch to confirmation), T4 (after confirmation), T5 (two prunes), T6 and T7 (interrupted prune), T8 (interrupted consumer) | launcher `jest` selection (reviewer) and `jest-extension` (evidence) | T4 asserts that its hook ran |
| 4 | AC-4 absent grant and failed read | PASS | T2, T3, T10 (absent); T8, T9 (failed read) | launcher `jest` selection (reviewer) and `jest-extension` (evidence) | When the store itself refuses to remove the latch, it remains and the call is still refused (T11). The plan states this exception, and it cannot admit a call |
| 5 | AC-5 results of #1007 | PASS | The cases of `discovery-root-grant.scan.test.ts` and of the doctor suite; evidence/qa-gates/jest-extension.2027-01-01T04-11.md | `git diff <merge-base>..HEAD -- extensions/drm-harness/test` | One assertion was limited to the operations before the latch; it was not weakened for the scan |
| 6 | AC-6 no other remover | PASS | evidence/other/root-grant-removal-search.2027-01-01T03-57.md | reviewer repetition of the search over `src`, `packages`, `scripts`, `.claude/hooks`, `.claude/lib`, `.codex/hooks` | On the head, the removers are the prune and the new confirmation. The PowerShell modules delete only staging files |
| 7 | AC-7 doctor names its own invalid grant | PASS | T15, T16; evidence/regression-testing/fail-before-doctor.2027-01-01T04-01.md | launcher `jest` selection (reviewer) and `jest-extension` (evidence) | Code review CR-1 notes that only the first of several such files is named at a time |
| 8 | AC-8 toolchain and coverage | PASS | evidence/qa-gates/static-typescript.2027-01-01T04-10.md; evidence/qa-gates/jest-extension.2027-01-01T04-11.md; evidence/qa-gates/coverage-comparison.2027-01-01T04-11.md | reviewer read of `extensions/drm-harness/coverage/lcov.info` | 100% lines and branches; 94.44% lines and 95% branches |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 8 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Open the pull request and confirm that CI concludes with success on its head (S9 CI gate).

---

## Acceptance Criteria Check-off

All eight criteria were already checked in `issue.md` by the executor. The reviewer evaluated each one as PASS and made no change to the source file.

### AC Status Summary

- Source: `issue.md`
- Total AC items: 8
- Checked off (delivered): 8
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 8 | 8 | 0 | Checkbox-backed; no newly checked item |
