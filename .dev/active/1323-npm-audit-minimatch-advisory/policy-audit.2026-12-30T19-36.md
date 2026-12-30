# Policy Compliance Audit: npm audit gate failure on minimatch advisory GHSA-p9q2-3w37-w9wr (#1323)

---

**Audit Date:** 2026-12-30 (UTC)
**Code Under Test:** merge base `696130fdbac9402238f509e40afe9416520ed2b7` (equal to `origin/main`) to head `73d332ccc4aa12450e7d3198cefe4e37a96403dd` (branch `bug/npm-audit-minimatch-advisory-1323`). The PR context artifacts carry the same head (generated 2026-12-30 19:35:25 UTC). The audit covers the full branch diff: four dependency data files, one promotion record, and the feature folder. No pull request exists yet for this branch.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 0 source files (`package.json` x2 and `package-lock.json` x2 are JSON data) | Root Jest 7392 passed; extension Jest 7375 passed | ✅ 0 failures | root 98.54% lines, 94.9% branches; extension 97.73% lines, 95.26% branches | root 98.54% lines, 94.9% branches; extension 97.73% lines, 95.26% branches | N/A - no TypeScript source file in the branch diff |
| Python | 0 files | none | N/A | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| PowerShell | 0 files | none | N/A | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-baseline.2026-12-30T19-25.md and evidence/baseline/jest-extension-baseline.2026-12-30T19-25.md
- TypeScript post-change coverage artifact: evidence/qa-gates/jest-final.2026-12-30T19-34.md and evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md (full coverage-mode runs, Pass type: full)
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- PowerShell baseline coverage artifact: N/A - no PowerShell file in the branch diff
- PowerShell post-change coverage artifact: N/A - no PowerShell file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The repo-wide figures are from full runs recorded in the final-QC artifacts; no local selection-run coverage file was read as a repository-wide figure.

---

## Executive Summary

The branch raises the `overrides.minimatch` value from `^11.0.3` to `^11.0.25` in `package.json` and `extensions/drm-harness/package.json`, and refreshes the lockfile entries of `package-lock.json` and `extensions/drm-harness/package-lock.json`. `minimatch` moves from 11.0.10 to 11.0.31, which is outside the advisory range (`>= 11.0.0, < 11.0.25`). The refresh also moves two dependencies that minimatch 11.0.31 declares: `@isaacs/nonrecursive-glob-match` 1.1.0 to 1.1.14 and `brace-expansion` 5.0.12 to 5.1.6. Both are required by the declared ranges `^1.1.14` and `^5.1.6` in the minimatch lockfile entry, and are recorded in evidence/other/. `brace-expansion` appears in the lockfile as a dependency of `minimatch` only, so no other consumer is affected. `config/npm-audit-exceptions.json` is unchanged and holds no exception for GHSA-p9q2-3w37-w9wr.

The fail-before proof (gate exit 1 on both manifests) and the pass-after proof (gate exit 0 on `.`, `extensions/drm-harness`, and `packages/mcp-server`) are recorded. No blocking finding was identified.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, typescript (no source file changed), tonality, evidence-location, file-size, documentation surface.

