# Policy Compliance Audit: confirmation of a root grant after its latch (#1355)

---

**Audit Date:** 2027-01-01 (UTC)
**Code Under Test:** merge base `aec03726953ad71d9e765cb18b09387110dced05` to head `5d8d3c73ad2a643866ff7b060a6be306c90769fe` (branch `bug/expired-grant-pruning-allows-replay-1355`, no pull request yet). The PR context artifacts carry the same head (generated 2027-01-01 04:13:36 UTC). The audit covers the full branch diff of 33 files: 5 TypeScript files, one engineering document, one promotion record, 5 records of #1007, and the feature folder.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 5 (2 production, 3 test) | 7484 total: 7483 passed, 1 skipped | ✅ 0 failures | 97.75% lines, 95.31% branches repo-wide | 97.75% lines, 95.31% branches repo-wide | 100% of the changed executable lines |
| Python | 0 files | 32 documentation contract tests passed | ✅ 0 failures | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| PowerShell | 0 files | none | N/A | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff | N/A - no PowerShell file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-extension.2027-01-01T04-00.md
- TypeScript post-change coverage artifact: evidence/qa-gates/jest-extension.2027-01-01T04-11.md, and `extensions/drm-harness/coverage/lcov.info` read by the reviewer
- PowerShell baseline coverage artifact: N/A - no PowerShell file in the branch diff
- PowerShell post-change coverage artifact: N/A - no PowerShell file in the branch diff
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The repo-wide figures come from full-suite runs of the `extensions/drm-harness` Jest suite. The final run follows the last code commit (`23f1e9985`).

---

## Executive Summary

`consumeRootGrant` now reads the grant file again after it creates the latch and refuses the call when the file is gone. Together with the existing prune order (grant first, then latch), one grant admits at most one call for every interleaving. No clock value takes part in the guarantee. The doctor names an invalid grant that is bound to its own call.

The reviewer read the full code diff and the Node store adapter, checked the ordering argument against both, repeated the search for other removers, and read the coverage report. All agree with the evidence. Thirteen new tests fail on the unmodified code and pass after the fix; the two new doctor tests do the same.

