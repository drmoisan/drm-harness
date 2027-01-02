# Feature Audit: UX review corrections (Issue #1386)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1386-ux-review-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-review-corrections-1386`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance review after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `6d4355ccad512488bfb8745d783ce4eb06350b5b`)
- **Head branch/commit:** `bug/ux-review-corrections-1386` (commit `5c8864b7c5630b76feba76a1de7b6fa3bb082a24`)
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

The texts are shortened. The identifier gives the full text at the reviewed head. Cycle 1 changed no criterion text.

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
| 1 | AC-1 | PASS | 9 tests; fail-before record; `codex-routing-hooks.2027-01-02T13-14.md`; equal copies | Read `pester-junit.xml`; blob comparison | No live Codex start was tested |
| 2 | AC-2 | PASS | `AC-2 does not refuse <Form> with four gates approved` on both runtimes | Read `pester-junit.xml`; probe | "Current" is the recorded status; no hash is recomputed |
| 3 | AC-3 | PASS | `AC-3 refuses <Form> when <StateCase>`; policy rows | Read `pester-junit.xml`; probe with G2 `stale`, `reopened`, and `revoked` | `reopened` stands for revoked; the text `revoked` is refused too |
| 4 | AC-4 | PASS | `AC-4 refuses <Form> from <Place> as a store write <StateCase>` and the near-miss and kept rows; 7992 probe decisions per runtime | Read `pester-junit.xml`; probe of both runtimes against the merge base and the first reviewed head | F1 is closed; the stated limits remain |
| 5 | AC-5 | PASS | Text contract tests; `ac36-change.2027-01-02T14-04.md`; the text of AC-36 | `git diff`; reading | F3 is a related text gap outside this criterion |
| 6 | AC-6 | PASS | 17 joint tests and the text rows | Read `pester-junit.xml`; `git diff --name-only` | No preimplementation gate file is in the diff |
| 7 | AC-7 | PASS | Text rows; the matcher configuration is not in the diff | Generator check; reading |  |
| 8 | AC-8 | PASS | Text rows; `## Setup in a Destination` | Reading |  |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 8 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

None.

**Recommended follow-up verification steps:**

1. The epic parent decides the two wording items of #1327 (F3).
2. Evaluate CI with the Windows jobs on the integration pull request.

---

## Acceptance Criteria Check-off

Each of the 8 criteria is checked in `spec.md` at the reviewed head. This review confirms each mark, including AC-4, which cycle 1 cleared and set again. The review changed no checkbox.

### Acceptance Criteria Status

- Source: `.dev/active/1386-ux-review-corrections/spec.md`
- Total AC items: 8
- Checked off (delivered): 8
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 8 | 8 | 0 | Checkbox-backed; no new check-off in this review |
