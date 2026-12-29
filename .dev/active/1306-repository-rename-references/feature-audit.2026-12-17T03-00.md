# Feature Audit - Issue #1306, repository-rename-references

- Timestamp: 2026-12-17T03-00
- Branch: feature/repository-rename-references-1306
- Reviewed head: 694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc (pull request #1311)

## Scope and Baseline

- Base branch: `origin/main` (resolved at `acaac56514669283e105f23f16b1431736a22c2a`), merge-base `069a0eb4e6f0b88b85d57c823c11820ec1449d60`.
- Range: `069a0eb4e6f0b88b85d57c823c11820ec1449d60..694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc`, 56 changed paths.
- Work mode: `minor-audit` (marker `- Work Mode: minor-audit` in `issue.md`). The acceptance-criteria source is the `## Acceptance Criteria` section of `.dev/active/1306-repository-rename-references/issue.md`. `spec.md` and `user-story.md` are not used.
- Baselines: `evidence/baseline/jest-extension.2026-12-11T18-44.md` and `evidence/baseline/pester.2026-12-11T18-57.md`.

## Acceptance Criteria Inventory

1. AC1: `repository.url`, `bugs.url`, and `homepage` in both package manifests name `drmoisan/drm-harness`.
2. AC2: `CI_HARNESS_REPOSITORY` is `drmoisan/drm-harness`, and reference-mode callers render it in `uses:` lines and `harness_repository`.
3. AC3: three `.devcontainer` files, the README `reference` text, and four `execution-environment` skill copies name `drmoisan/drm-harness`; the generation check reports no drift.
4. AC4: the legacy-name scanner reports a `uses:` line naming the old repository and not one naming the current repository.
5. AC5: rule V4 accepts a reference-mode job naming the current or the old repository, and rejects an unrelated one.
6. AC6: the protected old-slug span applies only to `.dev/**`, `extensions/*/test/**`, `tests/**`; the guard reports the old name elsewhere and passes on the repository.
7. AC7: the extension changelog states the change and the destination action.
8. AC8: the extension and Pester suites pass; no release is published and no tag is pushed.

## Acceptance Criteria Evaluation

| AC | Verdict | Evidence |
|---|---|---|
| AC1 | PASS | Diff of `extensions/drm-harness/package.json` and `packages/mcp-server/package.json` changes all three fields in each to `drm-harness` (`git+https` form kept for the npm-published package). `git grep drmoisan/drm-copilot` outside `.dev`, tests, and the rename runbook finds no live reference. |
| AC2 | PASS | `push-down-ci-workflows.ts` sets the constant to `drmoisan/drm-harness`; `push-down-ci-workflows.test.ts` asserts the `uses:` line and `harness_repository: drmoisan/drm-harness`; `push-down-harness.ci-workflows.test.ts` asserts the pushed caller. Jest full run exit 0. |
| AC3 | PASS | Diff shows `.devcontainer/CODESPACES-SETUP.md`, `RECREATE-CODESPACE.md`, `codespaces/devcontainer.json`, the README `reference` line, and all four skill copies changed; the four copies have md5 `2d76137aefc463de58c473ce42021422`; `Invoke-HarnessGeneration.ps1 -Check` printed `harness-generation: no drift` in review. |
| AC4 | PASS | `EXTERNAL_REFERENCE_EXEMPTIONS` and the old-slug entry are removed from `legacy-name-mapping.ts`; `integration-legacy-names.test.ts` asserts the old slug is reported once and the current slug is not; the parity test pins the exemptions to the mapping's unqualified spans. |
| AC5 | PASS | `HARNESS_REPOSITORY_FORMS` holds the constant and `toLegacyName(constant)`; `integration-validate-artifacts.test.ts` has cases for current (pass via helper caller), old (pass), and unrelated (fail). |
| AC6 | PASS | `rename-mapping.json` span carries `paths: [".dev/**", "extensions/*/test/**", "tests/**"]`; Pester cases cover keep and rewrite on and off those paths and a guard finding at `docs/slug.md` only; `Invoke-ProductRenameGuard.ps1` printed `PRODUCT_RENAME_GUARD_PASS ... full=true` in review. |
| AC7 | PASS | `extensions/drm-harness/CHANGELOG.md` `### Changed` gains the "Repository rename" entry stating the new name, the `ci_workflows` effect, the scanner effect, and the destination action (re-run the push-down; edit a hand-edited caller). |
| AC8 | PASS | Local evidence: jest-extension 450 suites and 7375 tests pass, exit 0; Pester confirmation run 34434 pass, 0 fail, exit 0 (the earlier run's single failure is a host `python` PATH condition that also fails at the merge base). `git tag --points-at HEAD` is empty, and the diff touches no release, publish, or version path. CI on the head was incomplete at review time and is recorded as blocking findings PA-B-1 and PA-B-2 in the policy audit, not as an acceptance-criterion failure. |

## Summary

All eight acceptance criteria are met by the code, the tests, and the independent local checks. The review verdict is `HALT_NON_REMEDIABLE` because of two CI findings that no change on this branch can resolve: an npm audit advisory for `semver` that is independent of the diff (external_dependency), and CI still pending on the head (awaiting_ci). After the owner resolves the advisory and CI completes green on the head, the branch is ready for merge with no further code change.

## Acceptance Criteria Check-off

### Acceptance Criteria Status
- Source: `.dev/active/1306-repository-rename-references/issue.md`
- Total AC items: 8
- Checked off (delivered): 8
- Remaining (unchecked): 0
- Items remaining: none

All eight items were already `- [x]` in `issue.md` at the reviewed head and each was independently re-verified above. The review changed no checkbox. The `## Test Conditions to Consider` and `## Next Step` checkboxes are not acceptance criteria for `minor-audit` and were not evaluated.
