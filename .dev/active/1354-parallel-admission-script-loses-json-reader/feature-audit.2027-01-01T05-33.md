# Feature Audit: Parallel admission script loses its JSON reader (Issue #1354)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
**Base Branch:** `main`
**Head Branch:** `bug/parallel-admission-script-loses-json-reader-1354`
**Work Mode:** `minor-audit`
**Audit Type:** Re-audit of remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`)
- **Head branch/commit:** `bug/parallel-admission-script-loses-json-reader-1354` (commit `f0f705813b86d3bd6c26858ecb82acd7bc0d4293`)
- **Merge base:** `aec03726953ad71d9e765cb18b09387110dced05`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/`
- **Feature folder used:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
- **Requirements source:** `issue.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`.
- **Scope note:** Full branch diff. `origin/main` is ahead of the merge base and changes none of the four code files of this branch.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md` — criteria 1 to 7

### Acceptance criteria

1. AC-1: The script keeps both JSON functions available after its imports in the global session state, and a comment states the reason for the import order.
2. AC-2: The bundle copy is byte-identical, and the change records whether a generated or Codex counterpart exists.
3. AC-3: A regression test reproduces a fresh script start without a child process or temporary file, fails on the unfixed script, passes on the fixed script, and the failing run is recorded.
4. AC-4: A regression test checks that every command the script names resolves after a fresh start.
5. AC-5: The reason the dot-sourcing tests passed is recorded in the evidence and stated in the new test's description.
6. AC-6: Every other entry script that imports either module is checked for the same loss, and the result is recorded.
7. AC-7: Under `pwsh -File`, `guard-run` exits 0 for an open run's checkpoint and `assess` runs for a prepared item branch without an undefined command; both runs are recorded and change no parallel run state.

---

## Acceptance Criteria Evaluation

Remediation cycle 1 changed no file that a criterion covers. The reviewer confirmed that with `git diff --name-status 061797789..HEAD` and re-checked the results that the final run supplies.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Diff read; cycle-0 reviewer reproduction of both import orders | `git diff` | Script unchanged since that reproduction |
| 2 | AC-2 | PASS | Reviewer hashes are equal; `bundle-and-counterparts.2027-01-01T04-02.md` | `sha256sum` |  |
| 3 | AC-3 | PASS | `fail-before.2027-01-01T04-01.md`, `pass-after.2027-01-01T04-04.md`, final JUnit (passed) | Read evidence and `pester-junit.xml` |  |
| 4 | AC-4 | PASS | Second fresh-start case, passed in the final run | Read test and `pester-junit.xml` |  |
| 5 | AC-5 | PASS | `## Why the existing tests passed` in the fail-before record; test `.DESCRIPTION` | Read |  |
| 6 | AC-6 | PASS | `entry-script-check.2027-01-01T04-04.md`; cycle-0 reviewer search | Read evidence | The record states its limits |
| 7 | AC-7 | PASS | `manual-runs.2027-01-01T04-25.md`: `guard-run` exit 0, `assess` exit 0 on the 1292 branch, checkpoint unchanged | Read evidence | The 1291 branch run exits 1 on that branch's receipt data |

### Remediation finding CI-1

| Item | Status | Evidence |
|---|---|---|
| Failure reproduced before the correction | PASS | `fail-before.2027-01-01T05-06.md`: both `RE-SAMPLE` cases failed with the two files in one shard. |
| Assertion independent of outer-scope variables and not weakened | PASS | One call in total and one call with `$Root -ceq 'given'`. |
| Reproduction passes after the correction | PASS | `pass-after.2027-01-01T05-12.md`: 259 passed, 0 failed, same shard pairing. |
| Full suite result retained | PASS | `final-pester.2027-01-01T05-29.md`: 35876 passed, 0 failed, 97.15% lines. |
| CI shard 3 on the reviewed head | Pending | CI had not completed; no result is claimed. It is not an acceptance criterion of `issue.md`. |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm CI is green at the pull request head before merge.
2. Record the receipt stage `preparation` on the 1291 branch as a separate item or correct it there.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. All seven criteria were already checked.

### Acceptance Criteria Status

- Source: `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md`
- Total AC items: 7
- Checked off (delivered): 7
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 7 | 7 | 0 | Checkbox-backed |
