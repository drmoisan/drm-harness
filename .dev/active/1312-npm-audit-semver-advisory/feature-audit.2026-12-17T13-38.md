# Feature Audit: npm audit semver advisory (#1312)

**Audit Date:** 2026-12-17
**Feature Folder:** `.dev/active/1312-npm-audit-semver-advisory`
**Base Branch:** `main`
**Head Branch:** `bug/npm-audit-semver-advisory-1312`
**Work Mode:** `minor-audit`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (merge base `acaac5651`)
- **Head branch/commit:** `bug/npm-audit-semver-advisory-1312` (`d0dc18aab9d8413f63ea9aa3263e6ad371df9725`)
- **Merge base:** `acaac5651`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1312-npm-audit-semver-advisory/evidence/**`
- **Feature folder used:** `.dev/active/1312-npm-audit-semver-advisory`
- **Requirements source:** `issue.md`
- **Work mode resolution note:** `- Work Mode: minor-audit` is explicit in `issue.md`; `## Acceptance Criteria` exists.
- **Scope note:** Full branch diff against the merge base. The npm commands were not re-run by the reviewer; gate results come from recorded evidence, and lockfile contents were parsed directly.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1312-npm-audit-semver-advisory/issue.md` — only source

### Acceptance criteria

1. Every `semver` entry in `package-lock.json` and `extensions/drm-harness/package-lock.json` is at 6.3.2 or later in major 6, or 7.8.6 or later in major 7, and no other package entry changes.
2. `config/npm-audit-exceptions.json` keeps `version` 1 and has an empty `exceptions` array.
3. `NAG-EXC-COMMITTED-FILE` asserts that the committed file is valid and has zero entries, and the npm audit gate Pester files pass.
4. `npm ci` succeeds from both changed lockfiles, and the gate script exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server`.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | semver at patched versions, no other entry changes | PASS | Root: 6.3.2, 6.3.2, 7.8.6. Extension: 7.8.6 x5, 6.3.2. Non-version/resolved/integrity changed lines: none | `python3` parse of `packages` keys ending `node_modules/semver`; `git diff acaac5651..HEAD -- <lockfiles>` filtered | Reviewer-run |
| 2 | Exception file version 1, empty array | PASS | Diff of `config/npm-audit-exceptions.json` | `git diff acaac5651..HEAD -- config/npm-audit-exceptions.json` | Reviewer-run |
| 3 | Test asserts valid, zero entries; Pester passes | PASS | Test diff; `pester-final.2026-12-17T18-36.md`: 34447 tests, 0 failed | `git diff` of the test file | Pester result from recorded evidence |
| 4 | `npm ci` succeeds, gate exits 0 for three manifests | PASS | `gate-root`, `gate-extension`, `gate-mcp-server` evidence, each EXIT_CODE 0 at 2026-12-17T18-27 | none re-run | Recorded evidence; consistent with the lockfile contents verified in row 1; CI on the PR is the independent confirmation |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 4 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm the `NPM Audit Gate` jobs for all three manifests are green on the final PR head.

---

## Acceptance Criteria Check-off

All four criteria are already checked in `issue.md` and evaluate PASS; no change to the source file was made.

### AC Status Summary

- Source: `.dev/active/1312-npm-audit-semver-advisory/issue.md`
- Total AC items: 4
- Checked off (delivered): 4
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 4 | 4 | 0 | Checkbox-backed |
