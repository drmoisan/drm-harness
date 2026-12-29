# Policy Compliance Audit: repository-rename-references (#1306)

- Audit Date: 2026-12-29 (timestamp 2026-12-29T20-38 UTC)
- Branch: feature/repository-rename-references-1306
- Reviewed head: 433a9436386c566b7637421b8524018f75e4a7b3 (pull request #1311)
- Base: origin/main at 93904505debb496b17db15b26256e2241e5b3de1; merge-base 93904505debb496b17db15b26256e2241e5b3de1
- Work mode: minor-audit (AC source: `issue.md` `## Acceptance Criteria`, 8 items)
- Policies applied: CLAUDE.md, `.claude/rules/general-code-change.md`, `general-unit-test.md`, `quality-tiers.md`, `tonality.md`, and the TypeScript and PowerShell rules
- Templates: resolved by calling `resolve_policy_audit_template_asset` (selectors `template`, `code-review-template`, `feature-audit-template`) on the drm-harness MCP server configured in `.mcp.json`, over stdio

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|---|---|---|---|---|---|---|
| TypeScript | 10 | 7376 Jest tests | 7375 pass, 0 fail, 1 skip | 97.73% lines, 95.25% branches | 97.73% lines, 95.26% branches | 100% lines on the 3 modified source files |
| PowerShell | 4 test files | 34452 Pester tests | 34434 pass, 0 fail, 18 skip | 97.06% lines | 97.06% lines | 96.82% to 100% lines on the five `scripts/product-rename` files the changed tests exercise |
| Python | 0 | N/A | N/A | N/A | N/A | N/A |
| C# | 0 | N/A | N/A | N/A | N/A | N/A |

The diff also changes JSON (2 package manifests, 1 mapping file, 1 devcontainer file, 1 state snapshot under evidence) and Markdown. No Bash file changed.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `evidence/baseline/jest-extension.2026-12-11T18-44.md`
- TypeScript post-change coverage artifact: `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` and `extensions/drm-harness/coverage/coverage-summary.json`
- PowerShell baseline coverage artifact: `evidence/baseline/pester.2026-12-11T18-57.md`
- PowerShell post-change coverage artifact: `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` and `artifacts/pester/powershell-coverage.xml`
- Per-language comparison summary: section 1.2.1 of this audit

## Executive Summary

The branch replaces the old repository name `drmoisan/drm-copilot` with `drmoisan/drm-harness` in live files, removes the legacy-name scanner exemption for the old name, limits the protected span of the old name in `rename-mapping.json` to records and test fixtures, and updates tests and the changelog. All eight acceptance criteria are met. Local format, lint, type, test, coverage, guard, and generation checks pass. No finding requires remediation.

CI on the reviewed head had not finished at review time (32 checks pending, 3 pass, 0 fail). This audit verdict is not a merge decision: the orchestrator evaluates the CI green gate at S9.

The earlier review of head 694901c6b recorded two findings. (1) The npm audit failure: the branch has since merged origin/main with pull request #1313, and `npm audit --package-lock-only --audit-level=moderate` now exits 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server` (one low advisory in `hono` remains in each, below the gate level). (2) Pending CI: recorded here as a non-blocking note (PA-N-1), because no policy rule or acceptance criterion of this item turns an unfinished CI run into a review finding, and the diff modifies no workflow path.

Policy documents evaluated: `general-code-change` PASS; `general-unit-test` PASS; TypeScript PASS; PowerShell PASS; Python, C#, Bash N/A (no changed file); JSON PASS.

Temporary scripts: the review wrote one helper script in the session scratchpad, outside the repository.

## Rejected Scope Narrowing

None. The delegation did not limit the audit to a plan, phase, file subset, or language. Its statement that the orchestrator evaluates pull request CI at S9 assigns the CI gate and does not reduce the audited diff. The audit covers the full diff `93904505d..433a94363`.

## Evidence Location Compliance

The diff adds no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. `validate_evidence_locations.py --root .` exited 0. All feature evidence is under `.dev/active/1306-repository-rename-references/evidence/`. Verdict: PASS.

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | PASS | Each changed test builds its own in-memory fixture. |
| Isolation | PASS | One behavior per case: scanner report, scanner non-report, V4 old name, guard outside and inside the limited paths. |
| Fast execution | PASS | The changed Jest files: 10 suites (name filter), 160 tests, 0.779 s in this review. |
| Determinism | PASS | The diff adds no clock, random, sleep, or network use. |
| Readability and maintainability | PASS | Case names state the scenario. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | PASS | TypeScript 97.73% lines, 95.25% branches; PowerShell 97.06% lines. |
| No coverage regression | PASS | Per-file figures of the 3 modified TypeScript files equal the baseline; the five `scripts/product-rename` files equal the baseline. |
| Changed files meet thresholds | PASS | Line at least 85% and branch at least 75% (defaults; the root CLAUDE.md states none). `legacy-name-mapping.ts` 100 / 94.11, `push-down-ci-workflows.ts` 100 / 97.46, `integration-validate-artifacts.ts` 100 / 93.24. |
| New code coverage | N/A | No new production file. The template figure of 90% does not govern; the repository rules state 85% and 75%. |
| Positive and negative flows | PASS | Old name reported and current name not reported; V4 accepts current and old names and rejects an unrelated repository. |
| Edge cases | PASS | Limited-span paths tested on both sides (`.dev/**`, `extensions/*/test/**`, `tests/**` against `packages/`, `src/`, `.github/`, `docs/`). |
| Error handling, concurrency, state transitions | N/A | No such behavior changed. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.73% lines, 95.25% branches -> Post-change: 97.73% lines, 95.26% branches. Change: +0.00% lines, +0.01% branches. New/changed-code coverage: 100% lines on the 3 modified source files. Disposition: PASS. Evidence: `evidence/baseline/jest-extension.2026-12-11T18-44.md`, `evidence/qa-gates/jest-extension.2026-12-17T02-36.md`.
- PowerShell: Baseline: 97.06% lines (52011 of 53586) -> Post-change: 97.06% lines (52012 of 53586). Change: +0.00% lines. New/changed-code coverage: 96.82% to 100% lines on the five `scripts/product-rename` files. Disposition: PASS. Pester has no branch metric. Evidence: `evidence/baseline/pester.2026-12-11T18-57.md`, `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md`.

The coverage artifacts were produced before the merge of origin/main. That merge changes no file under this branch's source or test paths (`git diff 694901c6b..HEAD` over `extensions`, `scripts`, `tests`, `packages` lists only `extensions/drm-harness/package-lock.json` and `tests/scripts/ci/NpmAuditGate.Tests.ps1`, both from main), so the artifacts are current for the changed files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | PASS | Exact-value assertions (`toEqual`, `Should -BeExactly`). |
| Arrange-Act-Assert | PASS | The changed cases follow the pattern. |
| Document intent | PASS | `-ForEach` cases name the path in the title. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| Avoid external dependencies | PASS | No external dependency added to a test. |
| Use mocks and stubs | PASS | `Get-GuardWorld`, `Get-TestWorld`, in-memory file systems. |
| Environment stability | PASS | No temporary file is created by a changed test. |
| No production coverage exclusion | PASS | No coverage exclusion, `.push-down-manifest.json`, or jest config change; no `vendored-coverage-exemptions.json`. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | PASS | This audit, with the code review and feature audit of the same timestamp. |

## 2. General Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Objective, plan, documentation of plan | PASS | `issue.md` and `plan.2026-12-11T18-35.md`; 18 of 18 tasks checked. |
| Simplicity and reusability | PASS | The old repository form is derived with `toLegacyName` instead of a second literal. |
| Extensibility and separation of concerns | PASS | No structural change. |
| File size (800-line limit) | PASS | Largest changed covered file: `ProductRename.Mapping.Tests.ps1`, 455 logical lines. `config/file-size-baseline.json` unchanged. |
| Public API | PASS | `EXTERNAL_REFERENCE_EXEMPTIONS` is removed; `git grep` outside `.dev/` finds it only in step text of `docs/drm-harness-rename-runbook.md`. |
| No circular dependencies | PASS | The new import of `legacy-name-mapping` into `integration-validate-artifacts.ts` points to a leaf constant module; both `tsc` runs pass. |
| Naming and comments | PASS | Comments state why the old name is not exempt. |
| Toolchain: format, lint, type | PASS | `static-typescript.2026-12-17T02-30.md` and `static-powershell.2026-12-17T02-30.md`, all exit 0, 0 findings. |
| Toolchain: architecture and contract | PASS | No dependency-cruiser configuration; contract tests are part of the full Jest and Pester runs; generator check reports no drift. |
| Toolchain: testing | PASS | Section 6. |
| Supporting documents and next steps | PASS | Changelog entry states the change and the destination action. |
| Process-reduction ledger | PASS | The branch reduces no evidence, plan task, gate, or review step. |
| Tier classification | PASS | `quality-tiers.yml` exists; the branch adds no project. |
| Modified workflow needs green run | N/A | No `.github/workflows/**`, `.github/actions/**`, or `scripts/benchmarks/**` path changed. |
| Documentation surface check | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head. |
| Suppressions and tone | PASS | No suppression added; wording is neutral. |

## 3. Language-Specific Code Change Policy Compliance

### 3A Python

N/A. No `.py` file changed.

### 3B PowerShell

| Requirement | Status | Evidence |
|---|---|---|
| Format and PSScriptAnalyzer | PASS | 0 findings over `scripts/product-rename` and `tests/scripts/product-rename`. |
| Design and safety | N/A | Only test files and one data file changed; no production function changed. |
| Line limit | PASS | 228, 255, 455, and 218 logical lines. |

### 3C Bash

N/A. No Bash file changed.

### 3D JSON

| Requirement | Status | Evidence |
|---|---|---|
| Strict JSON and schema behavior | PASS | The manifests and mapping file are consumed by the passing npm audit, Jest, guard, and Pester runs. |

### TypeScript

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type | PASS | Prettier, ESLint, and two `tsc` runs exit 0. |
| Typing | PASS | `HARNESS_REPOSITORY_FORMS` remains `ReadonlyArray<string>`; no `any`. |

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Jest conventions | PASS | Tests remain under `extensions/drm-harness/test/**`, mirroring `src/`. |
| Pester conventions | PASS | Tests remain under `tests/scripts/product-rename/`. |
| Parity tests | PASS | `legacy-name-mapping.test.ts` pins the exemption list to the unqualified spans of the mapping file; the Pester spec table carries span 15 with its `paths`. |
| Python tests | N/A | No Python change. |

## 5. Test Coverage Detail

Per-file figures are in section 1.2. Asserting tests: `integration-legacy-names.test.ts`, `integration-validate-artifacts.test.ts`, `legacy-name-mapping.test.ts`, `push-down-ci-workflows.test.ts`, `push-down-ci-contract.test.ts`, `push-down-harness.ci-workflows.test.ts`, `ProductRename.Mapping.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`, `Invoke-ProductRename.Apply.Tests.ps1`.

## 6. Test Execution Metrics

| Run | Result | Source |
|---|---|---|
| Full jest-extension with coverage | 450 suites; 7375 pass, 1 skip, 0 fail; exit 0 | `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` |
| Full pester, first final run | exit 1: one test that needs a `python` executable name | `evidence/qa-gates/pester.2026-12-17T02-45.md` |
| Full pester, confirmation run | 34452 tests; 34434 pass, 0 fail, 18 skip; exit 0 | `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` |
| Jest selection on head 433a94363 | 10 suites, 160 tests pass | this review |
| Product-rename guard on head 433a94363 | `PRODUCT_RENAME_GUARD_PASS`, exit 0 | this review |
| Harness generation check on head 433a94363 | no drift, exit 0 | this review |

The first Pester failure is a host condition reproduced at an earlier merge base and recorded in `evidence/other/deviation.P2-T3.2026-12-17T02-45.md`.

## 7. Code Quality Checks

Format, lint, and type results are read from the final-QC static artifacts and were not re-run. Integration tests run in CI.

## CI Cross-check

Outcomes are from local evidence. No CI result for these checks was available on the head at review time (2026-12-29T20-38 UTC), except the product-rename guard. No Python file changed, so no Python total is relied on.

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| Extension Tests, TypeScript tests and coverage | pass | 7375 pass; 97.73% lines, 95.26% branches | 433a94363 | `evidence/qa-gates/jest-extension.2026-12-17T02-36.md` (run before the main merge); 160-test selection re-run on this head |
| TypeScript format, lint, type | pass | 0 findings | 433a94363 | `evidence/qa-gates/static-typescript.2026-12-17T02-30.md`; changed source unchanged since |
| poshqc static (PowerShell format and analyzer) | pass | 0 findings | 433a94363 | `evidence/qa-gates/static-powershell.2026-12-17T02-30.md`; changed files unchanged since |
| poshqc shards 1 to 6 (Pester) | pass | 34434 pass; 97.06% lines | 433a94363 | `evidence/qa-gates/pester-confirmation.2026-12-17T02-55.md` (run before the main merge) |
| product-rename-guard | pass | 0 findings | 433a94363 | local guard run; `gh pr checks 1311` also reports pass |
| npm audit (three manifests) | pass | 0 advisories at moderate or above | 433a94363 | `npm audit --package-lock-only --audit-level=moderate` |

## 8. Gaps and Exceptions

| ID | Severity | Finding | Recommendation |
|---|---|---|---|
| PA-N-1 | Info | CI on head 433a94363 was still running: 32 pending, 3 pass, 0 fail. | The orchestrator evaluates the CI green gate at S9 before DONE. |
| PA-N-2 | Info | The full Jest and Pester runs predate the merge of origin/main, and were run on a host with Node 20.19.2 where the repository baseline is Node 26.13.0. | None for this audit; CI covers the merged head. |
| PA-N-3 | Info | `git worktree list` still shows one prunable detached worktree under an earlier session scratchpad. | The orchestrator removes the registration; no repository file is affected. |

## 9. Summary of Changes

Two package manifests; `CI_HARNESS_REPOSITORY`; scanner exemptions; V4 repository forms; mapping span 15 limited by `paths`; three devcontainer files; extension README and changelog; four identical copies of the `execution-environment` skill; seven Jest test and helper files; four Pester files; the promoted record and feature folder. The dependency changes brought by the merge of main are not part of the branch diff.

## 10. Compliance Verdict

Verdict: PASS. Findings requiring remediation: 0. Informational notes: 3. Merge readiness remains subject to the S9 CI green gate.

## Appendix A: Test Inventory

Jest: `integration-legacy-names.test.ts`, `integration-test-helpers.ts`, `integration-validate-artifacts.test.ts`, `legacy-name-mapping.test.ts`, `push-down-ci-contract.test.ts`, `push-down-ci-workflows.test.ts`, `push-down-harness.ci-workflows.test.ts`. Pester: `Invoke-ProductRename.Apply.Tests.ps1`, `Invoke-ProductRenameGuard.Tests.ps1`, `ProductRename.Mapping.Tests.ps1`, `ProductRename.SpecTables.ps1`.

## Appendix B: Toolchain Commands Reference

- `git diff 93904505d..HEAD` (full diff review)
- `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <seven-file selection filters>`
- `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1`
- `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`
- `python3 scripts/dev_tools/validate_evidence_locations.py --root .`
- `npm --prefix <dir> audit --package-lock-only --audit-level=moderate`
- `md5sum` of the four `execution-environment` skill copies
- `gh pr checks 1311`, `gh pr view 1311`, `gh release list`, `git ls-remote --tags origin`