**Temporary artifacts cleanup:** the reviewer created no file outside the review artifacts. `git status --porcelain` of the worktree was empty before the review artifacts were written.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, isolation, determinism | N/A | No test file added or changed; the existing suites ran unchanged (evidence/qa-gates/jest-final.2026-12-30T19-34.md) |
| Fast execution | ✅ PASS | Root Jest 28 s, extension Jest 32 s (evidence/qa-gates/jest-final.2026-12-30T19-34.md, evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md) |
| Readability | N/A | No test code in the diff |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/jest-baseline.2026-12-30T19-25.md, evidence/baseline/jest-extension-baseline.2026-12-30T19-25.md |
| No regression | ✅ PASS | Figures identical before and after (evidence/qa-gates/coverage-delta.2026-12-30T19-34.md) |
| New files at or above 85% lines, 75% branches | N/A | No new source file |
| Modified files at or above 85% lines, 75% branches | N/A | No modified source file; repo-wide figures exceed both thresholds (98.54% / 94.9% and 97.73% / 95.26%) |
| Edge cases | N/A | No behavior change in repository code; the behavior under change is the audit gate result, covered by the fail-before and pass-after artifacts |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 98.54% lines, 94.9% branches -> Post-change: 98.54% lines, 94.9% branches. Change: +0.00%. New/changed-code coverage: N/A, no source file changed. Disposition: PASS. Evidence: evidence/baseline/jest-baseline.2026-12-30T19-25.md and evidence/qa-gates/jest-final.2026-12-30T19-34.md. Extension manifest: 97.73% lines, 95.26% branches before and after, Change: +0.00%, Disposition: PASS. Evidence: evidence/baseline/jest-extension-baseline.2026-12-30T19-25.md and evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-30T19-34.md.
- PowerShell: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No PowerShell file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-30T19-34.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | N/A | No test code in the diff |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file in tests | ✅ PASS | The diff adds no test file; the plan records a search of `tests/` and `extensions/drm-harness/test/` for `minimatch` with no match (evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md) |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2026-12-30T19-34.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, plan.2026-12-30T14-18.md with every task checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | One override value per manifest and the lockfile entries npm requires; no exception added, no advisory suppressed |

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
| Formatting, linting | ✅ PASS | One clean pass, every step exit 0 with 0 findings (evidence/qa-gates/final-qc-static-typescript.2026-12-30T19-34.md) |
| Type checking | ✅ PASS | `typecheck` exit 0 in both manifests (evidence/qa-gates/final-qc-static-typescript.2026-12-30T19-34.md) |
| Architecture boundaries | N/A | No architecture-boundary tool applies to dependency data files (evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md) |
| Testing | ✅ PASS | Root Jest 453 suites and extension Jest 450 suites, 0 failures (evidence/qa-gates/jest-final.2026-12-30T19-34.md, evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md) |
| Contract checks | ✅ PASS | Pytest contract suite 15 passed (evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md) |
| Audit gate | ✅ PASS | `npm ci` and `Invoke-NpmAuditGate.ps1 -AuditLevel moderate` exit 0 for `.`, `extensions/drm-harness`, and `packages/mcp-server` (evidence/qa-gates/gate-root.2026-12-30T19-34.md, evidence/qa-gates/gate-extension.2026-12-30T19-34.md, evidence/qa-gates/gate-mcp-server.2026-12-30T19-34.md) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | The two transitive lockfile moves are recorded in evidence/other/lockfile-refresh-deviation.2026-12-30T19-26.md and evidence/other/lockfile-refresh-brace-expansion.2026-12-30T19-34.md |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| TypeScript | N/A | No `.ts` file changed (evidence/qa-gates/coverage-delta.2026-12-30T19-34.md) |
| JSON manifests | ✅ PASS | Both `package.json` files differ by one line each; both lockfile diffs are 11 insertions and 11 deletions with no `license` field change (verified by `git diff --numstat` and a count of 536 `license` fields before and after in `package-lock.json`) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| TypeScript | N/A | No test file changed (evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md) |
| Python, PowerShell | N/A | No file changed (evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md) |

---

## 5. Test Coverage Detail

No production source file changed, so there is no per-file coverage row. The repo-wide figures of the full runs are in section 1.2.1. Source: evidence/qa-gates/coverage-delta.2026-12-30T19-34.md.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Root Jest (full, coverage mode, CURRENT tier) | 453 suites, 7392 passed, 1 skipped, 0 failed | evidence/qa-gates/jest-final.2026-12-30T19-34.md |
| Extension Jest (full, coverage mode, CURRENT tier) | 450 suites, 7375 passed, 1 skipped, 0 failed | evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md |
| Pytest contract selection | 15 passed, 0 failed | evidence/qa-gates/phase-gate.P1.2026-12-30T19-27.md |
| NPM audit gate, three manifests | exit 0 on each | evidence/qa-gates/gate-root.2026-12-30T19-34.md and the two sibling gate artifacts |
| NPM audit gate before the change | exit 1 on both changed manifests, `NPM_AUDIT_UNEXCEPTED_ADVISORY` naming GHSA-p9q2-3w37-w9wr | evidence/regression-testing/fail-before-root.2026-12-30T19-26.md |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff names against the merge base | `package.json`, `extensions/drm-harness/package.json`, `package-lock.json`, `extensions/drm-harness/package-lock.json`, `.dev/potential/promoted/2026-12-30-npm-audit-minimatch-advisory.md`, and files under the feature folder (reviewer `git diff --name-only`) | ✅ |
| `config/npm-audit-exceptions.json` | Zero diff lines; zero occurrences of GHSA-p9q2 in the file (reviewer `git diff` and `grep -c`) | ✅ |
| Single minimatch lockfile entry | One `node_modules/minimatch` entry per lockfile, version 11.0.31 (reviewer grep) | ✅ |
| Other consumers of top-level `brace-expansion` 5.x | The only dependency line requiring `brace-expansion` `^5` in `package-lock.json` is the minimatch entry (reviewer grep) | ✅ |
| `packages/mcp-server` and other package lockfiles | No `node_modules/minimatch` entry (reviewer grep); the gate exits 0 | ✅ |
| Override mirror in lockfiles | The plan records that neither lockfile mirrors `overrides` under `packages[""]`; the diff changes no such block | ✅ |
| `validate_evidence_locations.py` (reviewer run) | No violation output | ✅ |
| Tier classification | `quality-tiers.yml` exists at the root; the diff adds no project, and the existing entries `.` (T4) and `extensions/drm-harness` (T3) cover the changed manifests | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |

