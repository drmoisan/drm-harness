# Feature Audit: Planner fan-in route of the epic merge gate (#1331)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main`
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance re-review after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main`
- **Head branch/commit:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (commit `1d7f083ab1791e868259890d43c44d29dcb5d73c`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: the live pull-request checks and the reviewer's probes in the code review
- **Feature folder used:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`.
- **Scope note:** full branch diff, 87 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — 27 criteria

### Acceptance criteria (short form)

1. AC-1: Incident layout admitted; regression row recorded
2. AC-2: Admitted path classes, both roots, no `fast_mode`
3. AC-3: Stage T text without a planner checkpoint for the target, or for another worktree
4. AC-4: K1 for planner text that is blank, malformed, scalar, or an array
5. AC-5: K1 for two checkpoints that name the branch
6. AC-6: K2 for the refused or missing `next_step`
7. AC-7: K3 for each form outside the canonical one
8. AC-8: K4
9. AC-9: K5
10. AC-10: K6, preparation text
11. AC-11: K6, `head_sha` text
12. AC-12: K7
13. AC-13: K8
14. AC-14: Reader errors deny
15. AC-15: Malformed epic checkpoint keeps stage T; a resolving one decides
16. AC-16: Abort, continue, and main sync keep stage T
17. AC-17: `main` and other branches keep their decision
18. AC-18: Git calls and their maximum
19. AC-19: Existing leg suites pass unmodified
20. AC-20: Gate-level rows for both gates
21. AC-21: Parity, manifests, guard, seam, and size
22. AC-22: Wording contract of `epic-plan`
23. AC-23: Brief sentence and no drift
24. AC-24: Ledger entry 0017
25. AC-25: Excluded files unchanged
26. AC-26: Header states the residual risks
27. AC-27: Coverage, and a complete format, analyze, and test pass

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Incident layout admitted; regression row recorded | PASS | Probe Q0; `INCIDENT-ADMIT` passes in both suites on Linux and Windows | git diff; JUnit report; reviewer probes | Previously PARTIAL |
| 2 | Admitted path classes, both roots, no `fast_mode` | PASS | Rows `ADMIT-*` | git diff; JUnit report; reviewer probes |  |
| 3 | Stage T text without a planner checkpoint for the target, or for another worktree | PASS | Rows `O5-*`, `T-C-*`; probe Q9 | git diff; JUnit report; reviewer probes | Previously FAIL. N1 concerns a listed path, not another path |
| 4 | K1 for planner text that is blank, malformed, scalar, or an array | PASS | Rows `K1-*`, `GATE-EMPTY-PLANNER`; probe Q16 | git diff; JUnit report; reviewer probes | Previously PARTIAL |
| 5 | K1 for two checkpoints that name the branch | PASS | `K1-TWO`, `K1-TWO-IDENTICAL` | git diff; JUnit report; reviewer probes |  |
| 6 | K2 for the refused or missing `next_step` | PASS | Rows `K2-*`; probe Q18 | git diff; JUnit report; reviewer probes |  |
| 7 | K3 for each form outside the canonical one | PASS | Rows `K3-*`; probes Q3 to Q7, Q10, Q11 | git diff; JUnit report; reviewer probes | Previously FAIL |
| 8 | K4 | PASS | Rows `K4-*`; probe L1a | git diff; JUnit report; reviewer probes |  |
| 9 | K5 | PASS | Rows `K5-*`; probe Q2 | git diff; JUnit report; reviewer probes |  |
| 10 | K6, preparation text | PASS | Rows `K6-*` | git diff; JUnit report; reviewer probes |  |
| 11 | K6, `head_sha` text | PASS | Rows `K6-SHA-*` | git diff; JUnit report; reviewer probes |  |
| 12 | K7 | PASS | Rows `K7-*` | git diff; JUnit report; reviewer probes |  |
| 13 | K8 | PASS | Rows `K8-*`; rule read | git diff; JUnit report; reviewer probes |  |
| 14 | Reader errors deny | PASS | Rows `ERR-*`; probes Q14, Q15 | git diff; JUnit report; reviewer probes |  |
| 15 | Malformed epic checkpoint keeps stage T; a resolving one decides | PASS | Rows `O3-*`, `GATE-EMPTY-EPIC`; probes Q12, Q13 | git diff; JUnit report; reviewer probes | Previously PARTIAL |
| 16 | Abort, continue, and main sync keep stage T | PASS | Rows `O2-*` | git diff; JUnit report; reviewer probes |  |
| 17 | `main` and other branches keep their decision | PASS | `T-MAIN`, `T-OTHER-BRANCH`; call site read | git diff; JUnit report; reviewer probes |  |
| 18 | Git calls and their maximum | PASS | Two count tests; code read | git diff; JUnit report; reviewer probes | N1 changes the spec table, not this criterion |
| 19 | Existing leg suites pass unmodified | PASS | Not in the diff; remediation gate | git diff; JUnit report; reviewer probes |  |
| 20 | Gate-level rows for both gates | PASS | `INCIDENT-ADMIT` and `GATE-K2-READY` pass in both suites on Linux and Windows | git diff; JUnit report; reviewer probes | Previously PARTIAL |
| 21 | Parity, manifests, guard, seam, and size | PASS | Parity suite; hashes compared by the reviewer | git diff; JUnit report; reviewer probes |  |
| 22 | Wording contract of `epic-plan` | PASS | Fan-in wording suite; text read | git diff; JUnit report; reviewer probes |  |
| 23 | Brief sentence and no drift | PASS | `-Check` run by the reviewer, exit 0 | git diff; JUnit report; reviewer probes |  |
| 24 | Ledger entry 0017 | PASS | Ledger suites; commit subjects read | git diff; JUnit report; reviewer probes |  |
| 25 | Excluded files unchanged | PASS | Diff list read | git diff; JUnit report; reviewer probes |  |
| 26 | Header states the residual risks | PASS | Six risks, equal to the spec | git diff; JUnit report; reviewer probes | N1 replaces risk 6 |
| 27 | Coverage, and a complete format, analyze, and test pass | PASS | CI: 98.68% to 100%, no drop; full CI run passed; direct static checks clean | git diff; JUnit report; reviewer probes | Previously PARTIAL. To be confirmed again on the final head |

