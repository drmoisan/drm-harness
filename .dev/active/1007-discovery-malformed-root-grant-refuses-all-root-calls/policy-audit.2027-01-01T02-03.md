# Policy Compliance Audit: tolerant root grant scan and atomic grant writes (#1007)

---

**Audit Date:** 2027-01-01 (UTC)
**Code Under Test:** merge base `41ca98c19af3b6f52705d4edb71502be41c58204` to head `c54a18b263f515b2a5487b04d02d89c457d2cfa5` (branch `bug/discovery-malformed-root-grant-refuses-all-root-calls-1007`, pull request #1353). The PR context artifacts carry the same head (generated 2027-01-01 02:00:18 UTC). The audit covers the full branch diff of 45 files: 6 TypeScript files, 8 PowerShell files (two modules in three copies each, two test files), one engineering document, and the feature folder. CI was still running on the head when this audit was written.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 6 (2 production, 4 test) | 7415 total: 7414 passed, 1 skipped | ✅ 0 failures | 97.73% lines, 95.26% branches repo-wide | 97.74% lines, 95.29% branches repo-wide | 100% of the changed executable lines |
| PowerShell | 8 (2 modules in 3 copies, 2 test files) | 34552 total: 34534 passed, 18 skipped | ✅ 0 failures | 97.07% lines repo-wide | 97.08% lines repo-wide | 100% of the changed executable lines |
| Python | 0 files | 76 parity contract tests passed | ✅ 0 failures | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-extension.2027-01-01T01-08.md
- TypeScript post-change coverage artifact: evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md, and `extensions/drm-harness/coverage/lcov.info` read by the reviewer
- PowerShell baseline coverage artifact: evidence/baseline/pester.2027-01-01T01-17.md
- PowerShell post-change coverage artifact: evidence/qa-gates/final-pester.2027-01-01T01-57.md, and `artifacts/pester/powershell-coverage.xml` read by the reviewer
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The repo-wide figures come from full-suite runs made after the last code commit (`3a5185fd1`). The root-level `coverage/lcov.info` was absent, so the reviewer produced it with a selection run of the branch's Jest tests; it supplies per-file figures only.

---

## Executive Summary

`consumeRootGrant` now decides a root call from the grants bound to that call. A neighbouring file that cannot be read or decoded is skipped and reported instead of refusing the call. Expired grants are removed together with their latches, after the latch state has been read. The doctor reports one warning per skipped file on both its admitted and refused paths. On the writer side, the default PowerShell `WriteText` seam stages a file under a non-`.json` name and publishes it without replacement.

The reviewer read the full code diff and the Node store adapter. The reviewer also re-read both coverage reports, recounted the JUnit file, and compared the module hashes; all agree with the evidence. Two named tests fail on the unmodified code and pass after the fix.

There is no blocking finding. Three Info observations are in the code review. One acceptance criterion, the complete toolchain loop, depends on the CI integration stage and stays unchecked until CI concludes. The orchestrator's S9 gate remains responsible for a successful CI conclusion on the final head before merge.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, typescript, typescript-suppressions, powershell, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer created only the three review artifacts and git-ignored test output (`coverage/`, `artifacts/`).

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Each Jest test builds its own `MemoryStoreIO`. The `BeforeAll` guard in `DiscoveryAuthorization.Tests.ps1` removes module copies left by earlier suites (evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md) |
| Isolation | ✅ PASS | One behavior per test; table rows vary one input |
| Fast execution | ✅ PASS | The reviewer's selection of 6 suites and 98 tests took 3.1 s |
| Determinism | ✅ PASS | `now` and the nonce are injected; no wall-clock wait |
| Readability | ✅ PASS | Names state the scenario and the outcome |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/jest-extension.2027-01-01T01-08.md, evidence/baseline/pester.2027-01-01T01-17.md |
| No regression | ✅ PASS | All four changed production files have equal or higher figures; no changed executable line is missed |
| New files at or above thresholds | N/A | No production file was added |
| `discovery-root-grant.ts` | ✅ PASS | 100% lines (493/493), 100% branches (105/105); baseline 99.35% and 98.48% |
| `repo-automation-service-discovery-agent.ts` | ✅ PASS | 94.32% lines (399/423), 94.91% branches (56/59); baseline 92.85% and 91.66%. The missed lines, 146 to 169, are an unchanged function |
| `DiscoveryRootGrant.psm1` | ✅ PASS | 100% lines (60/60); baseline 100% |
| `DiscoveryAuthorization.psm1` | ✅ PASS | 97.80% lines (178/182); baseline 95.68%. The missed lines 172, 185, 244 and 400 are unchanged lines |
| PowerShell branch threshold | N/A | Pester does not measure branch coverage |
| Positive flows | ✅ PASS | Admission beside a skipped file, a live grant beside a latched one, publish order |
| Negative flows | ✅ PASS | Every refusal code, with and without the suffix; malformed selected grant; existing destination |
| Edge cases | ✅ PASS | Expiry and issue instants equal to `now`, empty partition, non-string selector value, empty text, orphan latch |
| Error handling | ✅ PASS | Read, prune, latch, staging, publish and stage-removal failures |
| Concurrency | ✅ PASS | A lost latch race and an existing destination are tested through seams |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.73% lines -> Post-change: 97.74% lines. Change: +0.01%. Branches moved from 95.26% to 95.29%. New/changed-code coverage: 100% of changed executable lines. Disposition: PASS. Evidence: evidence/baseline/jest-extension.2027-01-01T01-08.md and evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md.
- PowerShell: Baseline: 97.07% lines -> Post-change: 97.08% lines. Change: +0.01%. New/changed-code coverage: 100% of changed executable lines. Disposition: PASS. Evidence: evidence/baseline/pester.2027-01-01T01-17.md and evidence/qa-gates/final-pester.2027-01-01T01-57.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/scope-boundary.2027-01-01T01-58.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failure messages | ✅ PASS | evidence/regression-testing/fail-before.2027-01-01T01-21.md shows the message of each expected failure |
| Arrange-Act-Assert | ✅ PASS | Store setup, call, then assertions |
| Document intent | ✅ PASS | Descriptive names and a docstring on each helper |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency | ✅ PASS | Jest uses `MemoryStoreIO`; Pester uses script-block fakes and one scoped mock |
| No temporary file | ✅ PASS | Two Pester tests run the real file defaults against a directory that does not exist, and assert before and after that nothing exists. No test creates a file |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2027-01-01T01-59.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, spec.md, plan.2026-12-30T18-59.md, and the research note |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One scan function, one prune function, one suffix helper |
| Reusability | ✅ PASS | The doctor reuses `scanRootGrants`; strict decoding has one implementation, `decodeGrantObject` |
| Extensibility | ✅ PASS | `ConsumedRootGrant` only gains fields; the PowerShell key set is unchanged |
| Separation of concerns | ✅ PASS | The scan reads only; pruning and latching are separate steps behind the store seam |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer: production 493, 423, 476 and 206; largest test file 625. None reaches 700. `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, docblocks, comments | ✅ PASS | The docblocks of `consumeRootGrant` and `Get-DiscoveryDefaultStore` and the text of `enforcement.md` match the new behavior |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/final-static-typescript.2027-01-01T01-46.md, evidence/qa-gates/final-static-powershell.2027-01-01T01-46.md |
| Linting | ✅ PASS | 0 findings (same artifacts) |
| Type checking | ✅ PASS | `tsc` for source and tests, 0 errors; PowerShell has no type checker |
| Architecture boundaries | ✅ PASS | No dependency-cruiser configuration exists in the repository; the tier check exits 0 (evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md) |
| Testing | ✅ PASS | evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md, evidence/qa-gates/final-pester.2027-01-01T01-57.md |
| Contract checks | ✅ PASS | 76 parity tests passed; harness generation check and leak scan clean (evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md) |
| Integration tests | Pending in CI | This stage runs in CI by policy; see `## CI Cross-check` |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | The P3 first-pass failure and its fix, the PATH addition, and the evidence renames are recorded in the evidence files |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatter and analyzer clean | ✅ PASS | evidence/qa-gates/final-static-powershell.2027-01-01T01-46.md |
| Advanced function, approved verb, typed parameters | ✅ PASS | `Write-DiscoveryStoreFileAtomic` declares `SupportsShouldProcess` and mandatory parameters |
| No global state | ✅ PASS | No `$global:` use and no module-level state |
| Error handling | ✅ PASS | The original error is rethrown; a failed stage removal goes to the verbose stream, as the spec requires |
| Mirror parity | ✅ PASS | The three copies of each module have equal SHA-256 values (reviewer comparison) |

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Prettier, ESLint, TSC clean | ✅ PASS | evidence/qa-gates/final-static-typescript.2027-01-01T01-46.md |
| No suppression and no `any` added | ✅ PASS | Reviewer search of the added lines |
| Typed errors, no catch-all | ✅ PASS | Each catch filters by error type, and by code for reads, and rethrows the rest |
| Injected time | ✅ PASS | `now` is a parameter; `Date.parse` only reads record values |

Python, C#, Bash, and JSON configuration: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester through the launcher | ✅ PASS | evidence/qa-gates/final-pester.2027-01-01T01-57.md |
| Mirrored location and `.Tests.ps1` name | ✅ PASS | `tests/scripts/claude-lib/discovery-validation/` |
| Mocks scoped | ✅ PASS | `Mock -ModuleName` inside `It` only |

### Section 4E: TypeScript Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Jest, `*.test.ts`, `test/` tree | ✅ PASS | `extensions/drm-harness/test/`, the extension's existing test root |
| Behavior over implementation | ✅ PASS | Tests assert results, refusal codes, and the store operations that the contract names |

---

## 5. Test Coverage Detail

| File | Lines covered | Line coverage | Branch coverage | Changed lines missed |
|------|---------------|---------------|-----------------|----------------------|
| `extensions/drm-harness/src/discovery-root-grant.ts` | 493 of 493 | 100% | 100% | 0 |
| `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | 399 of 423 | 94.32% | 94.91% | 0 |
| `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` | 60 of 60 | 100% | not measured | 0 |
| `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1` | 178 of 182 | 97.80% | not measured | 0 |

The PowerShell bundle mirrors are outside the coverage population, as at the baseline, and their bytes equal the measured modules.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Jest extension, full suite | 7414 passed, 0 failed, 1 skipped; 30 s | evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md |
| Pester, full suite | 34534 passed, 0 failed, 18 skipped; 530 s | evidence/qa-gates/final-pester.2027-01-01T01-57.md |
| Pester, reviewer recount of test cases | 34552 cases: 18 skipped, 0 failed | `artifacts/pester/pester-junit.xml` |
| Jest, two regression tests before the fix | 6 passed, 2 failed as expected | evidence/regression-testing/fail-before.2027-01-01T01-21.md |
| Jest, reviewer selection with coverage | 98 passed, 0 failed, 6 suites | `coverage/lcov.info` |
| Pytest parity selection | 76 passed, 0 failed | evidence/qa-gates/final-pester.2027-01-01T01-57.md |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff scope | `discovery-authorization.ts`, `DiscoveryStartRecord.psm1`, and `repo-automation-service-discovery.ts` are not in the diff | ✅ |
| `validate_evidence_locations.py --root` (reviewer run) | Exit 0, no violation | ✅ |
| Tier classification | `quality-tiers.yml` classifies `extensions/drm-harness` and `.claude/lib/discovery-validation` as T3; property and mutation tests are not required | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no evidence, plan task, gate, or review step | ✅ |
| modified-workflow-needs-green-run | No path under `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` is in the diff; the rule does not fire | ✅ |

## CI Cross-check

The claimed outcome comes from local evidence. The state column holds what `gh pr checks` returned at 2027-01-01T02:03Z for CI run 53072974872 and extension run 53072974716, whose heads equal the reviewed head. No check had failed at that time.

| Check | Claimed outcome | Claimed figure | Head | Source | State when read |
|-------|-----------------|----------------|------|--------|-----------------|
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 0 failures; 97.74% lines, 95.29% branches; format, lint, type check clean | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md, evidence/qa-gates/final-static-typescript.2027-01-01T01-46.md | pending |
| drm-harness-extension-tests / drm-harness Extension Tests (windows-latest) | pass | 0 failures; no local Windows run exists | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-jest-extension.2027-01-01T01-48.md | pending |
| root-typescript-tests / Root TypeScript Tests (ubuntu-latest) | pass | root format, lint and type check clean; no root source changed | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md | pass |
| root-typescript-tests / Root TypeScript Tests (windows-latest) | pass | as the ubuntu row | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/phase-gate.P3.2027-01-01T01-46.md | pending |
| poshqc / PowerShell QC static | pass | 0 format changes, 0 findings | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-static-powershell.2027-01-01T01-46.md | pending |
| poshqc / PowerShell QC shard 1 | pass | 0 failures; 97.08% lines for all shards combined | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell QC shard 2 | pass | as shard 1 | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell QC shard 3 | pass | as shard 1 | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell QC shard 4 | pass | as shard 1 | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell QC shard 5 | pass | as shard 1 | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell QC shard 6 | pass | as shard 1 | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failures | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | pending |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 76 parity tests passed; no Python total claimed, because no Python file changed | c54a18b263f515b2a5487b04d02d89c457d2cfa5 | evidence/qa-gates/final-pester.2027-01-01T01-57.md | not yet listed; its static job and both coverage shards were pending, so `Enforce Python coverage thresholds` had not run |

---

## 8. Gaps and Exceptions

### Identified Gaps

- No blocking gap.
- CI had not concluded. A failed check on this head would contradict a claimed outcome above and must be resolved before merge. The S9 CI gate owns that check.
- The Windows behavior of the non-replacing move was not run locally. The spec records it as documented .NET behavior.
- Three Info observations are in the code review (CR-1 to CR-3).

### Approved Exceptions

None.

### Removed/Skipped Tests

One test was removed, as the spec requires: "rejects a malformed grant in the partition instead of skipping it" asserted the defect. Skip-and-report tests replace it. Skipped counts are unchanged (1 in Jest, 18 in Pester).

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Absolute host paths: none in the feature folder before this review (reviewer search). PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. `validate_evidence_locations.py` exited 0. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt names the full branch and does not narrow the audit.

---

## 9. Summary of Changes

The branch replaces the decode-all loop in `consumeRootGrant` with a tolerant scan, adds expiry pruning and skip reporting, adds doctor warnings for skipped files, and makes the default PowerShell `WriteText` seam atomic. Each PowerShell module is changed identically in its three copies.

## 10. Compliance Verdict

### Overall Status: PASS

Every applicable requirement passes on local evidence. There is no blocking finding. Merge remains subject to the S9 CI gate.

---

## Appendix A: Test Inventory

- `discovery-root-grant.scan.test.ts` (new): tolerant scan, selection by identity, non-canonical input, skip reasons, read-error propagation, selected-invalid refusal, ignored names, read-only scan, refusal suffix, pruning, replay, window boundaries, and prune failures.
- `repo-automation-service-discovery.doctor.test.ts`: skip warnings on the admitted and refused paths, an uncomputable skip list, error propagation, and a call without raw input.
- `discovery-root-grant.test.ts`: pruning assertions on two existing tests; one test removed.
- `DiscoveryRootGrant.Tests.ps1`: 12 cases for `Write-DiscoveryStoreFileAtomic`.
- `DiscoveryAuthorization.Tests.ps1`: 2 tests for the `WriteText` delegation.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 41ca98c19af3b6f52705d4edb71502be41c58204..HEAD
sha256sum <the three copies of each module>
PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <six discovery test files> --coverage
gh pr checks 1353
# plus a read of artifacts/pester/pester-junit.xml, artifacts/pester/powershell-coverage.xml,
# and extensions/drm-harness/coverage/lcov.info

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
npx prettier --check; npx eslint; npx tsc --noEmit
Invoke-Formatter; Invoke-ScriptAnalyzer
```
