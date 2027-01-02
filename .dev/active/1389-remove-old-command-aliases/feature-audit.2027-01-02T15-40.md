# Feature Audit: Remove old command aliases (#1389)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1389-remove-old-command-aliases`
**Base Branch:** `origin/main`
**Head Branch:** `feature/remove-old-command-aliases-1389`
**Work Mode:** `full-feature`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `feature/remove-old-command-aliases-1389` (commit `5f4eab83a67e6f16b4fc43e6318791c0c4d636db`)
- **Merge base:** `0a82ff97b439391dd4c2aa725b8866e88d01c9db` (also the current `origin/main`)
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
  - Checks of this review: a Jest selection, the rename guard, and text searches
- **Feature folder used:** `.dev/active/1389-remove-old-command-aliases`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `full-feature`.
- **Scope note:** full branch diff, 41 files.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (10 criteria)
- `user-story.md` (5 criteria)

The sources have no numbers. S1 to S10 and U1 to U5 follow their order, and the texts are shortened here.

### Acceptance criteria

- S1: The registered-id test passes in both cases: no old id, and the registered ids equal the manifest ids.
- S2: The same test fails on the code before the removal when the previous extension is absent, and this is recorded.
- S3: The alias file, its test, coverage entry, wiring, and three exports are gone, and no comment in `src/` describes aliases.
- S4: The settings migration tests pass: one copy per scope, no overwrite. The marker value is unchanged.
- S5: The plan lists every remaining file with the old name and its reason; any other use has the new name.
- S6: A unit test shows that the push-down check reports an old command id with the new name.
- S7: The README section states the removal, the update steps, and both examples; its test checks the version and both ids.
- S8: The changelog has the breaking-change entry, the entry for #1249 is corrected, and the version is unchanged.
- S9: The rename guard passes and `rename-mapping.json` is unchanged.
- S10: Format, lint, type check, and unit tests with coverage thresholds pass in one clean run.
- U1: No old command id is registered, the alias code is removed, and a test guards against its return.
- U2: The settings migration copies once per scope and does not overwrite.
- U3: Every remaining old name is listed with its reason; any other use is changed.
- U4: The push-down check still reports the old name with the new one.
- U5: The changelog states the breaking change, and the README tells users how to update, with an old and a new example.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | S1 | PASS | Both cases pass in the run of this review | Jest selection, 102 passed |  |
| 2 | S2 | PASS | `registered-command-ids-fail-before.2027-01-02T15-27.md`: 40 old ids found | record read | The base code registers aliases only in the absent case, which agrees with the record |
| 3 | S3 | PASS | Searches for the exports, the file name, and "alias" in the changed source files: 0 matches | `git grep` | The other matches in `src/` are MCP key aliases and one type alias |
| 4 | S4 | PASS | `US-AC-1`, `US-AC-2`, `US-AC-3`, `US-AC-5`, and `AC-25` pass; both migration files are unchanged | Jest selection; `git diff` |  |
| 5 | S5 | PASS | 12 files, equal to the list in the plan; each reason holds | `git grep -lI drmCopilotExtension -- ':!.dev'` |  |
| 6 | S6 | PASS | `reports an old command id with the new command prefix token` passes | Jest selection |  |
| 7 | S7 | PASS | Section and seven tests read; all pass | Jest selection |  |
| 8 | S8 | PASS | Both entries for #1249 and the new entry read; no `[3.0.0]` heading; version 2.0.6 | diff read | The tags confirm the release numbers 2.0.5 and 2.0.6 |
| 9 | S9 | PASS | Guard exit 0; no diff of the mapping | guard run again; `git diff` |  |
| 10 | S10 | PASS | `final-static-typescript` and `final-jest-extension` artifacts; raw coverage report read | record read | 97.76% lines, 95.34% branches |
| 11 | U1 | PASS | As S1, S2, and S3 | as above |  |
| 12 | U2 | PASS | As S4 | as above |  |
| 13 | U3 | PASS | As S5 | as above |  |
| 14 | U4 | PASS | As S6 | as above |  |
| 15 | U5 | PASS | As S7 and S8 | as above |  |

### Requirement test inventory

The plan has 16 rows. For each row, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds.

---

## Summary

**Overall Feature Readiness:** all 15 criteria are met.

**Criteria summary:**
- **PASS:** 15 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Limits of the evidence:** CI has not run on the branch. The behavior was tested with a mocked VS Code host, not in a running editor.

**Recommended follow-up verification steps:**

1. Open the pull request and wait for the CI gate before the merge.
2. Use 3.0.0 as the number of the next release.

---

## Acceptance Criteria Check-off

All boxes were already checked. This review verified each criterion and keeps all boxes checked. It changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1389-remove-old-command-aliases/spec.md` and `.dev/active/1389-remove-old-command-aliases/user-story.md`
- Total AC items: 15
- Checked off (delivered): 15
- Remaining (unchecked): 0
- Items remaining: none

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 10 | 10 | 0 | Every check-off was verified |
| `user-story.md` | 5 | 5 | 0 | Every check-off was verified |
