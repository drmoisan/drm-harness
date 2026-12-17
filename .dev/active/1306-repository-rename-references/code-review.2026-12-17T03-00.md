# Code Review - Issue #1306, repository-rename-references

- Timestamp: 2026-12-17T03-00
- Branch: feature/repository-rename-references-1306
- Reviewed head: 694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc (base origin/main, merge-base 069a0eb4e6f0b88b85d57c823c11820ec1449d60)

## Executive Summary

The production change is small and correct: `CI_HARNESS_REPOSITORY` becomes `drmoisan/drm-harness`; `EXTERNAL_REFERENCE_EXEMPTIONS` and the old-slug entry of `FROZEN_IDENTIFIER_EXEMPTIONS` are removed, so the scanner reports a `uses:` line naming the old repository; `HARNESS_REPOSITORY_FORMS` derives the old form with `toLegacyName(CI_HARNESS_REPOSITORY)` instead of a second literal; and the `rename-mapping.json` span for the old slug gains `paths` limited to `.dev/**`, `extensions/*/test/**`, and `tests/**`. The tests assert each behavior (report old, do not report current, V4 accept current and old and reject unrelated, caller rendering, guard and rewrite on and off the limited paths), and the Pester spec table and the Jest parity test follow the mapping file. No suppression, dependency, or logic beyond the named locations changed. Typed-Python review is not applicable (no Python file changed). No file reaches 500 lines.

The code has no defect. The two blocking items are CI state on the head, recorded in the policy audit (PA-B-1 external npm advisory outside the diff; PA-B-2 CI pending) and repeated below so that the findings table is complete.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.github/workflows` (npm-audit jobs; no file in the diff) | CI checks `npm-audit / npm audit (.)`, `npm-audit / npm audit (extensions/drm-harness)`, `NPM Audit Gate` | The checks fail with `NPM_AUDIT_UNEXCEPTED_ADVISORY` for `GHSA-rfgr-cjwv-66j6` (`semver`, moderate). The diff changes no dependency or lockfile. | Owner decision: add a time-bounded exception to `config/npm-audit-exceptions.json` or update `semver` on a separate item, then re-run the checks. | The failure is independent of the diff and cannot be fixed inside this feature without widening its scope. | `gh api repos/drmoisan/drm-harness/actions/jobs/154004663422/logs`; policy audit PA-B-1 |
| Blocking | CI on head `694901c6b` | 24 checks pending at review time | CI had not completed, so the required checks (`poshqc`, `quality-checks7`, `root-typescript-tests`, `build-check`, `drm-harness-extension-tests`) have no result. | Wait for CI, then re-evaluate. | Local evidence is complete, but the CI result on the head is part of the go/no-go. | `gh pr checks 1311`; policy audit PA-B-2 |
| Nit | `extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts` | `HARNESS_REPOSITORY_FORMS` doc comment, lines 44-48 | The comment cites "issue #1253, spec B12" and "D3", history that no longer explains the current forms. | Optional: state that the old form is accepted so a pushed caller that still names it passes V4 and is reported by the legacy-name scanner. | The code is correct; the comment already says the scanner reports the old name. | File lines 44-54 |
| Nit | `tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1` | `'tests/scripts/dev_tools/slug.py'` fixture, line 136 | The fixture path moves under `tests/` so the limited span still protects it; the test name no longer says why. | None required; the span-15 comment in `ProductRename.SpecTables.ps1` states the reason. | Maintains the assertion with the narrower span. | Diff hunk at lines 133-142 |
| Nit | Evidence: `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` | Cross-host control paragraph | A temporary detached worktree stays registered under SCRATCH because the hook denied removal. | The orchestrator removes the registration; no repository file is affected. | Housekeeping only. | Same artifact |

## File Size Advisory

No covered file in the diff reaches 700 lines (largest: `push-down-ci-workflows.ts` 406, `ProductRename.Mapping.Tests.ps1` 455, `push-down-harness.ci-workflows.test.ts` 395). `config/file-size-baseline.json` is unchanged. No Warning row applies.

## Review Notes

- Typed Python: not applicable.
- Tone: neutral, no hyperbole in the changelog entry or comments.
- The changelog line sits under `### Changed` of `## [Unreleased]` and states the change and the destination action (re-run the push-down; edit an edited caller by hand).
- Mirror parity: the four `execution-environment` skill copies hash identically (`2d76137aefc463de58c473ce42021422`) and the generator check reports no drift.
