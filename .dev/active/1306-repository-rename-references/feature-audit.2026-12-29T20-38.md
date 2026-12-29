# Feature Audit: repository-rename-references (#1306)

**Audit Date:** 2026-12-29
**Feature Folder:** `.dev/active/1306-repository-rename-references`
**Base Branch:** `origin/main`
**Head Branch:** `feature/repository-rename-references-1306`
**Work Mode:** `minor-audit`
**Audit Type:** Acceptance review of a new head

---

## Scope and Baseline

- **Base branch:** `origin/main` (93904505debb496b17db15b26256e2241e5b3de1)
- **Head commit:** 433a9436386c566b7637421b8524018f75e4a7b3
- **Merge base:** 93904505debb496b17db15b26256e2241e5b3de1
- **Evidence sources:** `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt`, the git diff, `evidence/**`, and local checks run in this review
- **Requirements source:** `issue.md` `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` states `- Work Mode: minor-audit`.
- **Scope note:** full branch diff against the base.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1306-repository-rename-references/issue.md` — only source

### Acceptance criteria

1. `repository.url`, `bugs.url`, and `homepage` in `extensions/drm-harness/package.json` and `packages/mcp-server/package.json` name `drmoisan/drm-harness`.
2. `CI_HARNESS_REPOSITORY` is `drmoisan/drm-harness`, and reference-mode callers render it in `uses:` lines and in the `harness_repository` input.
3. The three `.devcontainer` files, the push-down `reference` mode text in the extension README, and the four copies of the `execution-environment` skill name `drmoisan/drm-harness`, and the harness generation check reports no drift.
4. The legacy-name scanner reports a `uses:` line that names the old repository and does not report one that names the current repository.
5. Validate rule V4 accepts a reference-mode job that names the repository by its current or its old name, and rejects an unrelated repository.
6. The protected span of the old repository name in `scripts/product-rename/rename-mapping.json` applies only to `.dev/**`, `extensions/*/test/**`, and `tests/**`, the guard reports the old name elsewhere, and the guard passes on the repository.
7. The extension changelog states the change and the destination action.
8. The extension and Pester suites pass, and no release is published and no tag is pushed.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Manifest URLs | PASS | Both diffs change the three fields. | `git diff 93904505d..HEAD -- '*package.json'` | |
| 2 | Caller rendering | PASS | Constant changed; rendering tests assert `uses:` and `harness_repository`. | Jest selection, 160 pass | |
| 3 | Text surfaces and mirrors | PASS | Diff; four skill copies share one md5; no drift. | `md5sum`; `Invoke-HarnessGeneration.ps1 -Check` | |
| 4 | Scanner | PASS | Report and non-report cases in `integration-legacy-names.test.ts`. | Jest selection | |
| 5 | Rule V4 | PASS | Current, old, and unrelated cases in `integration-validate-artifacts.test.ts`. | Jest selection | |
| 6 | Protected span and guard | PASS | Mapping diff; guard finding case and limited-path cases; guard exits 0. | `Invoke-ProductRenameGuard.ps1`; `pester-confirmation.2026-12-17T02-55.md` | |
| 7 | Changelog | PASS | Entry under `### Changed` states the rename and the destination action. | `git diff -- extensions/drm-harness/CHANGELOG.md` | |
| 8 | Suites pass; no release or tag | PASS | Full Jest and Pester runs exit 0; no tag at a branch commit; `gh release list` returned no rows. | `evidence/qa-gates/`; `git ls-remote --tags origin` | Full runs predate the main merge, which changes no file of this branch. The clean Pester run used a process-local `python` link. CI results on this head were pending. |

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

1. Evaluate the CI green gate on the final pull request head at S9.

---

## Acceptance Criteria Check-off

All eight items were already checked in `issue.md`; each was re-evaluated as PASS. No source file was changed by this review.

### AC Status Summary

- Source: `.dev/active/1306-repository-rename-references/issue.md`
- Total AC items: 8
- Checked off (delivered): 8
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `issue.md` | 8 | 8 | 0 | Checkbox-backed |