### Issue safety requirement

| Requirement | Status | Evidence |
|---|---|---|
| The planner's fan-in merge is admitted under durable state | PASS | Probes Q0 and Q1 in both runtimes |
| Every other unverified merge stays denied | FAIL | N1: in three states an admitted command merges into a branch that the route did not verify |
| An unreadable or ambiguous condition denies | FAIL | N1; damaged and unreadable checkpoints do deny |
| Tests cover the denied and the admitted cases in every copy of every runtime | PARTIAL | 212 shared rows in both runtimes and byte-identical bundle copies; no row for N1 |

### Requirement test inventory

Every fixture row was found at least twice, once for each runtime, in the JUnit report of the remediation gate, which holds 4398 tests and no failure. The gate rows of both suites were read and assert their requirement. The `NO-TEST:` reasons of R-008 and R-015 hold, and the CI run supplies the evidence for R-015.

---

## Summary

**Overall Feature Readiness:** NOT READY

**Criteria summary:**
- **PASS:** 27 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps:**

1. N1: the route does not check the branch that is checked out in the target folder. No acceptance criterion names this case; the issue's safety requirement does.

**Recommended follow-up verification steps:**

1. Correct N1 and add the rows named in the remediation inputs.
2. Confirm the Windows PowerShell shards in CI at the corrected head.

---

## Acceptance Criteria Check-off

This review did not change `spec.md`. All 27 criteria pass at the reviewed head. AC-1, AC-20, and AC-27 depend on CI, and the correction of N1 creates a new head. Their boxes stay unchecked until CI has passed on the final head; the orchestrator run checks them off then.

### Acceptance Criteria Status

- Source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`
- Total AC items: 27
- Checked off (delivered): 24
- Remaining (unchecked): 3
- Items remaining: AC-1, AC-20, AC-27 (pass at the reviewed head; check-off waits for the final head)

| Source File | Total AC | Confirmed (PASS) | Not confirmed | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 27 | 27 | 0 | Checkbox-backed; 3 boxes open until the final head |
