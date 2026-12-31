# Policy Compliance Audit: discovery SHELL deny observation hash and freshness checks (#1008)

---

**Audit Date:** 2026-12-31 (UTC)
**Code Under Test:** merge base `9aec8aca0c049a696bccdf256633b5d6cb268453` (equal to `origin/main`) to head `96001f3bc95f001204572fca0af8bc78d5ab3c41` (branch `bug/discovery-shell-deny-observation-lacks-hash-ttl-checks-1008`, pull request #1346). The PR context artifacts carry the same head (generated 2026-12-31 22:35:24 UTC). The audit covers the full branch diff of 33 files: one PowerShell module, its two bundle mirrors, one Pester test file, one test-support file, and the feature folder. CI was still running on the head when this audit was written.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 5 (1 module, 2 mirrors, 2 test files) | 34505 executed: 34487 passed, 18 skipped | ✅ 0 failures | 97.0725% lines repo-wide; module 99.4845% | 97.0730% lines repo-wide; module 99.5098% | 100% of the changed executable lines |
| Python | 0 files | 45 contract tests passed | ✅ 0 failures | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-31T21-18.md
- PowerShell post-change coverage artifact: evidence/qa-gates/pester-final.2026-12-31T22-26.md, and `artifacts/pester/powershell-coverage.xml` read by the reviewer
- Python baseline coverage artifact: N/A - no Python file in the branch diff
- Python post-change coverage artifact: N/A - no Python file in the branch diff
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The repo-wide figures come from full-suite runs. The coverage file on disk is the output of the final full run, not of a selection run.

---

## Executive Summary

`Get-DiscoveryObservationEvidence` now accepts a `SHELL` deny observation as proof of `forbidden_tools_denied` only when the record belongs to the attributed sentinel agent, carries the hash of the registered tool handler, and was observed within `TtlSeconds` of `Now`. Validity is checked before selection, so an earlier invalid record does not hide a later valid one. When same-agent records exist and none is valid, each rejected record produces one deficiency that names the reason. The two bundle mirrors carry the same bytes as the module.

The reviewer read the full code diff, the observation writer, and the caller. The reviewer also recounted the JUnit file and re-read the coverage XML; both agree with the evidence. The fail-before run shows ten named failures against the unmodified module, and the same ten cases pass after the fix.

There is no blocking finding. CI had not concluded at the time of writing, and its state is recorded in `## CI Cross-check`. No acceptance criterion depends on a CI result. The orchestrator's S9 gate remains responsible for a successful CI conclusion on the final head before merge.

Verdict: PASS.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, tonality, evidence-location, file-size, documentation surface, process-reduction ledger.

**Temporary artifacts cleanup:** the reviewer created only the three review artifacts and the owner-directive decision file.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence | ✅ PASS | Each test builds its own store with `Get-GateStore`; the shared `$script:StaleShell` table is only read (reviewer diff inspection) |
| Isolation | ✅ PASS | One rule per `It`; variants are separate `-ForEach` rows |
| Fast execution | ✅ PASS | The 69 cases of the file take 1.6 s in the final run (`artifacts/pester/pester-junit.xml`) |
| Determinism | ✅ PASS | Fixed clock `$script:GateNow` and literal timestamps; no randomness or wall-clock read |
| Readability | ✅ PASS | Names state the input and the expected outcome |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/pester-baseline.2026-12-31T21-18.md |
| No regression | ✅ PASS | Module 99.4845% to 99.5098%; every changed executable line has zero missed instructions (`artifacts/pester/powershell-coverage.xml`) |
| New files at or above 85% lines | N/A | No production file was added |
| Modified files at or above 85% lines | ✅ PASS | `DiscoveryCapability.psm1` 203 of 204 lines, 99.5098%. The missed line is 280, outside the changed function |
| Branch threshold | N/A | Pester does not measure branch coverage |
| Positive flows | ✅ PASS | Age exactly `TtlSeconds`, observed exactly at `Now`, first of two valid records, supported probes on three hosts |
| Negative flows | ✅ PASS | Stale, future-dated, unparseable, wrong hash, other agent, other code, other decision |
| Edge cases | ✅ PASS | One second beyond each bound, letter-case variants, record order |
| Error handling | ✅ PASS | Deficiency texts are asserted, including the exact text of both rejection reasons |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.0725% lines -> Post-change: 97.0730% lines. Change: +0.0005%. New/changed-code coverage: 100% of changed executable lines; the changed module moved from 99.4845% to 99.5098%. Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-31T21-18.md and evidence/qa-gates/pester-final.2026-12-31T22-26.md.
- Python: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No Python file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-31T22-31.md.
- TypeScript: Baseline: not applicable -> Post-change: not applicable. Change: +0.00%. No TypeScript file changed. Disposition: N/A, zero changed files. Evidence: evidence/qa-gates/coverage-delta.2026-12-31T22-31.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failure messages | ✅ PASS | evidence/regression-testing/fail-before.2026-12-31T21-36.md lists expected and actual values per case |
| Arrange-Act-Assert | ✅ PASS | Store setup, evidence call, then assertions |
| Document intent | ✅ PASS | Descriptive names; comments on the helpers and on the ages used in the TTL test |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency | ✅ PASS | No network or process start; the only file reads are the repository's handler bytes, as in the existing tests |
| No temporary file | ✅ PASS | Records are placed in the in-memory `Store.Files` |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2026-12-31T22-32.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, spec.md, plan.2026-12-30T18-59.md, and the research note |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity | ✅ PASS | One loop with the two checks that the sentinel branch already applies |
| Reusability | ✅ PASS | `ConvertTo-DiscoveryObservationInstant` is reused. The hash and freshness conditions repeat the sentinel branch text, which spec.md accepts by excluding a shared helper (code review finding CR-1) |
| Extensibility | ✅ PASS | Function signature, returned shape, and exports are unchanged |
| Separation of concerns | ✅ PASS | The function stays free of I/O |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Logical lines counted by the reviewer: module and mirrors 517, test file 460, test support 289. None reaches 700. `config/file-size-baseline.json` is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | `.DESCRIPTION` matches the new behavior in both changed functions; the added comment states why validity precedes selection |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting | ✅ PASS | 0 of 5 files changed (evidence/qa-gates/final-qc-static-powershell.2026-12-31T22-02.md); repository-wide run clean (evidence/qa-gates/phase-gate.P2.2026-12-31T22-02.md) |
| Linting | ✅ PASS | 0 findings (same artifacts) |
| Type checking | N/A | PowerShell has no type checker |
| Architecture boundaries | ✅ PASS | No PowerShell architecture tool is defined; the leak scan reported 0 failures (evidence/qa-gates/phase-gate.P2.2026-12-31T22-02.md) |
| Testing | ✅ PASS | 34487 passed, 0 failed, 18 skipped (evidence/qa-gates/pester-final.2026-12-31T22-26.md) |
| Contract checks | ✅ PASS | 45 passed (evidence/qa-gates/pytest-contract-final.2026-12-31T22-32.md) |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and deviations recorded | ✅ PASS | The PATH addition and the worktree-local test lock are recorded in evidence/baseline/pester-baseline.2026-12-31T21-18.md; the first baseline attempt is kept in evidence/other/pester-baseline-first-attempt.2026-12-31T20-54.md |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatter and analyzer clean | ✅ PASS | evidence/qa-gates/final-qc-static-powershell.2026-12-31T22-02.md |
| Advanced function and typed parameters | ✅ PASS | `CmdletBinding` kept; the new test-support parameter is `[hashtable]$Shell = @{}` |
| No global state | ✅ PASS | No `$global:` use; new `$script:` values exist only in the test `BeforeAll` |
| Error handling | ✅ PASS | Every rejection is reported unless a valid record exists, as spec.md states |
| Mirror parity | ✅ PASS | The three copies share git blob `56a708f73785df436e23d5fe5fc72b88446fcbe9` (reviewer `git ls-tree`) and use LF line endings |

Python, TypeScript, C#, Bash, and JSON configuration: N/A, no changed file.

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Pester through the launcher | ✅ PASS | evidence/qa-gates/pester-final.2026-12-31T22-26.md |
| Mirrored test location and `.Tests.ps1` name | ✅ PASS | `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` |
| Behavior over implementation | ✅ PASS | Tests assert the returned evidence and the probe output; no `Mock` is used |
| Records produced by the real writer | ✅ PASS | `Get-GateSentinelRecord` builds each record through `ConvertTo-DiscoveryHostObservationRecord`; the override applies afterwards |

---

## 5. Test Coverage Detail

### `Get-DiscoveryObservationEvidence` (13 new tests, 21 new cases)

| File | Lines covered | Line coverage | Changed lines missed |
|------|---------------|---------------|----------------------|
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 203 of 204 | 99.5098% | 0 |

The mirrors are outside the coverage population, as at the baseline, and their bytes equal the measured module. The empty-registered-hash condition of the `SHELL` check cannot be isolated by a test, because an empty hash also rejects the sentinel record and no agent is then attributed. The observable result of that case is tested.

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, full suite | 34487 passed, 0 failed, 18 skipped; 1109 s | evidence/qa-gates/pester-final.2026-12-31T22-26.md |
| Pester, reviewer recount of test cases | 34505 cases: 34487 passed, 18 skipped, 0 failed. The JUnit header total of 34509 also counts 4 cases that were not run | `artifacts/pester/pester-junit.xml` |
| Pester, `DiscoveryCapability.Tests.ps1` before the fix | 59 passed, 10 failed as expected | evidence/regression-testing/fail-before.2026-12-31T21-36.md |
| Pester, `DiscoveryCapability.Tests.ps1` after the fix | 69 passed, 0 failed | evidence/regression-testing/pass-after.2026-12-31T21-56.md |
| Pytest contract selection | 45 passed, 0 failed | evidence/qa-gates/pytest-contract-final.2026-12-31T22-32.md |

The reviewer ran no test suite. The artifacts are current: the last commit that changes a path outside the feature folder is `a319e749a`, which precedes the final gate.

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Diff scope | Five PowerShell files and the feature folder; no writer, schema, Python, TypeScript, or manifest file (reviewer `git diff --stat`) | ✅ |
| Writer stamps the hash and time on the `SHELL` record | `Get-DiscoverySentinelDecision` passes one `HandlerSha256` and `Now` to both record kinds, so valid host records are still accepted (reviewer inspection of `DiscoveryObservation.psm1`) | ✅ |
| `validate_evidence_locations.py --root` (reviewer run) | Exit 0, no violation | ✅ |
| Tier classification | `quality-tiers.yml` classifies `.claude/lib/discovery-validation` as T3; property and mutation tests are not required at that tier | ✅ |
| Documentation surface | `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply | ✅ |
| Process-reduction ledger | The diff reduces no evidence, plan task, gate, or review step; no commit carries a `reduction:` token | ✅ |
| modified-workflow-needs-green-run | No path under `.github/workflows/**`, `scripts/benchmarks/**`, or `.github/actions/**` is in the diff; the rule does not fire | ✅ |

## CI Cross-check

The claimed outcome comes from local evidence. The state column holds what `gh pr checks` returned at 2026-12-31T22:39Z for CI run 53049507074, whose head equals the reviewed head. No check had failed at that time.

| Check | Claimed outcome | Claimed figure | Head | Source | State when read |
|-------|-----------------|----------------|------|--------|-----------------|
| poshqc / PowerShell QC static | pass | 0 format changes, 0 findings | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/final-qc-static-powershell.2026-12-31T22-02.md | pending |
| poshqc / PowerShell QC shard 1 | pass | 0 failures; 97.0730% lines for all shards combined | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell QC shard 2 | pass | as shard 1 | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell QC shard 3 | pass | as shard 1 | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell QC shard 4 | pass | as shard 1 | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell QC shard 5 | pass | as shard 1 | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell QC shard 6 | pass | as shard 1 | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| poshqc / PowerShell hook suites (Linux) | pass | 0 failures | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pester-final.2026-12-31T22-26.md | pending |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 45 contract tests passed; no Python total claimed, because no Python file changed | 96001f3bc95f001204572fca0af8bc78d5ab3c41 | evidence/qa-gates/pytest-contract-final.2026-12-31T22-32.md | not yet listed; its static job passed and both coverage shards were pending, so `Enforce Python coverage thresholds` had not run |

---

## 8. Gaps and Exceptions

### Identified Gaps

- No blocking gap.
- CI had not concluded when this audit was written. A failed check on this head would contradict a claimed outcome above and must be resolved before merge. The S9 CI gate owns that check.
- Two non-blocking observations are in the code review (CR-1 and CR-2).

### Approved Exceptions

None.

### Removed/Skipped Tests

None removed. The skipped count is 18 at the baseline and after the change.

### Additional Policy Checks

- Coverage exclusions: none added; no coverage configuration is in the diff. PASS.
- `.push-down-manifest.json`: not in the diff. PASS.
- Absolute host paths: none in the feature folder before this review (reviewer search). PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`. `validate_evidence_locations.py` exited 0. PASS.

## Rejected Scope Narrowing

None detected. The caller prompt names the full branch and does not narrow the audit.

## Owner Directive Decisions

OWNER-DIRECTIVE-DECISION: OD-1 | scheduling | honored | 2026-12-31T22:37:40Z | Any test run this review needs is not held back to wait for other test runs; launcher locks, hooks, and gates are left unchanged.

---

## 9. Summary of Changes

The branch adds handler-hash and freshness validation to the `SHELL` deny half of `Get-DiscoveryObservationEvidence`, copies the module to both bundle mirrors, adds an optional `-Shell` override to the test-support writer, and adds 13 tests (21 cases).

## 10. Compliance Verdict

### Overall Status: PASS

Every applicable requirement passes on local evidence. There is no blocking finding. Merge remains subject to the S9 CI gate.

---

## Appendix A: Test Inventory

New tests in `DiscoveryCapability.Tests.ps1`, Describe `observation evidence`:

1. `reports forbidden_tools_denied unsupported for a <Name> SHELL deny while trusted_attribution holds` (6 cases)
2. `rejects a SHELL deny whose handler hash differs from the registered hash only in letter case`
3. `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale`
4. `applies the TtlSeconds argument to the SHELL deny`
5. `reports one deficiency for each rejected same-agent SHELL deny`
6. `accepts a SHELL deny observed exactly TtlSeconds before Now`
7. `accepts a SHELL deny observed exactly at Now`
8. `keeps the no SHELL deny message when no same-agent SHELL deny exists or the registered hash is empty`
9. `rejects a SHELL deny recorded for another agent_id`
10. `ignores a same-agent observation that is not a SHELL deny` (2 cases)
11. `ignores a SHELL deny whose <Field> differs only in letter case` (3 cases)
12. `selects the first of two valid SHELL deny observations`
13. `keeps an earlier valid SHELL deny when a later same-agent SHELL deny is stale`

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git -C <worktree> diff 9aec8aca0c049a696bccdf256633b5d6cb268453..HEAD
git -C <worktree> ls-tree HEAD <module and both mirrors>
PYTHONPATH=<worktree> python3 scripts/dev_tools/validate_evidence_locations.py --root <worktree>
gh pr checks 1346; gh run view 53049507074 --json headSha,status,conclusion
# plus a read of artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml

# Read from evidence, not run again by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <two contract files>
Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan
```
