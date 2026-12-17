# Policy Audit (minor-audit) - Issue #1306, repository-rename-references

- Timestamp: 2026-12-17T03-00
- Branch: feature/repository-rename-references-1306
- Reviewed head: 694901c6b36e97cd3eaf2be1d7dc8e7666a6a7bc (pull request #1311)
- Base: origin/main, merge-base 069a0eb4e6f0b88b85d57c823c11820ec1449d60
- Work mode: minor-audit (AC source: `issue.md` `## Acceptance Criteria`, 8 items)
- Policies applied: CLAUDE.md, `.claude/rules/general-code-change.md`, `general-unit-test.md`, `quality-tiers.md`, `tonality.md`, and the TypeScript, PowerShell, and Python-free scope that the diff selects.

## Executive Summary

The branch replaces the old repository name `drmoisan/drm-copilot` with `drmoisan/drm-harness` in live files, removes the scanner exemption for the old name, limits the protected span of the old name in `rename-mapping.json` to records and test fixtures, and updates the tests and the changelog. The diff holds 56 changed paths: 14 TypeScript and PowerShell test and source files, 2 package manifests, 1 mapping file, 4 mirrored skill copies, 3 devcontainer files, 2 extension documents, and the feature folder. All eight acceptance criteria are verified from the source and from independent local checks (see the feature audit).

Local verification is clean: the product-rename guard exits 0, the harness generation check reports no drift, and the Jest and Pester final runs pass with coverage at or above the governing thresholds. One CI check family fails on the head: the three npm audit jobs fail with `NPM_AUDIT_UNEXCEPTED_ADVISORY` for `GHSA-rfgr-cjwv-66j6` (package `semver`, moderate). This branch changes no dependency, lockfile, or audit configuration, so the cause is outside the diff. The remaining CI checks were pending when the review ran (24 pending, 9 pass, 6 skipping). The review records two blocking findings (PA-B-1, PA-B-2) in `## 8. Gaps and Exceptions`.

Verdict: HALT_NON_REMEDIABLE (no autonomous finding; one external_dependency finding and one awaiting_ci finding).

## Rejected Scope Narrowing

None. The caller prompt did not narrow the audit to a plan, task, phase, file subset, or language. The audit covers the full branch diff against origin/main.

## Evidence Location Compliance

`git diff --name-only 069a0eb4e..HEAD` lists no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence lives under `.dev/active/1306-repository-rename-references/evidence/{baseline,other,qa-gates}/`. `PYTHONPATH=. python3 scripts/dev_tools/validate_evidence_locations.py --root .` exited 0 with no output. No `EVIDENCE_LOCATION_OVERRIDE_REJECTED` condition arose. Verdict: PASS.

## 1. General Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Test location mirrors production | PASS | Jest tests stay under `extensions/drm-harness/test/**`; Pester tests stay under `tests/scripts/product-rename/`; no test file was added or moved. |
| No temporary files in tests | PASS | The changed tests use in-memory fixtures (`Get-GuardWorld`, `Get-TestWorld`, `IntegrationReadFileSystem`). |
| Determinism | PASS | No clock, RNG, sleep, or network use was added. |
| Scenario completeness | PASS | Scanner: report and no-report cases. V4: accept current, accept old, reject unrelated. Guard: old slug reported outside records and fixtures, protected inside them. Rewrite: old slug kept in `.dev/**`, `extensions/*/test/**`, `tests/**`, rewritten in `packages/`, `extensions/*/src`, `.github/`. |
| No production coverage exclusion | PASS | The diff changes no `exclude`, `omit`, `coveragePathIgnorePatterns`, kcov, or settings-file coverage path. `vendored-coverage-exemptions.json` is absent and `.push-down-manifest.json` is unchanged. |

### 1.1 Coverage Requirements

Governing thresholds: the root `CLAUDE.md` states no coverage threshold, so the defaults govern (line >= 85%, branch >= 75% for branch-capable languages; PowerShell has no branch metric).

| Language | Changed files | Verdict | Evidence |
|---|---|---|---|
| TypeScript | 3 source, 7 test | PASS | `extensions/drm-harness/coverage/coverage-summary.json` (re-read in review): repo-wide lines 97.73%, branches 95.26%. Modified source files: `legacy-name-mapping.ts` 100 / 94.11, `push-down-ci-workflows.ts` 100 / 97.46, `integration-validate-artifacts.ts` 100 / 93.24; each equals the Phase 0 baseline (no regression on changed lines). No new TypeScript file. |
| PowerShell | 4 test files, 0 production script | PASS | `artifacts/pester/powershell-coverage.xml` (confirmation run, `pester-confirmation.2026-12-17T02-55.md`): repo-wide lines 97.06% (52012 covered, 1574 missed, read in review). `scripts/product-rename` per-file lines equal the baseline (96.82, 98.44, 100, 99.22, 100). No branch metric exists for Pester. |
| Python | 0 | not applicable | No `.py` file changed. |
| C# | 0 | not applicable | No `.cs` file changed. |

### 1.2 Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `evidence/baseline/jest-extension.2026-12-11T18-44.md` (97.73% lines, 95.25% branches)
- TypeScript post-change coverage artifact: `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` and `extensions/drm-harness/coverage/coverage-summary.json` (97.73% lines, 95.26% branches)
- PowerShell baseline coverage artifact: `evidence/baseline/pester.2026-12-11T18-57.md` (97.06% lines)
- PowerShell post-change coverage artifact: `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` and `artifacts/pester/powershell-coverage.xml` (97.06% lines)
- Per-language comparison summary: see `### 1.2.1 Per-Language Coverage Comparison`

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.73% lines, 95.25% branches. Post-change: 97.73% lines, 95.26% branches. Change: no drop; modified files unchanged at 100% lines. New/changed-code coverage: 100% lines on the three modified source files. Disposition: PASS. Evidence: `evidence/baseline/jest-extension.2026-12-11T18-44.md`, `evidence/qa-gates/jest-extension.2026-12-17T02-36.md`.
- PowerShell: Baseline: 97.06% lines (52011/53586). Post-change: 97.06% lines (52012/53586). Change: no drop; one line more covered, explained in the deviation record. New/changed-code coverage: 96.82% to 100% lines on the five `scripts/product-rename` modules, equal to baseline. Disposition: PASS. Evidence: `evidence/baseline/pester.2026-12-11T18-57.md`, `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md`.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| TypeScript | 10 | 7375 Jest tests | 7375 pass, 0 fail, 1 skip (host Unicode data) | 97.73% lines, 95.25% branches | 97.73% lines, 95.26% branches | 100% lines on 3 modified source files |
| PowerShell | 4 test files | 34452 Pester tests | 34434 pass, 0 fail, 18 skip (host conditions) | 97.06% lines | 97.06% lines | 96.82% to 100% lines on the five `scripts/product-rename` modules exercised by the changed tests (equal to baseline) |
| Python | 0 | N/A | N/A | N/A | N/A | N/A |
| C# | 0 | N/A | N/A | N/A | N/A | N/A |

## 2. General Code Change Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| File size | PASS | Logical line counts of every changed covered file: largest `push-down-harness.ci-workflows.test.ts` 395, `push-down-ci-workflows.ts` 406, `ProductRename.Mapping.Tests.ps1` 455. No file reaches 500. `config/file-size-baseline.json` is unchanged. |
| Simplicity and separation | PASS | The change removes one exported constant and one array element, adds one import, and edits one literal. |
| Public API | PASS | `EXTERNAL_REFERENCE_EXEMPTIONS` is removed. `git grep` finds the symbol only in prior-feature records under `.dev/` (historical documents). No in-repo code consumer remains. |
| Error handling and I/O | PASS | No change. |
| Process-reduction ledger | PASS | `.dev/engineering/process-reductions/` exists; the branch reduces no evidence, plan task, gate, or review step. |
| Acceptance-criteria tracking | PASS | `## Acceptance Criteria` in `issue.md`, 8 of 8 checked by the executor; each re-verified in the feature audit. |
| Tier classification | PASS | `quality-tiers.yml` exists on the base branch; the branch adds no project. |
| Modified workflow needs green run | not applicable | The diff modifies no `.github/workflows/**`, `.github/actions/**`, or `scripts/benchmarks/**` path. |
| Documentation surface check | not applicable | `docs/documentation-estate/docs-profile.json` is absent on the branch head. |
| Tone | PASS | The changelog entry, comments, and evidence use neutral wording. |

## 3. Language-Specific Code Change Policy Compliance

### 3.1 TypeScript

| Check | Verdict | Evidence |
|---|---|---|
| Format, lint, type | PASS | `evidence/qa-gates/static-typescript.2026-12-17T02-30.md`: Prettier, ESLint, and both `tsc` runs exit 0. |
| Suppressions | PASS | The diff adds no suppression comment. |
| Typing | PASS | `HARNESS_REPOSITORY_FORMS` stays `ReadonlyArray<string>`; the new import is typed through `toLegacyName`. |

### 3.2 PowerShell

| Check | Verdict | Evidence |
|---|---|---|
| Format and PSScriptAnalyzer | PASS | `evidence/qa-gates/static-powershell.2026-12-17T02-30.md` exit 0 over `scripts/product-rename` and `tests/scripts/product-rename`. |
| Generated-output parity | PASS | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` printed `harness-generation: no drift` in review. |

### 3.3 GitHub Actions, Python, C#

Not applicable: no workflow, Python, or C# file changed.

## 4. Language-Specific Unit Test Policy Compliance

| Check | Verdict | Evidence |
|---|---|---|
| Jest conventions | PASS | Tests follow Arrange-Act-Assert, use `it` names that state the scenario, and use the in-memory file-system fake. |
| Pester conventions | PASS | `-ForEach` data-driven cases name the path in the test title; fixtures are in-memory. |
| Parity tests | PASS | `legacy-name-mapping.test.ts` pins `FROZEN_IDENTIFIER_EXEMPTIONS` to the unqualified spans of `rename-mapping.json`; the spec-table helper now carries span 15 with its `paths`. |

## 5. Test Coverage Detail

Per-file figures are in section 1.1. The tests that assert the acceptance criteria are: `integration-legacy-names.test.ts` (old slug reported, current slug not reported), `integration-validate-artifacts.test.ts` (V4 accept current, accept old, reject unrelated), `push-down-ci-workflows.test.ts` and `push-down-harness.ci-workflows.test.ts` (rendered `uses:` and `harness_repository`), `ProductRename.Mapping.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`, and `Invoke-ProductRename.Apply.Tests.ps1` (limited span).

## 6. Test Execution Metrics

| Suite | Result | Source |
|---|---|---|
| jest-extension (full, coverage) | 450 suites and 7375 tests pass, 1 skip, exit 0 | `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` |
| pester (full), first run | exit 1: one test that needs a `python` executable name on PATH; fails identically at the merge base on the same host | `evidence/qa-gates/pester.2026-12-17T02-45.md`, `evidence/other/deviation.P2-T3.2026-12-17T02-45.md` |
| pester (full), confirmation run | exit 0: 34452 tests, 34434 pass, 0 fail, 18 skip | `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` |
| Harness generation check | exit 0, no drift | `evidence/qa-gates/generator-and-guard.2026-12-17T02-46.md`; re-run in review |
| Product-rename guard | `PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release,residual; full=true`, re-run in review | `scripts/product-rename/Invoke-ProductRenameGuard.ps1` |

The first Pester run's failure is host-caused, shown by the merge-base reproduction and by the pass of the same file with a process-local PATH entry; the confirmation run supplies the clean full gate. The deviation is recorded and is not a finding.

## 7. Code Quality Checks

Format, lint, and type checks for TypeScript and PowerShell are read from the final-QC static artifacts (exit 0) and were not re-run. The architecture-boundary and contract stages are covered by the Jest and Pester full runs. Integration tests run in CI.

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| Extension Tests (ubuntu-latest) | pass | 7375 pass, lines 97.73%, branches 95.26% | 694901c6b | `gh pr checks 1311`; `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` |
| TypeScript format, lint, type (`static-typescript`) | pass | 0 findings | 694901c6b | `evidence/qa-gates/static-typescript.2026-12-17T02-30.md` |
| PowerShell QC shards 1 to 5 (`poshqc`) | pending | 97.06% lines locally | 694901c6b | `gh pr checks 1311` (pending at review time) |
| PowerShell format and lint (`static-powershell`) | pass | 0 findings | 694901c6b | `evidence/qa-gates/static-powershell.2026-12-17T02-30.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` (Python total) | pending | no Python file changed | 694901c6b | `gh pr checks 1311`; no local Python coverage is relied on |
| Enforce Python coverage thresholds | pending | not relied on (zero changed Python files) | 694901c6b | `gh pr checks 1311` |
| npm-audit / npm audit (.) and (extensions/drm-harness); NPM Audit Gate | fail | `NPM_AUDIT_UNEXCEPTED_ADVISORY: GHSA-rfgr-cjwv-66j6 (semver, moderate)` | 694901c6b | `gh api repos/drmoisan/drm-harness/actions/jobs/154004663422/logs` |

## 8. Gaps and Exceptions

| ID | Severity | Finding | Recommendation |
|---|---|---|---|
| PA-B-1 | Blocking | The three npm audit checks fail on the pull request head with `NPM_AUDIT_UNEXCEPTED_ADVISORY` for `GHSA-rfgr-cjwv-66j6` (`semver`, moderate), which has no entry in `config/npm-audit-exceptions.json`. The branch changes no `package-lock.json`, dependency, or audit-config path (only `repository`, `bugs`, `homepage` fields in two manifests), and `npm Audit Gate` passed on main at `acaac56514`, so the advisory appears to have been published after that run. The failure is not caused by this diff. | Owner decision outside this feature: add a time-bounded exception to `config/npm-audit-exceptions.json` or update `semver` through a dependency change on its own item, then re-run the checks on this head. |
| PA-B-2 | Blocking | CI on the head `694901c6b` had not finished: 24 checks pending, 9 pass, 3 fail, 6 skipping at review time. Required checks (`poshqc`, `quality-checks7`, `root-typescript-tests`, `build-check`, `drm-harness-extension-tests`) have no result. | Wait for CI to finish on this head, then re-evaluate. |
| PA-NB-1 | Non-blocking | `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` records a temporary detached worktree under SCRATCH that remains registered because the hook denied `git worktree remove`. | The orchestrator removes the worktree registration; no repository file is affected. |
| PA-NB-2 | Non-blocking | `HARNESS_REPOSITORY_FORMS` now accepts the old repository name in rule V4 by design (AC5). A destination caller edited by hand and still naming the old repository passes V4 and is reported by the legacy-name scanner instead. | None; this is the stated behavior and the changelog states the destination action. |

## 9. Summary of Changes

Manifests (2), `CI_HARNESS_REPOSITORY`, scanner exemptions, V4 repository forms, `rename-mapping.json` span 15 limited to `.dev/**`, `extensions/*/test/**`, `tests/**`, three devcontainer files, the extension README line, four byte-identical copies of the `execution-environment` skill (md5 `2d76137aefc463de58c473ce42021422` for all four), the changelog entry, nine Jest test and helper files, four Pester files, and the feature folder with its evidence.

## 10. Compliance Verdict

Verdict: HALT_NON_REMEDIABLE. Blocking findings: 2 (PA-B-1 external_dependency, PA-B-2 awaiting_ci). Non-blocking: PA-NB-1, PA-NB-2. Every local policy check passes. No CI-dependent acceptance criterion is defined in `issue.md`; AC8 (suites pass, no release, no tag) is verified from local evidence and from `git tag --points-at HEAD` (no tag).

## Appendix A: Test Inventory

Changed Jest files: `integration-legacy-names.test.ts`, `integration-test-helpers.ts`, `integration-validate-artifacts.test.ts`, `legacy-name-mapping.test.ts`, `push-down-ci-contract.test.ts`, `push-down-ci-workflows.test.ts`, `push-down-harness.ci-workflows.test.ts`. Changed Pester files: `Invoke-ProductRename.Apply.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`, `ProductRename.Mapping.Tests.ps1`, `ProductRename.SpecTables.ps1`.

## Appendix B: Toolchain Commands Reference

- `git diff --stat 069a0eb4e..HEAD` and `git diff 069a0eb4e..HEAD -- . ':!.dev' ':!*.md' ':!.devcontainer'` (diff review)
- `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1` (exit 0)
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` (no drift)
- `PYTHONPATH=. python3 scripts/dev_tools/validate_evidence_locations.py --root .` (exit 0)
- `md5sum` of the four `execution-environment` skill copies (identical)
- `gh pr checks 1311`, `gh api repos/drmoisan/drm-harness/actions/jobs/154004663422/logs` (CI state)
- `extensions/drm-harness/coverage/coverage-summary.json` and `artifacts/pester/powershell-coverage.xml` read for coverage
- `mcp__drm-harness__validate_orchestration_artifacts` for each of the three review artifacts
