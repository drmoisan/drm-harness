# Feature Audit: Docs analyzers leave inputs unsorted (#1377)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1377-docs-analyzers-leave-inputs-unsorted`
**Base Branch:** `main`
**Head Branch:** `bug/docs-analyzers-leave-inputs-unsorted-1377`
**Work Mode:** `full-bug`
**Audit Type:** Initial audit

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` at `9d5094026173c950e95c466cda154b52f3f3aa17`)
- **Head branch/commit:** `bug/docs-analyzers-leave-inputs-unsorted-1377` (commit `018dbcf1a0831eff95049b6e1a048acc3d629b1a`)
- **Merge base:** `9d5094026173c950e95c466cda154b52f3f3aa17`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml`
- **Feature folder used:** `.dev/active/1377-docs-analyzers-leave-inputs-unsorted`
- **Requirements source:** `spec.md`, section `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 55 files. The PR context carries the reviewed head, so it was not refreshed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

The texts are shortened.

1. AC1: each site has a raw-output test that fails before the fix and passes after it.
2. AC2: each docs site calls the helper; the UX site uses the casts with a comment; no uncast two-array sort remains.
3. AC3: named helper tests pass for the six listed scenarios.
4. AC4: the UX golden test passes; no golden file, fixture, or pack manifest changes.
5. AC5: the manifest, parity, and push-down tests pass.
6. AC6: no existing test is removed, skipped, or weakened; none is added to the two named file groups.
7. AC7: one clean final pass, at least 85% line coverage, and no loss on changed lines.
8. AC8: each changed test file has at most 500 lines and takes less than 60 seconds in CI.
9. AC9: the full CI run on the head succeeds within 15 minutes.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC1 | PASS | evidence/regression-testing/fail-before.2027-01-02T18-02.md; evidence/regression-testing/pass-after.2027-01-02T18-14.md | `read`, and read of the JUnit file | Seven sites, each with a failing and then passing test. No case sorts its output |
| 2 | AC2 | PASS | Branch diff; evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md | reviewer search for `Sort(` with two arrays | The six calls and the UX comment are present |
| 3 | AC3 | PASS | JUnit file of the final run | read of the JUnit file | Seven cases passed, including a null item |
| 4 | AC4 | PASS | JUnit file: UX-14 handoff output equals the golden fixture entry | `git diff --name-status 9d5094026..HEAD` | No golden file, fixture, or manifest in the diff |
| 5 | AC5 | PASS | JUnit file; evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md | reviewer SHA-256 comparison | Nine copies equal their sources |
| 6 | AC6 | PASS | Branch diff of `tests/` | `git diff 9d5094026..HEAD -- tests` | 135 lines added, 0 removed, no skip |
| 7 | AC7 | PASS | evidence/qa-gates/final-qc-static.powershell.2027-01-02T18-26.md; evidence/qa-gates/final-qc-pester.2027-01-02T18-34.md; evidence/qa-gates/coverage-delta.2027-01-02T18-34.md | reviewer recomputation from the coverage XML | 97.35% lines repo-wide, 11 of 11 changed lines covered. The pass followed a restart that a missing host command caused |
| 8 | AC8 | UNVERIFIED | evidence/qa-gates/scope-and-parity.2027-01-02T18-34.md | `gh pr checks 1393` | CI-dependent. The line limit is met (at most 496), and local times are below 5 s. CI times did not exist yet |
| 9 | AC9 | UNVERIFIED | none yet | `gh pr checks 1393` | CI-dependent. The heavy jobs were still running at the time of this review |

---

## Summary

**Overall Feature Readiness:** PASS, with two criteria that wait for CI

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria (AC8 and AC9, both CI-dependent)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None in the change itself. AC8 and AC9 need the CI results of this head.

**Recommended follow-up verification steps:**

1. At S9, read the JUnit times of the eight changed test files and the elapsed time of the CI run.
2. At S9, confirm that the integration lane ran `DocsReferenceIntegration.Tests.ps1` with success (inventory row PF-001).
3. Compare the CI line coverage with the baseline of 97.42%.

---

## Acceptance Criteria Check-off

AC1 to AC7 were already checked in `spec.md`, and each is evaluated as PASS. The reviewer checked off no further item and changed no source file. The orchestrator owns the check-off of AC8 and AC9 at S9.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 9
- Checked off (delivered): 7
- Remaining (unchecked): 2
- Items remaining: AC8 and AC9 (pending CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 9 | 7 | 2 | Checkbox-backed; no newly checked item |
