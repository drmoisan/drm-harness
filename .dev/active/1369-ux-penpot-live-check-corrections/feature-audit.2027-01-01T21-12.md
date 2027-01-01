# Feature Audit: UX Penpot live-check corrections (Issue #1369)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1369-ux-penpot-live-check-corrections`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `bug/ux-penpot-live-check-corrections-1369`
**Work Mode:** `minor-audit`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (`origin`, commit `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`)
- **Head branch/commit:** `bug/ux-penpot-live-check-corrections-1369` (commit `642a610bf4c7a5b34a7a90936abc80518d0a0b6e`)
- **Merge base:** `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1369-ux-penpot-live-check-corrections/evidence/`
- **Feature folder used:** `.dev/active/1369-ux-penpot-live-check-corrections`
- **Requirements source:** `issue.md`, `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: minor-audit`.
- **Scope note:** Full branch diff, including the Codex hook comment change.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1369-ux-penpot-live-check-corrections/issue.md` — criteria 1 to 8

### Acceptance criteria

1. AC-1: `Compare-UxPenpotReadBack` treats two numeric property values as equal when they differ by no more than a small, named, documented tolerance.
2. AC-2: Tests with 120.0000048 and 119.9999976 for a payload value of 120 return `full` for a property change and for a create.
3. AC-3: A numeric difference above the tolerance is still a difference, with tests on both sides of the limit.
4. AC-4: Strings, booleans, nulls, and a number compared with a string keep the exact comparison, with a test for each.
5. AC-5: The operation id and the journal format do not change.
6. AC-6: The runbook records the observed I1 result for Claude Code and keeps the SVG route.
7. AC-7: The runbook names `penpot.currentUser.sessionId` as the source of `session_id` and states that an empty value is reported as `PENPOT_DISCONNECTED`.
8. AC-8: The bundle copies are byte-identical to the changed files.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | `$script:ReadBackNumberTolerance = 0.001` with comment and help; test `names the tolerance 0.001 and documents it` | Diff read; reviewer probe | Evaluated in double precision; see the code review |
| 2 | AC-2 | PASS | Four cases of `reads <Actual> as 120 for <Kind>` passed in the final run; fail-before recorded all four failing | Read `pester-junit.xml` and evidence |  |
| 3 | AC-3 | PASS | `within the tolerance`, `above the tolerance`, and `exact limit` cases passed | Read `pester-junit.xml` |  |
| 4 | AC-4 | PASS | Four cases of `compares a <Type> exactly` passed | Read test and `pester-junit.xml` | Reviewer probe also keeps `[120]` against `120` different |
| 5 | AC-5 | PASS | The diff does not touch the canonical JSON, operation id, or record writer functions; `UxPenpotJournal.Tests.ps1` is unedited and has 94 tests with 0 failures | `git diff`; read `pester-junit.xml` |  |
| 6 | AC-6 | PASS | Note below the assumption table; runbook token cases passed | Diff read; compared with the live-check record | Codex is stated as not observed |
| 7 | AC-7 | PASS | Bullet in section 3; `UxPenpotObservation.psm1` reports `PENPOT_DISCONNECTED` for an empty `session_id` | Diff read; module search |  |
| 8 | AC-8 | PASS | Reviewer hashes are equal for the module, runbook, and Codex hook pairs | `sha256sum` |  |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 8 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Commit the untracked `evidence/issue-updates/` record with the review artifacts.
2. Confirm that any CI run required for the pull request is green before merge.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. All eight criteria were already checked, and the reviewer verified each one against the evidence above.

### Acceptance Criteria Status

- Source: `.dev/active/1369-ux-penpot-live-check-corrections/issue.md`
- Total AC items: 8
- Checked off (delivered): 8
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 8 | 8 | 0 | Checkbox-backed |
