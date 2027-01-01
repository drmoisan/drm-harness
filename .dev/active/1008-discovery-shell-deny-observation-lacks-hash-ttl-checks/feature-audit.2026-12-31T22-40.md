# Feature Audit: discovery SHELL deny observation hash and freshness checks (#1008)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks`
**Base Branch:** `main`
**Head Branch:** `bug/discovery-shell-deny-observation-lacks-hash-ttl-checks-1008`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `9aec8aca0c049a696bccdf256633b5d6cb268453`)
- **Head branch/commit:** `bug/discovery-shell-deny-observation-lacks-hash-ttl-checks-1008` (commit `96001f3bc95f001204572fca0af8bc78d5ab3c41`)
- **Merge base:** `9aec8aca0c049a696bccdf256633b5d6cb268453`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: `artifacts/pester/pester-junit.xml` and `artifacts/pester/powershell-coverage.xml`
- **Feature folder used:** `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks`
- **Requirements source:** `spec.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 33 files. The PR context artifacts carry the reviewed head, so they were not refreshed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

1. `Get-DiscoveryObservationEvidence` in `.claude/lib/discovery-validation/DiscoveryCapability.psm1` accepts a `SHELL` deny observation only when it has the same `agent_id` as the accepted sentinel observation, a `handler_sha256` equal (case-sensitive) to the non-empty registered tool handler hash, and an `observed_at` that parses, is not later than `Now`, and is no older than `TtlSeconds` (inclusive).
2. A stale, future-dated, unparseable, or wrong-hash `SHELL` deny record yields `forbidden_tools_denied` false with a deficiency naming the reason (reusing the sentinel branch phrases "hash differs" and "is stale"), and the probe status is unsupported; `trusted_attribution` is unaffected.
3. An invalid `SHELL` deny record earlier in the observation list does not mask a later valid one; `Get-DiscoveryObservationEvidence` returns `ForbiddenDenied` true with the valid record as `ShellRef`.
4. The existing message "no SHELL deny observation from the attributed sentinel agent was recorded" is preserved when no same-agent `SHELL` deny record exists.
5. Fresh, matching observations still produce a supported probe (regression).
6. The mirrors `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` and `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` are byte-identical with the source, and the existing contract tests `DiscoveryValidation.Manifest.Tests.ps1` and `test_discovery_publication_contracts.py` pass.
7. New Pester tests in `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` cover stale, wrong-hash, and future-dated `SHELL` deny records using in-memory records produced through the test-support writer (`DiscoveryGate.TestSupport.ps1`, with an optional `-Shell` override parameter on `Add-GateSentinelObservation`), with fail-before evidence recorded under the feature `evidence/regression-testing/` folder; no temporary files are created.
8. PowerShell line coverage of the changed module meets the 85% threshold with no drop against the Phase 0 baseline, and `DiscoveryCapability.psm1` stays at or below 700 lines.
9. No writer, schema, Python, TypeScript, or manifest change is made, and the other suites that import the module or support file (`DiscoverySentinelConsumption.Contract.Tests.ps1`, the claude/codex/copilot `discovery-capability.Tests.ps1` hook suites, `Test-DiscoveryHostCapability.Entry.Tests.ps1`) continue to pass.
10. Full PowerShell toolchain pass completed (format, lint, test).

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | Acceptance conditions of a `SHELL` deny | PASS | Module lines 217-232; tests for agent, hash, letter case, parse, and both time bounds in evidence/regression-testing/pass-after.2026-12-31T21-56.md | `git diff <merge-base>..HEAD -- .claude` | The empty-hash condition was confirmed by reading the code. An empty hash also rejects the sentinel record, so the condition cannot be tested in isolation |
| 2 | Reason named, probe unsupported, attribution unaffected | PASS | Six-row table test in evidence/regression-testing/pass-after.2026-12-31T21-56.md | launcher `pester` run, read from evidence | Each row asserts status, both controls, and the finding text |
| 3 | No masking of a later valid record | PASS | `accepts a later valid SHELL deny when an earlier same-agent SHELL deny is stale` | launcher `pester` run, read from evidence | The test also asserts the list order, so it cannot pass by accident of ordering |
| 4 | Existing no-record message preserved | PASS | Exact-text assertions in `Assert-NoShellRecord` and in the no-record test | launcher `pester` run, read from evidence | |
| 5 | Fresh observations stay supported | PASS | Supported-host cases in `DiscoveryCapability.Tests.ps1` and three hook suites, 0 failures in evidence/qa-gates/pester-final.2026-12-31T22-26.md | read of `artifacts/pester/pester-junit.xml` | |
| 6 | Mirrors identical, contract tests pass | PASS | One git blob for the three copies; evidence/qa-gates/pytest-contract-final.2026-12-31T22-32.md | `git ls-tree HEAD <three paths>` | `DiscoveryValidation.Manifest.Tests.ps1`: 4 cases, 0 failures |
| 7 | New tests, fail-before evidence, no temporary file | PASS | evidence/regression-testing/fail-before.2026-12-31T21-36.md | `git diff <merge-base>..HEAD -- tests` | Ten named failures before the fix |
| 8 | Coverage and size | PASS | 99.5098% against 99.4845% at the baseline; 517 lines | read of `artifacts/pester/powershell-coverage.xml`; logical line count | |
| 9 | No out-of-scope change; other suites pass | PASS | Diff file list; all named suites report 0 failures in the final run | `git diff --stat <merge-base>..HEAD` | |
| 10 | Full PowerShell toolchain pass | PASS | evidence/qa-gates/final-qc-static-powershell.2026-12-31T22-02.md and evidence/qa-gates/pester-final.2026-12-31T22-26.md | read from evidence | 0 format changes, 0 findings, 0 failures |

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 10 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm that CI concludes with success on the final pull request head before merge (S9 CI gate).

---

## Acceptance Criteria Check-off

All ten criteria were already checked in `spec.md` by the executor. The reviewer evaluated each one as PASS and made no change to the source file.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 10
- Checked off (delivered): 10
- Remaining (unchecked): 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 10 | 10 | 0 | Checkbox-backed; no newly checked item |