## CI Cross-check

No pull request exists for the branch at the reviewed head, so no CI result is relied on. The outcomes below are local evidence at the reviewed head; the artifacts were written at 2026-12-30T19-34, one minute before the head commit time (19:35 UTC), and the head diff contains the brace-expansion alignment that those artifacts exercised.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| NPM Audit Gate, manifest `.` | pass | exit 0, `NPM Audit Gate: PASS` | 73d332ccc4aa12450e7d3198cefe4e37a96403dd | evidence/qa-gates/gate-root.2026-12-30T19-34.md |
| NPM Audit Gate, manifest `extensions/drm-harness` | pass | exit 0, `NPM Audit Gate: PASS` | 73d332ccc4aa12450e7d3198cefe4e37a96403dd | evidence/qa-gates/gate-extension.2026-12-30T19-34.md |
| NPM Audit Gate, manifest `packages/mcp-server` | pass | exit 0, `NPM Audit Gate: PASS` | 73d332ccc4aa12450e7d3198cefe4e37a96403dd | evidence/qa-gates/gate-mcp-server.2026-12-30T19-34.md |
| Root Jest | pass | 98.54% lines, 94.9% branches | 73d332ccc4aa12450e7d3198cefe4e37a96403dd | evidence/qa-gates/jest-final.2026-12-30T19-34.md |
| Extension Jest | pass | 97.73% lines, 95.26% branches | 73d332ccc4aa12450e7d3198cefe4e37a96403dd | evidence/qa-gates/jest-extension-final.2026-12-30T19-34.md |

The CI job `NPM Audit Gate / npm audit (<manifest>)` will run on the pull request; the local gate runs use the CI script, arguments, and npm 11 toolchain.

---

## 8. Gaps and Exceptions

### Identified Gaps

- None blocking. Non-blocking observations are in the code review (CR-1 and CR-2).

### Approved Exceptions

None. No advisory exception was added.

### Removed/Skipped Tests

None removed or skipped by the branch.

### Additional Policy Checks

- Coverage exclusions: none added; no coverage configuration is in the diff. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Evidence append-only: the re-run wrote new timestamped artifacts and left the earlier ones. PASS.
- Absolute paths in evidence: the artifacts record scratch paths as the token `SCRATCH`. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; all evidence is under `<FEATURE>/evidence/<kind>/`. `validate_evidence_locations.py` produced no violation output. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt lists points to check and does not narrow the audit.

## Owner Directive Decisions

No `Owner directives:` block was present in the delegation. No decision file was written.

---

## 9. Summary of Changes

The branch opens issue #1323 and its promotion record, raises the `minimatch` override to `^11.0.25` in the root and extension manifests, and refreshes the lockfiles so `minimatch` resolves to 11.0.31 with its two declared dependencies at `@isaacs/nonrecursive-glob-match` 1.1.14 and `brace-expansion` 5.1.6.

## 10. Compliance Verdict

### Overall Status: ✅ PASS

No blocking finding. The dependency change is minimal, the exceptions file is unchanged, and the audit gate passes for all three manifests with no coverage or test regression.

---

## Appendix A: Test Inventory

No test file added or changed. Existing suites run: root Jest (453 suites), extension Jest (450 suites), and `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py` (15 tests).

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 696130fdb..HEAD
git -C <worktree> diff --numstat 696130fdb..HEAD -- package.json package-lock.json extensions/drm-harness/package.json extensions/drm-harness/package-lock.json config
python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>

# Read from evidence, not run again by the reviewer
npm@11 ci, Invoke-NpmAuditGate.ps1 (three manifests), format:check, lint, typecheck, run-test-suite.sh jest --coverage, run-test-suite.sh jest-extension --coverage
```
