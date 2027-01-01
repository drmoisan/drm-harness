# Feature Audit: Planner fan-in route of the epic merge gate (#1331)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main`
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance re-review after remediation cycle 3 and a merge of `main`

---

## Scope and Baseline

- **Base branch:** `main`
- **Head branch/commit:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (commit `a13f4ce3b5b7382f2e29ef081e4c90aa0d374598`)
- **Merge base:** `c4c80d2b8e337e16bdbbbc32f8f00dbd1ff3c1d1`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: the live pull-request checks and the reviewer's probes in the code review
- **Feature folder used:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`.
- **Scope note:** full branch diff, 117 files.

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
| 1 | Incident layout admitted; regression row recorded | UNVERIFIED | Probe V1; `INCIDENT-ADMIT` passes on Linux | git diff; JUnit report; reviewer probes | Pending: Windows CI result of this head |
| 2 | Admitted path classes, both roots, no `fast_mode` | PASS | Rows `ADMIT-*` | git diff; JUnit report; reviewer probes |  |
| 3 | Stage T text without a planner checkpoint for the target, or for another worktree | PASS | Rows `O5-*`, `T-C-*`; probes B1, F1, Z3 | git diff; JUnit report; reviewer probes |  |
| 4 | K1 for planner text that is blank, malformed, scalar, or an array | PASS | Rows `K1-*`, `GATE-EMPTY-PLANNER`; probes F3, A4, J0 | git diff; JUnit report; reviewer probes |  |
| 5 | K1 for two checkpoints that name the branch | PASS | `K1-TWO`, `K1-TWO-IDENTICAL` | git diff; JUnit report; reviewer probes |  |
| 6 | K2 for the refused or missing `next_step` | PASS | Rows `K2-*`; probes Z1 and A5 | git diff; JUnit report; reviewer probes |  |
| 7 | K3 for each form outside the canonical one | PASS | Rows `K3-*`; probes B2 to B4, F2 | git diff; JUnit report; reviewer probes |  |
| 8 | K4 | PASS | Rows `K4-*`, `GATE-K4-OTHER-BRANCH`; probes L1, L3, L5 | git diff; JUnit report; reviewer probes |  |
| 9 | K5 | PASS | Rows `K5-*`; probes B5, B7, W2 | git diff; JUnit report; reviewer probes |  |
| 10 | K6, preparation text | PASS | Rows `K6-*`; probe B8 | git diff; JUnit report; reviewer probes |  |
| 11 | K6, `head_sha` text | PASS | Rows `K6-SHA-*`; probe Z2 | git diff; JUnit report; reviewer probes |  |
| 12 | K7 | PASS | Rows `K7-*` | git diff; JUnit report; reviewer probes |  |
| 13 | K8 | PASS | Rows `K8-*`; probe W3; rule read | git diff; JUnit report; reviewer probes |  |
| 14 | Reader errors deny | PASS | Rows `ERR-*`; probes U1 to U4 | git diff; JUnit report; reviewer probes |  |
| 15 | Malformed epic checkpoint keeps stage T; a resolving one decides | PASS | Rows `O3-*`, `T-EPIC-*`, `GATE-EMPTY-EPIC`; probes F3, Z4, A3, U6 | git diff; JUnit report; reviewer probes |  |
| 16 | Abort, continue, and main sync keep stage T | PASS | Rows `O2-*`; probe B6 | git diff; JUnit report; reviewer probes |  |
| 17 | `main` and other branches keep their decision | PASS | `T-MAIN`, `T-OTHER-BRANCH`; call site read | git diff; JUnit report; reviewer probes |  |
| 18 | Git calls and their maximum | PASS | Count tests with a maximum of six; code and spec table read | git diff; JUnit report; reviewer probes |  |
| 19 | Existing leg suites pass unmodified | PASS | Not in the diff; 252 tests pass in each runtime in the gate run of cycle 3 | git diff; JUnit report; reviewer probes |  |
| 20 | Gate-level rows for both gates | UNVERIFIED | `INCIDENT-ADMIT` and `GATE-K2-READY` pass in both suites on Linux | git diff; JUnit report; reviewer probes | Pending: Windows CI result of this head |
| 21 | Parity, manifests, guard, seam, and size | PASS | Parity suite; hashes compared by the reviewer | git diff; JUnit report; reviewer probes |  |
| 22 | Wording contract of `epic-plan` | PASS | Fan-in wording suite; text read | git diff; JUnit report; reviewer probes |  |
| 23 | Brief sentence and no drift | PASS | `-Check` run by the reviewer, exit 0 | git diff; JUnit report; reviewer probes |  |
| 24 | Ledger entry 0017 | PASS | Ledger suites; commit subjects read | git diff; JUnit report; reviewer probes |  |
| 25 | Excluded files unchanged | PASS | Diff list read | git diff; JUnit report; reviewer probes |  |
| 26 | Header states the residual risks | PASS | Five risks, equal to the spec | git diff; JUnit report; reviewer probes |  |
| 27 | Coverage, and a complete format, analyze, and test pass | UNVERIFIED | Local runs: 98.44% to 100% per file, no drop on a changed line; static checks clean | git diff; JUnit report; reviewer probes | Pending: full CI pass of this head. Shard 2 failed in its setup step and must be run again |

### Issue safety requirement

| Requirement | Status | Evidence |
|---|---|---|
| The planner's fan-in merge is admitted under durable state | PASS | Probes V1, V2, and W1 in both runtimes |
| Every other unverified merge stays denied | PASS | No probed input outside the verified condition is admitted |
| An unreadable or ambiguous condition denies | PASS | Probes F3, A3 to A5, Z1 to Z4, and U1 to U4 |
| Tests cover the denied and the admitted cases in every copy of every runtime | PASS | 303 shared rows in both runtimes and byte-identical bundle copies |
| A fan-in that follows the `epic-plan` skill is admitted | PASS | Probe W1: two children in sequence, in both runtimes, with the real merges |
| The merge of `main` keeps both sides | PASS | The merge tree equals the automatic merge of the parents |

Behavior that the merge-base gate already has, unchanged by this branch: it takes no decision for a Codex merge without `-C` or for an integration worktree with a detached HEAD, and it does not read checkpoints below a worktree that git lists as prunable.

### Requirement test inventory

Every one of the 303 fixture rows has a passed test in both runtimes in the JUnit report of the sync check, which holds 5620 tests and no failure. The rows compare the exact reason. Every test id in the inventories of the remediation plans exists in the reports. The `NO-TEST:` reasons hold: R-006 is documentation, and R-030 needs real repositories, which the probes cover.

---

## Summary

**Overall Feature Readiness:** READY, subject to CI on this head

**Criteria summary:**
- **PASS:** 24 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 3 criteria (AC-1, AC-20, AC-27, pending CI)
- **FAIL:** 0 criteria

**Top gaps:**

1. The Windows CI result of this head is not available yet. Shard 2 failed in its setup step, before any test.

**Recommended follow-up verification steps:**

1. Run shard 2 again and confirm that CI passes on this head.
2. File the follow-up issue from the three files in `evidence/other/`.

---

## Acceptance Criteria Check-off

This review did not change `spec.md`. The 24 criteria with the status PASS are already checked there. AC-1, AC-20, and AC-27 stay unchecked until CI has passed on the final head.

### Acceptance Criteria Status

- Source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`
- Total AC items: 27
- Checked off (delivered): 24
- Remaining (unchecked): 3
- Items remaining: AC-1, AC-20, AC-27 (pending CI)

| Source File | Total AC | Confirmed (PASS) | Not confirmed | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 27 | 24 | 3 | 3 pending CI |
