# Code Review: repository-rename-references (#1306)

**Review Date:** 2026-12-29
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1306-repository-rename-references`
**Base Branch:** `origin/main` (merge-base 93904505d)
**Head Branch:** `feature/repository-rename-references-1306` (433a94363)
**Review Type:** Re-review of a new head (after the merge of origin/main)

---

## Executive Summary

**What changed:** `CI_HARNESS_REPOSITORY` becomes `drmoisan/drm-harness`. `EXTERNAL_REFERENCE_EXEMPTIONS` and the old-name entry of `FROZEN_IDENTIFIER_EXEMPTIONS` are removed, so the scanner reports a destination file that names the old repository. `HARNESS_REPOSITORY_FORMS` derives the old form with `toLegacyName`. Span 15 of `rename-mapping.json` is limited to `.dev/**`, `extensions/*/test/**`, and `tests/**`. Manifests, devcontainer files, the README, the changelog, four skill copies, and tests follow. The diff was read in full outside `.dev/`.

**Top 3 risks:**
1. CI on this head had not finished at review time.
2. The full local suites ran before the merge of origin/main and on an older Node version.
3. GitHub does not forward `uses:` references, so a destination with an edited caller must change it by hand; the changelog states this.

**PR readiness recommendation:** **Go** for review purposes, subject to the S9 CI green gate.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Nit | `extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts` | doc comment of `HARNESS_REPOSITORY_FORMS` | The comment cites "issue #1253, spec B12" and "D3", history that does not explain the current forms. | Optional: remove the citations in a later edit. | The code and the rest of the comment are correct. | File inspection |
| Info | `docs/drm-harness-rename-runbook.md` | line 224 | The runbook step still names `EXTERNAL_REFERENCE_EXEMPTIONS`, which this branch removes. | Optional: mark the step complete when the runbook is next edited. | The file is a procedure record and no code reads the text. | `git grep` |
| Info | `tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1` | fixture `tests/scripts/dev_tools/slug.py` | The fixture moved under `tests/` so that the limited span still protects it. | None. | The assertion is preserved; the span comment in `ProductRename.SpecTables.ps1` states the reason. | Diff |

No Blocker or Major findings. No covered file in the diff reaches 700 logical lines (largest 455), so no Warning row applies.

---

## Implementation Audit

### TypeScript implementation audit

#### What changed well

- One literal for the repository name; the old form is derived from it.
- The scanner change removes a special case and adds none.

#### Type safety and maintainability

- No suppression, `any`, or new public API. One exported constant is removed and has no remaining code consumer.
- Rule V4 keeps accepting the old name by design; the legacy-name scanner reports such a caller.

#### Error handling and logging

- Unchanged.

### PowerShell implementation audit

#### What changed well

- The span limit is data only; the existing `paths` support of the mapping module carries it.

#### API and safety notes

- No production script or module changed. Analyzer findings: 0.

#### Error handling and logging

- Unchanged.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` — full run, exit 0.
- `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` — full run, exit 0.
- Selection re-run on head 433a94363 — 160 tests pass.
- Guard and generation checks on head 433a94363 — exit 0.

### Quality assessment prompts

- **Determinism:** no clock, random, or network dependency added.
- **Isolation:** each case targets one behavior.
- **Speed:** the Jest selection ran in under one second.
- **Diagnostics:** exact-value assertions, with paths in case titles.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | None added. |
| Input validation at boundaries | PASS | V4 still rejects an unrelated repository. |
| Error handling remains explicit | PASS | Unchanged. |
| Configuration and path handling is safe | PASS | Span `paths` use forward-slash globs; guard passes. |

---

## Research Log

No external research was required.

---

## Verdict

The change is small, matches its stated behavior, and is covered by tests. It is ready for normal pull request flow once the required CI checks on the head succeed.
