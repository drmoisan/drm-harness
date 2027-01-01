# Feature Audit: Planner fan-in route of the epic merge gate (#1331)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main`
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance re-review after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `main`
- **Head branch/commit:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (commit `1a57241f4caf22e0ebabfb6c069dce4fe60c7b4d`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: the live pull-request checks and the reviewer's probes in the code review
- **Feature folder used:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`.
- **Scope note:** full branch diff, 95 files.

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
| 1 | Incident layout admitted; regression row recorded | UNVERIFIED | Probe A0; `INCIDENT-ADMIT` passes on Linux | git diff; JUnit report; reviewer probes | Pending: Windows CI result of this head |
| 2 | Admitted path classes, both roots, no `fast_mode` | PASS | Rows `ADMIT-*` | git diff; JUnit report; reviewer probes |  |
| 3 | Stage T text without a planner checkpoint for the target, or for another worktree | PARTIAL | Rows `O5-*`, `T-C-*`; probe A4; probe Z3 | git diff; JUnit report; reviewer probes | N2: a record whose exact `integration_branch` names another epic is admitted |
| 4 | K1 for planner text that is blank, malformed, scalar, or an array | PASS | Rows `K1-*`, `GATE-EMPTY-PLANNER`; probes A8, J1, Z5 | git diff; JUnit report; reviewer probes |  |
| 5 | K1 for two checkpoints that name the branch | PASS | `K1-TWO`, `K1-TWO-IDENTICAL` | git diff; JUnit report; reviewer probes |  |
| 6 | K2 for the refused or missing `next_step` | PARTIAL | Rows `K2-*`; probes Z0 and Z1 | git diff; JUnit report; reviewer probes | N2: an exact `EPIC_EXECUTION_READY` is admitted beside an invisible key variant |
| 7 | K3 for each form outside the canonical one | PASS | Rows `K3-*`; probes A3, A5, A6, E2 | git diff; JUnit report; reviewer probes |  |
| 8 | K4 | PASS | Rows `K4-*`, `GATE-K4-OTHER-BRANCH`; probes L1, L3, L5 | git diff; JUnit report; reviewer probes |  |
| 9 | K5 | PASS | Rows `K5-*`; probes E1, E4 | git diff; JUnit report; reviewer probes | The correction of N2 also covers the names read here |
| 10 | K6, preparation text | PASS | Rows `K6-*` | git diff; JUnit report; reviewer probes | The correction of N2 also covers the names read here |
| 11 | K6, `head_sha` text | PARTIAL | Rows `K6-SHA-*`; probe Z2 | git diff; JUnit report; reviewer probes | N2: a missing `head_sha` is admitted when an invisible key variant holds the value |
| 12 | K7 | PASS | Rows `K7-*` | git diff; JUnit report; reviewer probes |  |
| 13 | K8 | PASS | Rows `K8-*`; probe E5; rule read | git diff; JUnit report; reviewer probes |  |
| 14 | Reader errors deny | PASS | Rows `ERR-*`; code read | git diff; JUnit report; reviewer probes |  |
| 15 | Malformed epic checkpoint keeps stage T; a resolving one decides | PARTIAL | Rows `O3-*`, `GATE-EMPTY-EPIC`; probes A7 and Z4 | git diff; JUnit report; reviewer probes | N2: an epic checkpoint that names the branch is overlooked when an invisible key variant precedes the key |
| 16 | Abort, continue, and main sync keep stage T | PASS | Rows `O2-*` | git diff; JUnit report; reviewer probes |  |
| 17 | `main` and other branches keep their decision | PASS | `T-MAIN`, `T-OTHER-BRANCH`; call site read | git diff; JUnit report; reviewer probes |  |
| 18 | Git calls and their maximum | PASS | Count tests with a maximum of six; code and spec table read | git diff; JUnit report; reviewer probes |  |
| 19 | Existing leg suites pass unmodified | PASS | Not in the diff; remediation gate | git diff; JUnit report; reviewer probes |  |
| 20 | Gate-level rows for both gates | UNVERIFIED | `INCIDENT-ADMIT` and `GATE-K2-READY` pass in both suites on Linux | git diff; JUnit report; reviewer probes | Pending: Windows CI result of this head |
| 21 | Parity, manifests, guard, seam, and size | PASS | Parity suite; hashes compared by the reviewer | git diff; JUnit report; reviewer probes |  |
| 22 | Wording contract of `epic-plan` | PASS | Fan-in wording suite; text read | git diff; JUnit report; reviewer probes |  |
| 23 | Brief sentence and no drift | PASS | `-Check` run by the reviewer, exit 0 | git diff; JUnit report; reviewer probes |  |
| 24 | Ledger entry 0017 | PASS | Ledger suites; commit subjects read | git diff; JUnit report; reviewer probes |  |
| 25 | Excluded files unchanged | PASS | Diff list read | git diff; JUnit report; reviewer probes |  |
| 26 | Header states the residual risks | PASS | Five risks, equal to the spec | git diff; JUnit report; reviewer probes |  |
| 27 | Coverage, and a complete format, analyze, and test pass | UNVERIFIED | Local selection: 98.44% to 100% per file, no drop on a changed line; static checks clean | git diff; JUnit report; reviewer probes | Pending: full CI pass of this head |

### Issue safety requirement

| Requirement | Status | Evidence |
|---|---|---|
| The planner's fan-in merge is admitted under durable state | PASS | Probes A0 and A1 in both runtimes |
| Every other unverified merge stays denied | FAIL | N2: four records that do not meet the condition are admitted. Every other probed input that the merge base denied is denied, except J2 and J3, which the spec admits |
| An unreadable or ambiguous condition denies | FAIL | N2; damaged, empty, and unreadable checkpoints do deny |
| Tests cover the denied and the admitted cases in every copy of every runtime | PARTIAL | 227 shared rows in both runtimes and byte-identical bundle copies; no row for N2 |

Cases in which the merge-base gate already takes no decision, unchanged by this branch: a Codex merge without `-C`, an integration worktree with a detached HEAD, and a `-C` path that is no listed worktree.

### Requirement test inventory

Every one of the 227 fixture rows has a passed test in both runtimes in the JUnit report of the verification run, which holds 4432 tests and no failure. The rows compare the exact reason. The `NO-TEST:` reasons of R-008 and R-015 hold; R-015 waits for the CI run of this head.

---

## Summary

**Overall Feature Readiness:** NOT READY

**Criteria summary:**
- **PASS:** 20 criteria
- **PARTIAL:** 4 criteria (AC-3, AC-6, AC-11, AC-15)
- **UNVERIFIED:** 3 criteria (AC-1, AC-20, AC-27, pending CI)
- **FAIL:** 0 criteria

**Top gaps:**

1. N2: property names are not compared by code unit.
2. The Windows CI result of this head is not available yet.

**Recommended follow-up verification steps:**

1. Correct N2 and add the rows named in the remediation inputs.
2. Confirm the Windows PowerShell shards in CI at the corrected head.

---

## Acceptance Criteria Check-off

This review did not change `spec.md`. AC-3, AC-6, AC-11, and AC-15 are already checked there. They pass for every input that their rows name, and N2 leaves a gap in each of them. The correction of N2 closes the gap, so the boxes do not need a reset if the cycle completes. AC-1, AC-20, and AC-27 stay unchecked until CI has passed on the final head.

### Acceptance Criteria Status

- Source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`
- Total AC items: 27
- Checked off (delivered): 24
- Remaining (unchecked): 3
- Items remaining: AC-1, AC-20, AC-27 (pending CI)

| Source File | Total AC | Confirmed (PASS) | Not confirmed | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 27 | 20 | 7 | 4 partial because of N2; 3 pending CI |
