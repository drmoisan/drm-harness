# Policy Compliance Audit (re-check): npm audit gate failure on glob and js-yaml advisories (#1340)

---

**Audit Date:** 2026-12-31 (UTC)
**Code Under Test:** merge base `e263b616525934a2f9b958e7e3bde4051e751574` (equal to `origin/main`) to head `ce0b36436eb40d91da048dcc8f75ffc02f29a9ac` (branch `bug/npm-audit-glob-js-yaml-advisories-1340`, pull request #1341). The PR context artifacts carry the same head (generated 2026-12-31 19:01:32 UTC). The audit covers the full branch diff: four dependency data files, one promotion record, and the feature folder. CI concluded on the head before this re-check (CI run 53021864694, completed, conclusion success, head equal to the reviewed head).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 0 source files (`package.json` x2 and `package-lock.json` x2 are JSON data) | Root Jest 7392 passed, 1 skipped; extension Jest 7375 passed, 1 skipped | ✅ 0 failures | root 98.54% lines, 94.9% branches; extension 97.73% lines, 95.26% branches | root 98.54% lines, 94.9% branches; extension 97.73% lines, 95.26% branches | N/A - no TypeScript source file in the branch diff |
| Python | 0 files | none | N/A | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| PowerShell | 0 files | none | N/A | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-baseline.2026-12-31T18-30.md and evidence/baseline/jest-extension-baseline.2026-12-31T18-32.md
- TypeScript post-change coverage artifact: evidence/qa-gates/jest-final.2026-12-31T18-53.md and evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md (full coverage-mode runs)
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- PowerShell baseline coverage artifact: N/A - no PowerShell file in the branch diff
- PowerShell post-change coverage artifact: N/A - no PowerShell file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The repo-wide figures are from full runs recorded in the final-QC artifacts; no local selection-run coverage file was read as a repository-wide figure.

---

## Executive Summary

The branch raises three `overrides` values in `package.json` and `extensions/drm-harness/package.json`: `glob` from `^14.0.3` to `^15.0.14`, `js-yaml` from `^4.2.0` to `^4.3.3`, and `hono` from `^4.12.27` to `^4.13.26`. The two lockfiles change in the same six entries each (the two lockfile diffs are line-identical): `glob` 14.0.7 to 15.0.20, `js-yaml` 4.3.2 to 4.3.3, `hono` 4.13.18 to 4.13.28, `path-scurry` 3.0.0 to 4.1.8 (range declared by glob 15), and removal of the orphaned `minipass` 7.1.3 and `path-scurry/node_modules/lru-cache` 11.5.3. `config/npm-audit-exceptions.json` is unchanged (`exceptions` is empty on `main` and absent from the diff).

The fail-before proof and the pass-after proof (gate exit 0 on `.`, `extensions/drm-harness`, and `packages/mcp-server`) are recorded. Both Jest suites show the same suite, test, and coverage-file-list counts as the baseline with no coverage drop. This is the re-check after the AWAITING_CI review stamped 2026-12-31T19-04, which is left unchanged. The head is unchanged (`ce0b36436eb40d91da048dcc8f75ffc02f29a9ac`), and CI has now concluded on it: `gh pr checks` reports every job as pass or skipping, with no failure and no pending job, including `CI Required Gate`, the three `NPM Audit Gate` manifests, and the TypeScript test jobs. The skipped jobs are the `harness-self-test` language jobs, which the `select` job skips for a change without source files. AC-6 is therefore verified. No blocking finding remains.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, typescript (no source file changed), tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer created no file outside the review artifacts and the owner-directive decision file; the earlier review artifacts are unchanged.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, isolation, determinism | N/A | No test file added or changed; the existing suites ran unchanged (evidence/qa-gates/jest-final.2026-12-31T18-53.md) |
| Fast execution | ✅ PASS | Both full suites completed (evidence/qa-gates/jest-final.2026-12-31T18-53.md, evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md) |
| Readability | N/A | No test code in the diff |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/jest-baseline.2026-12-31T18-30.md, evidence/baseline/jest-extension-baseline.2026-12-31T18-32.md |
| No regression | ✅ PASS | Figures identical before and after; coverage file lists identical (362 and 326 files) (evidence/qa-gates/coverage-delta.2026-12-31T18-55.md) |
| New files at or above 85% lines, 75% branches | N/A | No new source file |
| Modified files at or above 85% lines, 75% branches | N/A | No modified source file; repo-wide figures exceed both thresholds (98.54% / 94.9% and 97.73% / 95.26%) |
| Edge cases | N/A | No behavior change in repository code; the behavior under change is the audit gate result and the glob 15 consumer compatibility, covered by evidence/regression-testing/fail-before-root.2026-12-31T18-33.md and evidence/qa-gates/glob-consumers.2026-12-31T18-59.md |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 98.54% lines, 94.9% branches -> Post-change: 98.54% lines, 94.9% branches. Change: +0.00%. New/changed-code coverage: N/A, no source file changed. Disposition: PASS. Evidence: evidence/baseline/jest-baseline.2026-12-31T18-30.md and evidence/qa-gates/jest-final.2026-12-31T18-53.md. Extension manifest: 97.73% lines, 95.26% branches before and after, Change: +0.00%, Disposition: PASS. Evidence: evidence/baseline/jest-extension-baseline.2026-12-31T18-32.md and evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-31T18-55.md.
- PowerShell: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No PowerShell file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-31T18-55.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | N/A | No test code in the diff |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file in tests | ✅ PASS | The diff adds no test file; the AC-5 fixture lives under the scratch directory, never in the tree (evidence/qa-gates/glob-consumers.2026-12-31T18-59.md) |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2026-12-31T19-00.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, plan.2026-12-31T13-10.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | Three override values per manifest and the lockfile entries npm requires; no exception added, no advisory suppressed |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | The diff holds no covered code file (extensions `.py`, `.ps1`, `.ts`, `.sh` and the like); the changed files are JSON and Markdown. `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | N/A | No code changed |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting | ✅ PASS | One clean pass, every step exit 0 with 0 findings (evidence/qa-gates/final-qc-static-typescript.2026-12-31T18-51.md) |
| Type checking | ✅ PASS | `typecheck` exit 0 in both manifests (evidence/qa-gates/final-qc-static-typescript.2026-12-31T18-51.md) |
| Architecture boundaries | N/A | No architecture-boundary tool applies to dependency data files (evidence/qa-gates/phase-gate.P1.2026-12-31T18-49.md) |
| Testing | ✅ PASS | Root Jest 453 suites and extension Jest 450 suites, 0 failures (evidence/qa-gates/jest-final.2026-12-31T18-53.md, evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md) |
| Contract checks | ✅ PASS | Pytest contract suite 15 passed (evidence/qa-gates/phase-gate.P1.2026-12-31T18-49.md) |
| Audit gate | ✅ PASS | `npm ci` and `Invoke-NpmAuditGate.ps1 -AuditLevel moderate` exit 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server` (evidence/qa-gates/gate-root.2026-12-31T18-51.md, evidence/qa-gates/gate-extension.2026-12-31T18-51.md, evidence/qa-gates/gate-mcp-server.2026-12-31T18-51.md) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | The six lockfile entries are recorded in evidence/other/lockfile-refresh-glob-js-yaml.2026-12-31T18-35.md; the two pre-existing tool failures are recorded in evidence/qa-gates/glob-consumers.2026-12-31T18-59.md |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| TypeScript | N/A | No `.ts` file changed (evidence/qa-gates/coverage-delta.2026-12-31T18-55.md) |
| JSON manifests | ✅ PASS | Both `package.json` files differ by three override lines each; the two lockfile diffs are identical to each other (reviewer `git diff` comparison); no `license` field change recorded (evidence/other/lockfile-refresh-glob-js-yaml.2026-12-31T18-35.md) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| TypeScript | N/A | No test file changed (evidence/qa-gates/phase-gate.P1.2026-12-31T18-49.md) |
| Python, PowerShell | N/A | No file changed (evidence/qa-gates/phase-gate.P1.2026-12-31T18-49.md) |

---

## 5. Test Coverage Detail

No production source file changed, so there is no per-file coverage row. The repo-wide figures of the full runs are in section 1.2.1. Source: evidence/qa-gates/coverage-delta.2026-12-31T18-55.md.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Root Jest (full, coverage mode) | 453 suites, 7392 passed, 1 skipped, 0 failed | evidence/qa-gates/jest-final.2026-12-31T18-53.md |
| Extension Jest (full, coverage mode) | 450 suites, 7375 passed, 1 skipped, 0 failed | evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md |
| Pytest contract selection | 15 passed, 0 failed | evidence/qa-gates/phase-gate.P1.2026-12-31T18-49.md |
| NPM audit gate, three manifests | exit 0 on each | evidence/qa-gates/gate-root.2026-12-31T18-51.md and the two sibling gate artifacts |
| NPM audit gate before the change | exit non-zero on both changed manifests | evidence/regression-testing/fail-before-root.2026-12-31T18-33.md, evidence/regression-testing/fail-before-extension.2026-12-31T18-33.md |
| AC-5 glob consumer matrix | c8, mocha, vscode-test exit 0 on glob 15.0.20 on Node 20.20.0 with file sets equal to glob 14.0.7; two failures present before the change on other Node versions | evidence/qa-gates/glob-consumers.2026-12-31T18-59.md |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff names against the merge base | `package.json`, `extensions/drm-harness/package.json`, `package-lock.json`, `extensions/drm-harness/package-lock.json`, `.dev/potential/promoted/2026-12-31-npm-audit-glob-js-yaml-advisories.md`, and files under the feature folder (reviewer `git diff --name-only`) | ✅ |
| `config/npm-audit-exceptions.json` | Not in the diff; `exceptions` is empty on `main` (reviewer `git diff --name-only`, `git show origin/main:config/npm-audit-exceptions.json`) | ✅ |
| Override values | `glob` `^15.0.14`, `js-yaml` `^4.3.3`, `hono` `^4.13.26` in both manifests (reviewer `git diff`) | ✅ |
| Lockfile parity | The root and extension lockfile diffs are line-identical (reviewer diff of the two diffs) | ✅ |
| Locked versions at or above first patched versions | glob 15.0.20 (>= 15.0.14), js-yaml 4.3.3, hono 4.13.28 (reviewer lockfile diff) | ✅ |
| Node engine floor | glob 15.0.20 declares `node` `20 || >=22`; the workflows that install Node use 20, 22, 24, and 26.13.0, and glob is a development dependency | ✅ |
| `validate_evidence_locations.py` (reviewer run) | No violation output | ✅ |
| Tier classification | `quality-tiers.yml` exists on `main`; the diff adds no project, and the changed manifests are existing entries | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | `.dev/engineering/process-reductions/` exists; the branch log has no commit with a `reduction:` token and the diff reduces no evidence, plan task, gate, or review step | ✅ |
| modified-workflow-needs-green-run | No path under `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` is in the diff; the rule does not fire | ✅ |

## CI Cross-check

CI run 53021864694 completed with conclusion success on the reviewed head. The 42 reported checks are 36 pass and 6 skipping (`harness-self-test` language jobs skipped by the `select` job); none failed or is pending. The Python, PowerShell, Bash, and C# coverage jobs are not relied on because no file of those languages changed; the Python `Enforce Python coverage thresholds` check is not applicable for the same reason. The checks come from the saved `gh pr checks` output for the pull request, and the run head was confirmed equal to the pull request head with `gh run view` and `gh pr view`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| CI Required Gate | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| NPM Audit Gate / npm audit (.) (CI workflow) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| NPM Audit Gate / npm audit (extensions/drm-harness) (CI workflow) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| NPM Audit Gate / npm audit (packages/mcp-server) (CI workflow) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| npm Audit Gate workflow, three manifests | pass | state SUCCESS x3 | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864693 |
| root-typescript-tests / Root TypeScript Tests (ubuntu-latest) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| root-typescript-tests / Root TypeScript Tests (windows-latest) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| drm-harness-extension-tests (ubuntu-latest) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| drm-harness-extension-tests (windows-latest) | pass | state SUCCESS | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | CI run 53021864694 |
| Local Root Jest | pass | 98.54% lines, 94.9% branches | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | evidence/qa-gates/jest-final.2026-12-31T18-53.md |
| Local Extension Jest | pass | 97.73% lines, 95.26% branches | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | evidence/qa-gates/jest-extension-final.2026-12-31T18-55.md |
| Local audit gate, three manifests | pass | exit 0 each | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | evidence/qa-gates/gate-root.2026-12-31T18-51.md and the two sibling gate artifacts |
| Local TypeScript format, lint, type check | pass | 0 findings | ce0b36436eb40d91da048dcc8f75ffc02f29a9ac | evidence/qa-gates/final-qc-static-typescript.2026-12-31T18-51.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- PA-1 of the earlier review (awaiting CI for AC-6) is closed: CI concluded with success on the reviewed head. No blocking finding remains.
- Non-blocking observations are in the code review (CR-1 and CR-2).

### Approved Exceptions

None. No advisory exception was added.

### Removed/Skipped Tests

None removed or skipped by the branch.

### Additional Policy Checks

- Coverage exclusions: none added; no coverage configuration is in the diff. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Evidence append-only: the P2-T8 re-run wrote a new timestamped artifact and left the earlier one. PASS.
- Absolute paths in evidence: the evidence artifacts record scratch paths as the token `SCRATCH`; the plan holds two worktree-path commands (see CR-1). PASS with the observation.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; all evidence is under `<FEATURE>/evidence/<kind>/`. `validate_evidence_locations.py` produced no violation output. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt names the full branch diff as the scope and does not narrow the audit.

## Owner Directive Decisions

OWNER-DIRECTIVE-DECISION: OD-1 | scheduling | honored | 2026-12-31T19:23:26Z | Scheduling direction on parallel local test runs; this review runs no full suite, so the directive does not alter the review procedure.

---

## 9. Summary of Changes

The branch opens issue #1340 and its promotion record, raises the `glob`, `js-yaml`, and `hono` overrides in the root and extension manifests, and refreshes both lockfiles so `glob` resolves to 15.0.20, `js-yaml` to 4.3.3, and `hono` to 4.13.28, with `path-scurry` 4.1.8 and two orphaned entries removed.

## 10. Compliance Verdict

### Overall Status: PASS

All requirements pass. The CI-dependent criterion AC-6 is verified by the concluded CI run on the head, so there is no blocking finding. The verdict is PASS.

---

## Appendix A: Test Inventory

No test file added or changed. Existing suites run: root Jest (453 suites), extension Jest (450 suites), and `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py` (15 tests).

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff --name-only <merge-base>..HEAD
git -C <worktree> diff <merge-base>..HEAD -- package.json extensions/drm-harness/package.json package-lock.json extensions/drm-harness/package-lock.json
python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
gh pr checks 1341 (saved output), gh run view, gh pr view

# Read from evidence, not run again by the reviewer
npm@11 ci, Invoke-NpmAuditGate.ps1 (three manifests), format:check, lint, typecheck, run-test-suite.sh jest --coverage, run-test-suite.sh jest-extension --coverage
```
