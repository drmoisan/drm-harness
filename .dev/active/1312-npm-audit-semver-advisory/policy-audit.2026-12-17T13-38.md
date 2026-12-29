# Policy Compliance Audit: npm audit semver advisory (#1312)

**Audit Date:** 2026-12-17
**Code Under Test:** merge base `acaac5651` of `main` and reviewed head `d0dc18aab9d8413f63ea9aa3263e6ad371df9725`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 1 (`tests/scripts/ci/NpmAuditGate.Tests.ps1`, test only) | 34447 (full Pester run) | 0 failed, 18 skipped | 97.07% (52015/53586) | 97.07% (52015/53586) | 100.00% (module under test NpmAuditGate.psm1, 161/161; 0 production lines changed) |
| TypeScript | 0 | not run | N/A: zero changed files | N/A | N/A | N/A |
| Python | 0 | not run | N/A: zero changed files | N/A | N/A | N/A |
| C# | 0 | not run | N/A: zero changed files | N/A | N/A | N/A |

JSON data files changed (`config/npm-audit-exceptions.json`, two lockfiles) are not a coverage language.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - out of scope (zero changed TypeScript files)
- TypeScript post-change coverage artifact: N/A - out of scope (zero changed TypeScript files)
- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-17T18-19.md
- PowerShell post-change coverage artifact: evidence/qa-gates/pester-final.2026-12-17T18-36.md (artifacts/pester/powershell-coverage.xml)
- Per-language comparison summary: section 1.2.1 and evidence/qa-gates/coverage-delta.2026-12-17T18-36.md
- PowerShell coverage artifact: `artifacts/pester/powershell-coverage.xml` was produced by the full gate run recorded in `evidence/qa-gates/pester-final.2026-12-17T18-36.md`; the repository-wide figure is read from that final-QC artifact.
- Baseline: `evidence/baseline/pester-baseline.2026-12-17T18-19.md`; comparison in `evidence/qa-gates/coverage-delta.2026-12-17T18-36.md` shows 0.00 delta.
- Vendored push-down exemptions: not applicable; no `.push-down-manifest.json` change and no hand-written exclusion in the diff.

## Rejected Scope Narrowing

None. The caller prompt did not narrow scope.

## Executive Summary

The branch refreshes `semver` in both lockfiles to the patched versions (6.3.2, 7.8.6), empties `config/npm-audit-exceptions.json`, and updates the one Pester test that pinned the exception. No production source changed. Verified findings: none. Overall: FULLY COMPLIANT.

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles
PASS. The single changed test (`NAG-EXC-COMMITTED-FILE`) is deterministic, reads the committed file by path, and asserts validity and zero entries.

### 1.2 Coverage and Scenarios
PASS. No production code changed; line coverage 97.07% repo-wide (threshold 85%), `NpmAuditGate.psm1` 100%, `Invoke-NpmAuditGate.ps1` 90.91% unchanged. Branch coverage is not measured by Pester and no branch threshold applies.

### 1.2.1 Per-Language Coverage Comparison
- PowerShell: Baseline: 97.07% line (from the `Phase 0 baseline` artifact) -> Post-change: 97.07% line. Change: +0.00% line. New/changed-code coverage: 100.00% (module under test NpmAuditGate.psm1, 161/161; 0 production lines changed). Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-17T18-19.md, evidence/qa-gates/pester-final.2026-12-17T18-36.md, evidence/qa-gates/coverage-delta.2026-12-17T18-36.md.

### 1.3 Test Structure and Diagnostics
PASS. The assertion keeps `-Because $result.ErrorDetail`.

### 1.4 External Dependencies and Environment
PASS. No temporary files or network in the changed test.

### 1.5 Policy Audit Requirement
PASS. This artifact.

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes
PASS. Fail-before evidence for both manifests exists under `evidence/regression-testing/`.

### 2.2 Design Principles
PASS. Lockfile refresh only; no `package.json` override added.

### 2.3 Module & File Structure
PASS. No covered file near 700 lines was added or modified (one test file changed by 8 lines).

### 2.4 Naming, Docs, and Comments
PASS. The test title was updated to match its new behavior.

### 2.5 After Making Changes - Toolchain Execution
PASS. `evidence/qa-gates/final-qc-static-powershell.2026-12-17T18-27.md` and the Pester final run are recorded with EXIT_CODE 0.