There is no blocking finding. Five Info observations are in the code review. The orchestrator's S9 gate remains responsible for a successful CI conclusion on the final head before merge.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, typescript, typescript-suppressions, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer created only the three review artifacts and git-ignored test output.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Each test builds its own store; hooks are instance fields |
| Isolation | ✅ PASS | One interleaving or one error path per test |
| Fast execution | ✅ PASS | The exhaustive search took 110 ms (evidence/regression-testing/pass-after-interleaving.2027-01-01T04-05.md) |
| Determinism | ✅ PASS | Fixed instants; no timer, file, process, or random value |
| Readability | ✅ PASS | Names state the scenario and the outcome; helpers carry docstrings |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/jest-extension.2027-01-01T04-00.md |
| No regression | ✅ PASS | evidence/qa-gates/coverage-comparison.2027-01-01T04-11.md; no figure is below the baseline |
| New files at or above thresholds | N/A | No production file was added |
| `discovery-root-grant.ts` | ✅ PASS | 100% lines (516/516), 100% branches (110/110); baseline 100% and 100% |
| `repo-automation-service-discovery-agent.ts` | ✅ PASS | 94.44% lines (408/432), 95% branches (57/60); baseline 94.32% and 94.91%. The missed lines are an unchanged function |
| Positive flows | ✅ PASS | T4, T13 |
| Negative flows | ✅ PASS | T1 to T3, T5 to T7, T15 |
| Edge cases | ✅ PASS | Interrupted prune with and without a latch, message suffix, warning order |
| Error handling | ✅ PASS | Failed confirmation read, failed latch removal with both error kinds |
| Concurrency | ✅ PASS | Named interleavings and the exhaustive search of T14 |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.75% lines -> Post-change: 97.75% lines. Change: +0.00%. Branches stayed at 95.31%. New/changed-code coverage: 100% of changed executable lines. Disposition: PASS. Evidence: evidence/baseline/jest-extension.2027-01-01T04-00.md and evidence/qa-gates/jest-extension.2027-01-01T04-11.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/acceptance-criteria.2027-01-01T04-11.md.
- PowerShell: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No PowerShell file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/acceptance-criteria.2027-01-01T04-11.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failure messages | ✅ PASS | evidence/regression-testing/fail-before-interleaving.2027-01-01T04-00.md shows the outcomes and the violating schedules |
| Arrange-Act-Assert | ✅ PASS | Store and hook setup, call, then assertions |
| Document intent | ✅ PASS | File header and helper docstrings |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency | ✅ PASS | `MemoryStoreIO` and two store classes on the same seam |
| No temporary file | ✅ PASS | Reviewer diff inspection |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2027-01-01T04-12.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md and plan.2026-12-31T22-38.md |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One read and one conditional removal; no grace period |
| Reusability | ✅ PASS | The refusal helper, skipped suffix, and warning text are reused |
| Extensibility | ✅ PASS | No exported signature changed |
| Separation of concerns | ✅ PASS | All store access goes through the injected seam |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer: 516, 432, 603, 629 and 308. None reaches 700. `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, docblocks, comments | ✅ PASS | The docblocks and the text of `enforcement.md` match the new behavior |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | evidence/qa-gates/static-typescript.2027-01-01T04-10.md |
| Linting | ✅ PASS | 822 files, 0 findings (same artifact) |
| Type checking | ✅ PASS | 0 errors (same artifact) |
| Architecture boundaries | N/A | The repository has no dependency-cruiser configuration (evidence/qa-gates/phase-gate.P1.2027-01-01T04-06.md) |
| Testing | ✅ PASS | evidence/qa-gates/jest-extension.2027-01-01T04-11.md |
| Contract checks | ✅ PASS | 32 documentation contract tests passed (evidence/other/task-check.P1-T5.2027-01-01T04-06.md) |
| Integration tests | Pending in CI | This stage runs in CI by policy; see `## CI Cross-check` |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | The plan states the design, the assumptions, and the limits; queue timeouts are recorded in the evidence |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3E: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Prettier, ESLint, TSC clean | ✅ PASS | evidence/qa-gates/static-typescript.2027-01-01T04-10.md |
| No suppression and no `any` added | ✅ PASS | Reviewer search of the added lines |
| Typed errors, no catch-all | ✅ PASS | The new catch tolerates `DiscoveryAuthorityError` only and rethrows the rest |
| Injected time | ✅ PASS | No clock was added |

Python, PowerShell, C#, Bash, and JSON configuration: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4E: TypeScript Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Jest, `*.test.ts`, `test/` tree | ✅ PASS | `extensions/drm-harness/test/`, the extension's existing test root |
| Behavior over implementation | ✅ PASS | Tests assert outcomes, refusal codes, and the store order that is the contract |

---

## 5. Test Coverage Detail

| File | Lines covered | Line coverage | Branch coverage | Changed lines missed |
|------|---------------|---------------|-----------------|----------------------|
| `extensions/drm-harness/src/discovery-root-grant.ts` | 516 of 516 | 100% | 100% | 0 |
| `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts` | 408 of 432 | 94.44% | 95% | 0 |

