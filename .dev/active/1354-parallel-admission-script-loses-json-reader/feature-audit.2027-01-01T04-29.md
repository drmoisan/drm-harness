# Feature Audit: Parallel admission script loses its JSON reader (Issue #1354)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
**Base Branch:** `main`
**Head Branch:** `bug/parallel-admission-script-loses-json-reader-1354`
**Work Mode:** `minor-audit`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `dfceb57c3e0ec67f3787d83435e2a7040e607f7a`)
- **Head branch/commit:** `bug/parallel-admission-script-loses-json-reader-1354` (commit `9b9861cbfdebda61d0de1bb8e5b5d1a8112a9ffa`)
- **Merge base:** `aec03726953ad71d9e765cb18b09387110dced05`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/`
- **Feature folder used:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
- **Requirements source:** `issue.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`.
- **Scope note:** Full branch diff. The PR context artifacts name the reviewed head.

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

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Diff read; the reviewer reproduced both import orders in a new process (old order: function absent; new order: present) | `pwsh -NoProfile` import-order probe | Comment present above the moved import |
| 2 | AC-2 | PASS | Reviewer hashes are equal; `bundle-and-counterparts.2027-01-01T04-02.md` | `Get-FileHash` |  |
| 3 | AC-3 | PASS | `fail-before.2027-01-01T04-01.md` (2 failed), `pass-after.2027-01-01T04-04.md`, final JUnit (2 passed); test uses an in-process runspace | Read evidence and `pester-junit.xml` |  |
| 4 | AC-4 | PASS | Second case of the new file; the failing run lists the two lost functions | Read test source and fail-before |  |
| 5 | AC-5 | PASS | `## Why the existing tests passed` in fail-before, with a two-way measurement; test `.DESCRIPTION` | Read |  |
| 6 | AC-6 | PASS | Reviewer search: only the entry script and `ParallelSchedulingInput.psm1` import these modules outside tests; `entry-script-check.2027-01-01T04-04.md` | `git grep` | No other entry script imports either module; the record states its limits |
| 7 | AC-7 | PASS | `manual-runs.2027-01-01T04-25.md`: `guard-run` exit 0, `assess` on the 1292 branch exit 0, no undefined command, checkpoint hash and status unchanged | Read evidence | The `assess` run on the 1291 branch exits 1 on that branch's receipt data, after parsing it |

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

No source-file checkbox was changed by this review. All seven criteria were already checked, and the reviewer verified each one against the evidence above.

### Acceptance Criteria Status

- Source: `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md`
- Total AC items: 7
- Checked off (delivered): 7
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 7 | 7 | 0 | Checkbox-backed |
