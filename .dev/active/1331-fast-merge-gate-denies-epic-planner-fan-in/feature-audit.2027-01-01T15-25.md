# Feature Audit: Planner fan-in route of the epic merge gate (#1331)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
**Base Branch:** `main`
**Head Branch:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331`
**Work Mode:** `full-bug`
**Audit Type:** First acceptance review

---

## Scope and Baseline

- **Base branch:** `main`
- **Head branch/commit:** `bug/fast-merge-gate-denies-epic-planner-fan-in-1331` (commit `0c4ec6f795ced3be6dfc45f729a33f8a4dc79434`)
- **Merge base:** `49e2fdcf90266083dd0d7efd4d952909058ae284`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: .dev/active/1331-fast-merge-gate-denies-epic-planner-fan-inUN and the reviewer's probes in the code review
- **Feature folder used:** `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-bug`.
- **Scope note:** full branch diff, 68 files.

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
| 1 | Incident layout admitted; regression row recorded | PARTIAL | The gates admit it (probe P0). `INCIDENT-ADMIT` of the Claude suite fails on Windows | git diff; CI shard reports; reviewer probes | F4 |
| 2 | Admitted path classes, both roots, no `fast_mode` | PASS | Rows `ADMIT-*`; K8 rule read | git diff; CI shard reports; reviewer probes |  |
| 3 | Stage T text without a planner checkpoint for the target, or for another worktree | FAIL | Rows `O5-*` pass, but a `-C` path at another integration worktree is admitted (P1, P2) | git diff; CI shard reports; reviewer probes | F1 |
| 4 | K1 for planner text that is blank, malformed, scalar, or an array | PARTIAL | Rows `K1-*` pass; a zero-length file beside a valid checkpoint is admitted (P7) | git diff; CI shard reports; reviewer probes | F3 |
| 5 | K1 for two checkpoints that name the branch | PASS | `K1-TWO`, `K1-TWO-IDENTICAL` | git diff; CI shard reports; reviewer probes |  |
| 6 | K2 for the refused or missing `next_step` | PASS | Rows `K2-*` | git diff; CI shard reports; reviewer probes |  |
| 7 | K3 for each form outside the canonical one | FAIL | Rows `K3-*` pass, but further heads and a removed operand are admitted under PowerShell (P3, P4, P5) | git diff; CI shard reports; reviewer probes | F2 |
| 8 | K4 | PASS | Rows `K4-*` | git diff; CI shard reports; reviewer probes |  |
| 9 | K5 | PASS | Rows `K5-*`; P10 | git diff; CI shard reports; reviewer probes |  |
| 10 | K6, preparation text | PASS | Rows `K6-*` | git diff; CI shard reports; reviewer probes |  |
| 11 | K6, `head_sha` text | PASS | Rows `K6-SHA-*` | git diff; CI shard reports; reviewer probes |  |
| 12 | K7 | PASS | Rows `K7-*` | git diff; CI shard reports; reviewer probes |  |
| 13 | K8 | PASS | Rows `K8-*`; P11 | git diff; CI shard reports; reviewer probes |  |
| 14 | Reader errors deny | PASS | Rows `ERR-*`; P12 | git diff; CI shard reports; reviewer probes |  |
| 15 | Malformed epic checkpoint keeps stage T; a resolving one decides | PARTIAL | Rows `O3-*` pass; a zero-length epic checkpoint is ignored (P6) | git diff; CI shard reports; reviewer probes | F3 |
| 16 | Abort, continue, and main sync keep stage T | PASS | Rows `O2-*` | git diff; CI shard reports; reviewer probes |  |
| 17 | `main` and other branches keep their decision | PASS | `T-MAIN`, `T-OTHER-BRANCH`; call site read | git diff; CI shard reports; reviewer probes |  |
| 18 | Git calls and their maximum | PASS | Two count tests; code read | git diff; CI shard reports; reviewer probes |  |
| 19 | Existing leg suites pass unmodified | PASS | Not in the diff; CI shards | git diff; CI shard reports; reviewer probes |  |
| 20 | Gate-level rows for both gates | PARTIAL | Codex rows pass; the Claude rows fail on Windows | git diff; CI shard reports; reviewer probes | F4 |
| 21 | Parity, manifests, guard, seam, and size | PASS | Parity suite; hashes compared by the reviewer | git diff; CI shard reports; reviewer probes |  |
| 22 | Wording contract of `epic-plan` | PASS | Fan-in wording suite; text read | git diff; CI shard reports; reviewer probes |  |
| 23 | Brief sentence and no drift | PASS | `-Check` run by the reviewer, exit 0 | git diff; CI shard reports; reviewer probes |  |
| 24 | Ledger entry 0017 | PASS | Ledger suites in CI; entry read | git diff; CI shard reports; reviewer probes |  |
| 25 | Excluded files unchanged | PASS | Diff list read | git diff; CI shard reports; reviewer probes |  |
| 26 | Header states the residual risks | PASS | Seven risks present | git diff; CI shard reports; reviewer probes | F3 removes risk 7; the Minor row adds one |
| 27 | Coverage, and a complete format, analyze, and test pass | PARTIAL | Coverage: 98.68% to 100%, no drop. The test pass is not complete on Windows | git diff; CI shard reports; reviewer probes | F4 |

### Issue safety requirement

| Requirement | Status | Evidence |
|---|---|---|
| The planner's fan-in merge is admitted under durable state | PASS | Probe P0 in both runtimes |
| Every other unverified merge stays denied | FAIL | F1 and F2 |
| An unreadable or ambiguous condition denies | FAIL | F3; an unreadable file and two matching checkpoints do deny |
| Tests cover the denied and the admitted cases in every copy of every runtime | PARTIAL | 192 shared rows in both runtimes and byte-identical bundle copies; no row for F1 to F3 |

### Requirement test inventory

The helper rows run in both runtimes through one fixture and assert the exact reason. The fixture, the gate suites, and the wording suite were read and assert their requirement. The executor's JUnit check lists 119 rows with a passed test. The tests of R-073, R-074, and R-075 fail on Windows and are part of F4. The `NO-TEST:` reasons of R-097, R-098, R-099, and R-100 hold; for R-099, CI shows that the full test pass is not complete.

---

## Summary

**Overall Feature Readiness:** NOT READY

**Criteria summary:**
- **PASS:** 20 criteria
- **PARTIAL:** 5 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 2 criteria

**Top gaps:**

1. F2: PowerShell reads some admitted commands as a merge of another commit.
2. F1: the target worktree is compared inexactly.
3. F3: a zero-length checkpoint file is ignored.
4. F4: four tests fail on Windows, and the required CI gate is red.

**Recommended follow-up verification steps:**

1. Correct F1 to F4 and add the rows named in the remediation inputs.
2. Confirm the Windows PowerShell shards in CI.

---

## Acceptance Criteria Check-off

The executor had already checked all 27 criteria in `spec.md`. This review did not change `spec.md`. The marks of AC-1, AC-3, AC-4, AC-7, AC-15, AC-20, and AC-27 are not supported by this review and must be verified again after the remediation.

### Acceptance Criteria Status

- Source: `.dev/active/1331-fast-merge-gate-denies-epic-planner-fan-in/spec.md`
- Total AC items: 27
- Checked off (delivered): 27 in the file; 20 confirmed by this review
- Remaining (unchecked): 0 in the file; 7 not confirmed
- Items remaining: AC-1, AC-3, AC-4, AC-7, AC-15, AC-20, AC-27

| Source File | Total AC | Confirmed (PASS) | Not confirmed | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 27 | 20 | 7 | Checkbox-backed |