Both files also meet their configured thresholds of 90% lines and 75% branches in `extensions/drm-harness/jest.discovery-coverage.json`.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Jest extension, full suite | 7483 passed, 0 failed, 1 skipped; 30.6 s reported by Jest | evidence/qa-gates/jest-extension.2027-01-01T04-11.md |
| Jest, interleaving tests before the fix | 13 failed as expected, 1 passed | evidence/regression-testing/fail-before-interleaving.2027-01-01T04-00.md |
| Jest, doctor tests before the fix | 2 failed as expected, 12 passed | evidence/regression-testing/fail-before-doctor.2027-01-01T04-01.md |
| Pytest, documentation contracts | 32 passed, 0 failed | evidence/other/task-check.P1-T5.2027-01-01T04-06.md |
| Jest, reviewer selection with coverage | 138 passed, 0 failed, 9 suites; 4.4 s | `coverage/lcov.info` (per-file figures only) |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff scope | Code paths equal the Write Set of the plan; the other paths are records | ✅ |
| `validate_evidence_locations.py --root` (reviewer run) | Exit 0, no violation | ✅ |
| Trial merge with `origin/main` at `dfceb57c3` | No conflict | ✅ |
| Tier classification | `quality-tiers.yml` classifies `extensions/drm-harness` as T3; property and mutation tests are not required | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no evidence, plan task, gate, or review step | ✅ |
| modified-workflow-needs-green-run | No path under `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` is in the diff; the rule does not fire | ✅ |

## CI Cross-check

The claimed outcome comes from local evidence. No CI run exists for this head, because the branch has no pull request.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest) | pass | 0 failures; 97.75% lines, 95.31% branches; format, lint, type check clean | 5d8d3c73ad2a643866ff7b060a6be306c90769fe | evidence/qa-gates/jest-extension.2027-01-01T04-11.md, evidence/qa-gates/static-typescript.2027-01-01T04-10.md |
| drm-harness-extension-tests / drm-harness Extension Tests (windows-latest) | pass | 0 failures; no local Windows run exists | 5d8d3c73ad2a643866ff7b060a6be306c90769fe | evidence/qa-gates/jest-extension.2027-01-01T04-11.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 32 documentation contract tests passed; no Python total claimed, because no Python file changed | 5d8d3c73ad2a643866ff7b060a6be306c90769fe | evidence/other/task-check.P1-T5.2027-01-01T04-06.md |

---

## 8. Gaps and Exceptions

### Identified Gaps

- No blocking gap.
- CI has not run on the head. A failed check would contradict a claimed outcome above and must be resolved before merge. The S9 CI gate owns that check.
- The Windows delete behavior was not run locally. The plan records it as documented behavior.
- Five Info observations are in the code review (CR-1 to CR-5).

### Approved Exceptions

None.

### Removed/Skipped Tests

No test was removed. One assertion in `discovery-root-grant.scan.test.ts` was limited to the operations before the latch, because the confirmation adds a later read. The skipped count is unchanged (1).

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Absolute host paths: none in the feature folder or the carried #1007 records (reviewer search). PASS.
- Carried #1007 record: its `spec.md` checks off one CI-dependent criterion. Pull request #1353 is merged, and its checks show 35 passed, 6 skipped, and none failed. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. `validate_evidence_locations.py` exited 0. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt names the full branch and does not narrow the audit.

---

## 9. Summary of Changes

The branch adds a confirmation read to `consumeRootGrant`, adds the invalid grant of the doctor call to the doctor's warnings, documents both in `enforcement.md`, and adds 16 tests. It also carries the closing review records of #1007.

## 10. Compliance Verdict

### Overall Status: PASS

Every applicable requirement passes on local evidence. There is no blocking finding. Merge remains subject to the S9 CI gate.

---

## Appendix A: Test Inventory

- `discovery-root-grant.interleaving.test.ts` (new): 14 tests for the reported interleaving, its neighbours, the confirmation error paths, and the exhaustive search.
- `repo-automation-service-discovery.doctor.test.ts`: 2 tests for the doctor's own invalid grant.
- `discovery-root-grant.scan.test.ts`: one assertion adjusted.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff aec03726953ad71d9e765cb18b09387110dced05..HEAD
git -C <worktree> merge-tree --write-tree origin/main HEAD
PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <nine discovery test files> --coverage
gh pr checks 1353
# plus a read of extensions/drm-harness/coverage/lcov.info

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
npx prettier --check; npm run lint; npm run typecheck
```
