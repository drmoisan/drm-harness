# Feature Audit: UX review corrections (Issue #1386)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1386-ux-review-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-review-corrections-1386`
**Work Mode:** `full-bug`
**Audit Type:** First acceptance review

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `6d4355ccad512488bfb8745d783ce4eb06350b5b`)
- **Head branch/commit:** `bug/ux-review-corrections-1386` (commit `684f735a581b886768747c730aebb1f325c8fe35`)
- **Merge base:** `6d4355ccad512488bfb8745d783ce4eb06350b5b`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1386-ux-review-corrections/evidence/`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `full-bug`, so `spec.md` is the only criteria source.
- **Scope note:** Full branch diff. No criterion depends on CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1386-ux-review-corrections/spec.md` — 8 criteria

### Acceptance criteria

The texts are shortened. The identifier gives the full text at the reviewed head.

1. AC-1: `ux-state.json` is read by the Codex attestation; wrong, missing, and malformed receipts stay invalid; the other hooks are recorded.
2. AC-2: With four approved and current gates, the four named commands are not refused on both runtimes.
3. AC-3: With a gate not approved, stale, or revoked, or an unreadable state or profile, the refusal is unchanged.
4. AC-4: The receipt store is refused in every state, also for an unreadable text that names the store.
5. AC-5: The scope change of AC-36 is stated in the help, the guide, the issue, and AC-36 itself, with date, #1386, and confirmation.
6. AC-6: The `.json` form, its refused cases, and the checkpoint need are stated, and a joint test proves them; the gate is unchanged.
7. AC-7: The Codex skill says that only generated profiles may be started, and why; no configuration changes.
8. AC-8: The guide documents `.dev/ux/** -text`, its reason, and that the effect was not tested.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | 9 tests; fail-before record; `codex-routing-hooks.2027-01-02T13-14.md` with 36 rows; equal copies | Read `pester-junit.xml`; blob comparison | No live Codex start was tested |
| 2 | AC-2 | PASS | `AC-2 does not refuse <Form> with four gates approved`, 8 tests | Read `pester-junit.xml`; probe | "Current" is the recorded status; no hash is recomputed |
| 3 | AC-3 | PASS | `AC-3 refuses <Form> when <StateCase>`; 16 policy rows | Read `pester-junit.xml`; probe with G2 `stale` | `reopened` stands for revoked |
| 4 | AC-4 | PARTIAL | Each text that names the store is refused in every state. A hidden target is admitted with four gates approved when the working directory is the store or its parent folder | Probe of both runtimes against the merge base | F1; the form is not among the stated limits |
| 5 | AC-5 | PASS | Text contract tests; `ac36-change.2027-01-02T14-04.md`; the text of AC-36 | `git diff`; reading | F3 is a related text gap outside this criterion |
| 6 | AC-6 | PASS | 8 admitted and 9 refused rows; 80 text rows | Read `pester-junit.xml`; `git diff --name-only` | No gate file is in the diff |
| 7 | AC-7 | PASS | 4 text rows; the matcher configuration is not in the diff | Generator check; reading |  |
| 8 | AC-8 | PASS | 4 text rows; `## Setup in a Destination` | Reading |  |

---

## Summary

**Overall Feature Readiness:** PARTIAL

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 1 criterion (AC-4)
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. F1: the store rule does not consider the working directory of the call. `remediation-inputs.2027-01-02T14-08.md` holds the correction.

**Recommended follow-up verification steps:**

1. Run both ApprovedGates test files with rows for a working directory in the store, below it, and in its parent folder.
2. Evaluate the Windows jobs on the integration pull request.

---

## Acceptance Criteria Check-off

The review changed no checkbox, because the caller limits it to the review artifacts. Seven PASS criteria were already checked. AC-4 is checked in `spec.md` and is not met; the remediation cycle clears the mark and sets it again after the verification passes.

### Acceptance Criteria Status

- Source: `.dev/active/1386-ux-review-corrections/spec.md`
- Total AC items: 8
- Checked off (delivered): 7 verified; AC-4 also carries a mark that this review does not confirm
- Remaining (unchecked): 1
- Items remaining: AC-4

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 8 | 7 | 1 | Checkbox-backed; the mark of AC-4 is to be cleared |
