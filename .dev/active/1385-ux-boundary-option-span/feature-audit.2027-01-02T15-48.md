# Feature Audit: UX boundary option span (Issue #1385)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1385-ux-boundary-option-span`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-boundary-option-span-1385`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance review

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `3b19e131cdf37286d28b017483b6023838aff5cf`)
- **Head branch/commit:** `bug/ux-boundary-option-span-1385` (commit `407c81284600eb4a54760160598e4a6413caf0e2`)
- **Merge base:** `3b19e131cdf37286d28b017483b6023838aff5cf`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1385-ux-boundary-option-span/evidence/`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `full-bug`, so `spec.md` is the only criteria source.
- **Scope note:** Full branch diff.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1385-ux-boundary-option-span/spec.md` — 9 criteria

### Acceptance criteria

The texts are shortened. The identifier gives the full text at the reviewed head.

1. AC-1: The reader files are split before logic is added, with four equal copies, loads, lists, and an unchanged line bound; the split alone changes no result.
2. AC-2: A `cp`, `mv`, or `sed` command with a span in an option name is refused with a governed path during a run, and with a receipt-store path in every state, on both runtimes.
3. AC-3: Over generated texts no refusal and no store path of the reader before #1381 is lost, with no excepted class.
4. AC-4: Ordinary commands stay admitted.
5. AC-5: The file-tool rule recognizes an approval path and the run-state file without regard to letter case and trailing dots.
6. AC-6: The handoff writer refuses a list with an empty list or object, with its named line and exit code, and writes nothing.
7. AC-7: F8 is corrected, or recorded as a follow-up.
8. AC-8: The user guide and the specification of #1330 state the present facts; no criterion is changed.
9. AC-9: CI failures of pull request #1384 are corrected, or their outside cause is recorded.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Split commit `11ef08c16`; `split-no-change.2027-01-02T13-13.md`; equal hashes of the four copies of each file; 258, 338, 369, and 454 lines | `git show --stat`; `sha256sum`; read `pester-junit.xml` | The bound of 500 is unchanged |
| 2 | AC-2 | PASS | Counted positions and decision rows; both forms of the issue refused at the head and not at the merge base | Read `pester-junit.xml`; curated probe | Read with #1386: refused until all four gates are approved. F5 (`sed` outside the plain forms) is out of scope by the specification |
| 3 | AC-3 | PASS | `reader-comparison.2027-01-02T15-16.md`: seed 1385, 15000 texts, 0 lost; reviewer comparison with another generator: seed 99173, 4000 texts, 0 lost, control 517 | In-memory probe of three exported readers | R1 and R2 of the code review do not affect the criterion |
| 4 | AC-4 | PASS | Admitted rows on both runtimes; 14 ordinary texts of the reviewer without output in any state | Read `pester-junit.xml`; curated probe |  |
| 5 | AC-5 | PASS | 16 spellings in POSIX and Windows form for three agents; fail-before record | Read `pester-junit.xml`; reading |  |
| 6 | AC-6 | PASS | Three command rows with exit code 1, the named line, and zero writes; 6000 generated inputs without an exception | Read `pester-junit.xml`; in-memory fuzz | 612 of these inputs end with an exception at the merge base |
| 7 | AC-7 | PASS | Corrected in `Get-UxWriteBoundaryCommandBlindTarget`; sibling decision rows on both runtimes | Read `pester-junit.xml`; probe |  |
| 8 | AC-8 | PASS | Penpot bullet; seven changed lines in the specification of #1330, none in its criteria | `git diff`; search for the former status texts |  |
| 9 | AC-9 | PASS | `stage-b-inputs.2027-01-02T12-46.md`; the reviewer read 36 passed and 6 skipped checks at `3b19e131c` | `gh pr checks 1384` | That run does not hold this change |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 9 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

None.

**Recommended follow-up verification steps:**

1. Evaluate CI with the Windows jobs on pull request #1384 after the merge of this branch.
2. Add a note on the refused first run of the comparison generator to the evidence (R2).

---

## Acceptance Criteria Check-off

Each of the 9 criteria is checked in `spec.md` at the reviewed head. This review confirms each mark and changed no checkbox.

### Acceptance Criteria Status

- Source: `.dev/active/1385-ux-boundary-option-span/spec.md`
- Total AC items: 9
- Checked off (delivered): 9
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 9 | 9 | 0 | Checkbox-backed; no new check-off in this review |