### 2.6 Summarize and Document
PASS. Plan, evidence, and self-review are present.

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance
Test-only change; static check evidence recorded with exit 0. PASS.

### Section 3D: JSON Configuration Policy Compliance
`config/npm-audit-exceptions.json` parses as `{"version": 1, "exceptions": []}`; the Pester test validates it through `ConvertFrom-NpmAuditException`. Lockfile diffs were inspected: only `version`, `resolved`, and `integrity` lines change. PASS.

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance
PASS. Test lives under `tests/scripts/ci/`, Pester, descriptive ID-prefixed name.

## 5. Test Coverage Detail

### NAG-EXC-COMMITTED-FILE (1 test changed)
Asserts valid file and zero entries. The earlier ordering assertion on `ApprovedAt` and `Expires` was removed together with the entry it applied to.

## 6. Test Execution Metrics

34447 tests, 0 failed, 0 errors, 18 skipped, 34429 passed (same counts as baseline). The host deviation (process-local `python` link) is recorded in the evidence and does not alter repository state.

## 7. Code Quality Checks

- Evidence Location Compliance: no file in the branch diff lies under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; all evidence is under `<FEATURE>/evidence/<kind>/`. PASS.
- Documentation Surface Check: `docs/documentation-estate/docs-profile.json` is absent on the head; not applicable.
- File size: no covered file at or above 700 lines added or modified; `config/file-size-baseline.json` unchanged.
- Tier classification: `quality-tiers.yml` adoption not evidenced as required for this change; not a finding.
- Process-reduction ledger: no reduction of evidence, gates, or review process in the diff.
- Workflow-modification rule: no path under `.github/workflows/**`, `.github/actions/**`, or `scripts/benchmarks/**` changed; `modified-workflow-needs-green-run` does not fire.
- Lockfile verification (reviewer-run, read-only parse): root `package-lock.json` semver entries 6.3.2, 6.3.2, 7.8.6; `extensions/drm-harness/package-lock.json` semver entries 7.8.6 (x4), 6.3.2, 7.8.6; no `package.json` changed.

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| Invoke-NpmAuditGate `.` | pass | 0 vulnerabilities | d0dc18aab | `evidence/qa-gates/gate-root.2026-12-17T18-27.md` (local) |
| Invoke-NpmAuditGate `extensions/drm-harness` | pass | 0 vulnerabilities | d0dc18aab | `evidence/qa-gates/gate-extension.2026-12-17T18-27.md` (local) |
| Invoke-NpmAuditGate `packages/mcp-server` | pass | 0 vulnerabilities | d0dc18aab | `evidence/qa-gates/gate-mcp-server.2026-12-17T18-27.md` (local) |
| Pester full suite | pass | 97.07% line | d0dc18aab | `evidence/qa-gates/pester-final.2026-12-17T18-36.md` (local) |

CI on the pull request runs concurrently and is evaluated by the orchestrator at S9; no result from it is relied on here.

## 8. Gaps and Exceptions

### Identified Gaps
None blocking. The reviewer did not re-run `npm ci` or the gate (network-dependent); the gate outcome rests on the recorded evidence and the reviewer's lockfile parse.

### Approved Exceptions
None. The only prior exception (GHSA-fc5q-39xc-vjpf) is removed.

### Removed/Skipped Tests
None removed. Skipped count (18) unchanged from baseline.

## 9. Summary of Changes

Two lockfiles refreshed, exception list emptied, one Pester test updated, feature-folder documents and evidence added.

## 10. Compliance Verdict

### Overall Status: ✅ FULLY COMPLIANT

### Policy-by-Policy Summary

- General Code Change Policy (Section 2): PASS
- Language-Specific Code Change Policy (Section 3): PASS
- General Unit Test Policy (Section 1): PASS
- Language-Specific Unit Test Policy (Section 4): PASS

### Metrics Summary

PowerShell line coverage 97.07% (threshold 85%); no regression.

### Recommendation

Proceed, subject to the orchestrator's CI green gate.

## Appendix A: Test Inventory

- `tests/scripts/ci/NpmAuditGate.Tests.ps1`: `NAG-EXC-COMMITTED-FILE` (modified).

## Appendix B: Toolchain Commands Reference

```
pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```
