# Feature Audit: Codex publisher pack mode omits library files (#1375)

**Audit Date:** 2027-01-02
**Feature Folder:** `.dev/active/1375-codex-publisher-core-pack-omits-library-folders`
**Base Branch:** `origin/main`
**Head Branch:** `bug/codex-publisher-core-pack-omits-library-folders-1375`
**Work Mode:** `full-bug`
**Audit Type:** Initial review

---

## Scope and Baseline

- **Base branch:** `origin/main`
- **Head branch/commit:** `bug/codex-publisher-core-pack-omits-library-folders-1375` (commit `4841797a006ae09a2068b41094f543fdd35dfcc6`)
- **Merge base:** `9d5094026173c950e95c466cda154b52f3f3aa17` (also the current `origin/main`)
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`, generated at the reviewed head
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` over the same range
  - Feature evidence: `evidence/**` in the feature folder
- **Feature folder used:** `.dev/active/1375-codex-publisher-core-pack-omits-library-folders`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` states `full-bug`.
- **Scope note:** full branch diff, 41 files, including the edits of `docs/ux-gated-workflow.md` and of the traceability test file (one case removed).

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` (11 criteria, numbered here in order, texts shortened)

### Acceptance criteria

- AC-1: For each Codex pack, including both C# variants, no listed path is missing from the published set.
- AC-2: The published excess over the manifest union is limited to pair destinations.
- AC-3: Recorded runs of the per-pack test fail before and pass after the fix.
- AC-4: A recorded CLI run with `--packs core` publishes every listed path.
- AC-5: An unlisted stored library file is not published in pack mode.
- AC-6: An unpublishable listed path raises `ManifestError` naming every such path, with no write.
- AC-7: The CLI entry point does not return success for such a manifest.
- AC-8: The existing module-pairs test passes unmodified.
- AC-9: The existing full-tree tests pass unmodified, and full-tree mode does not raise the completeness error.
- AC-10: No production file of another publisher changes.
- AC-11: The normal gates pass with coverage thresholds and no regression; integration lanes are evidenced by CI.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | AC-1 | PASS | `pass-after.2027-01-02T18-00.md`; test read | record read | Six cases |
| 2 | AC-2 | PASS | Second assertion of the same test | record read |  |
| 3 | AC-3 | PASS | `fail-before.2027-01-02T17-58.md` and the pass-after record | record read | 13 failed, then 15 passed |
| 4 | AC-4 | PASS | `cli-core-publication.2027-01-02T18-05.md` | record read | Exit 0; 50 of 50 library files |
| 5 | AC-5 | PASS | `test_unlisted_library_file_is_not_published_in_pack_mode` | test read; record read |  |
| 6 | AC-6 | PASS | Unpublishable-path, sorted-order, and legacy-source tests | test read; record read | Files and directories compared |
| 7 | AC-7 | PASS | `test_main_propagates_manifest_error_for_missing_path` | test read; record read |  |
| 8 | AC-8 | PASS | `phase-gate.P2.2027-01-02T18-01.md` | `git diff --stat` | The test file is not in the diff |
| 9 | AC-9 | PASS | Phase gate record and `test_full_tree_mode_ignores_unpublishable_manifest_path` | test read |  |
| 10 | AC-10 | PASS | Branch diff | `git diff --stat` | Only the Codex publisher modules change |
| 11 | AC-11 | PASS | Local gates; CI run 53340896582 on the reviewed head: 33 passed, 6 skipped, 0 failed | `gh pr checks 1394` | CI-dependent; the box is left for the item run to check at S9 |

### Requirement test inventory

The main plan has 16 rows and the correction plan has 3. For each row, the named test exists and asserts the requirement, or the `NO-TEST:` reason holds.

---

## Summary

**Overall Feature Readiness:** all 11 criteria are met on the reviewed head.

**Criteria summary:**
- **PASS:** 11 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Limits of the evidence:** The CI result applies to the reviewed head; the final pushed head needs its own run. Item 1382 edits an adjacent bullet of the same documentation section on another branch, so a text conflict is possible for whichever merges second.

**Recommended follow-up verification steps:**

1. Pass the CI gate on the final pull request head, then check off AC-11.
2. Open the follow-up issue that the spec names for the Python Claude publisher.

---

## Acceptance Criteria Check-off

AC-1 to AC-10 were already checked, and this review agrees with each. AC-11 passed on the reviewed head and stays unchecked, because the item run owns the check-off of a CI-dependent criterion at S9. This review changed no box and no criterion text.

### Acceptance Criteria Status

- Source: `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/spec.md`
- Total AC items: 11
- Checked off (delivered): 10
- Remaining (unchecked): 1
- Items remaining: The repository's normal gates pass: format, lint, type check, and tests with coverage thresholds met and no regression on changed lines; integration lanes are evidenced by CI.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 11 | 10 | 1 | AC-11 passed; check-off at S9 |
