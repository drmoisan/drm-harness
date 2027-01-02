# Feature Audit: Pester slow files and lane tags (#1307)

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main`
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` is at `33276909de457bf6c5f9412f8905c5af7d8ddaec`)
- **Head branch/commit:** `bug/pester-slow-files-and-lane-tags-1307` (commit `e5f524bec8c8c994fa8be3ff38353a0d4cd4d403`)
- **Merge base:** `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: CI run 53218578094 (pull request #1372, same head) and CI run 53187705660 (merge base)
- **Feature folder used:** `.dev/active/1307-pester-slow-files-and-lane-tags`
- **Requirements source:** `spec.md`, section `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 129 files. The PR context carries the reviewed head, so it was not refreshed.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — only source

### Acceptance criteria

The numbers follow the order in `spec.md`; the texts are shortened.

1. AC-1: `config/test-cadence.json` and `config/test-execution-policy.json` are byte-identical to the merge base.
2. AC-2: the `Phase 0 baseline` is the usable CI merge-base evidence.
3. AC-3: no assertion is removed, weakened, or reworded, and moved cases are recorded.
4. AC-4: classifier cases for parsed tags and tag-like text; copies identical.
5. AC-5: the two false-positive files are in no lane.
6. AC-6: the three tagged blocks exist only in their integration files.
7. AC-7: the parity and module-loading blocks exist only in the new integration file; both files pass the guard.
8. AC-8: `PoshQcWorkflow.Tests.ps1` asserts the lane wiring.
9. AC-9: PR-head run: lane job, aggregator, and required gate are green; lane files only in the lane JUnit.
10. AC-10: the schema set cache.
11. AC-11: the string escape by literal runs.
12. AC-12: the mergeable-path memo.
13. AC-13: the lexer path; `DocsPythonTokens.Tests.ps1` unchanged.
14. AC-14: the changes of R8 and R9 are present.
15. AC-15: one scan and one parse per file in the two enforcement guards.
16. AC-16: before-and-after times are recorded for every file.
17. AC-17: `LANES_OK`, and each outlier file in the shards is below 60 s in the PR-head run.
18. AC-18: the brief copies are identical and state the changed facts.
19. AC-19: each changed production PowerShell file has at least 85% line coverage.
20. AC-20: no lower per-file coverage in the PR-head merged report.
21. AC-21: no new leak finding, allowlist unchanged, no file crosses 700 lines.
22. AC-22: the toolchain passes in one clean pass.
23. AC-23: post-merge `OUTLIERS_OK` and the measured tier on `main`.
24. AC-24: the aggregate planner cases read the shared row observations.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Reviewer `git diff --quiet` on both paths | `git diff --quiet 245f8a0f1..HEAD -- <path>` |  |
| 2 | AC-2 | PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md | `read` | Run 53187705660, reason `CI_BASELINE_OK` |
| 3 | AC-3 | PASS | evidence/other/assertion-identity.2027-01-01T21-51.md; evidence/other/assertion-identity.2027-01-01T22-23.md | reviewer comparison of all `Should` lines | Three lines of `PoshQcWorkflow.Tests.ps1` were replaced by stricter ones, as AC-8 requires |
| 4 | AC-4 | PASS | evidence/regression-testing/fail-before-lanes.2027-01-01T21-09.md; evidence/qa-gates/final-pester.2027-01-01T23-44.md | `read of the JUnit file` | 9 tag forms, 5 not-a-tag cases, 1 fallback |
| 5 | AC-5 | PASS | TCD-LANES-REPO-FILE; reviewer run of both classifier versions | `scratch comparison` | Neither file was edited for the result; the second gained cases |
| 6 | AC-6 | PASS | TCD-LANES-SOURCES-CLEAN; branch diff | `reviewer diff reading` |  |
| 7 | AC-7 | PASS | AC-4 and AC-6 rows of both files in the final JUnit file | `read of the JUnit file` | Only header comments differ from the original code |
| 8 | AC-8 | PASS | WF07 to WF12 | `read of the JUnit file` |  |
| 9 | AC-9 | PASS | CI run 53218578094 | `gh pr checks 1372; read of the seven JUnit files` | 8 lane files in the lane job, none in a shard. Check-off belongs to the orchestrator at S9 |
| 10 | AC-10 | PASS | DSC cases; evidence/regression-testing/fail-before-caches.2027-01-01T22-27.md | `read; scratch comparison` | Composed set identical to the merge base |
| 11 | AC-11 | PASS | ENC cases | `read; scratch comparison` | 1,709 values identical to the merge base |
| 12 | AC-12 | PASS | MPM cases | `read` |  |
| 13 | AC-13 | PASS | NWP cases | `git diff --quiet; scratch comparison` | 371,551 tokens identical to the merge base |
| 14 | AC-14 | PASS | BC, SS, EDGE, and HANDLER cases; evidence/qa-gates/phase-gate.P3.2027-01-01T22-25.md | `reviewer diff reading` | The Memo and HookReference suites are not in the diff |
| 15 | AC-15 | PASS | evidence/other/shared-scan-identity.2027-01-01T22-23.md | `reviewer diff reading` |  |
| 16 | AC-16 | PARTIAL | evidence/regression-testing/runtime-before-after.2027-01-01T23-44.md | `read` | The local and baseline figures are complete. The PR-head column still reads `pending CI`; the figures now exist in run 53218578094. The orchestrator records them at S9. Not blocking |
| 17 | AC-17 | FAIL | CI run 53218578094; `diagnose` exit 1, `DIAGNOSTIC_OUTLIER` | `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId 53218578094` | `LANES_OK` holds. Two files are above the limit: the epic-state guard (330.2 s) and `BlastRadius.HistoricalRuns` (61.2 s) |
| 18 | AC-18 | PASS | evidence/other/task-check.P2-T5.2027-01-01T21-35.md; evidence/qa-gates/final-pytest.2027-01-01T23-44.md | `reviewer diff reading` | Four copies |
| 19 | AC-19 | PASS | evidence/qa-gates/coverage-and-scope.2027-01-01T23-44.md | read of `artifacts/pester/powershell-coverage.xml` | Lowest 88.52% |
| 20 | AC-20 | PASS | Merged reports of runs 53187705660 and 53218578094 | `gh run download; comparison of 544 files` | No file is lower. Check-off belongs to the orchestrator at S9 |
| 21 | AC-21 | PASS | evidence/qa-gates/final-static-powershell.2027-01-01T23-44.md | `reviewer line count` | Largest file 699 lines |
| 22 | AC-22 | PASS | evidence/qa-gates/final-pester.2027-01-01T23-44.md; evidence/qa-gates/final-pytest.2027-01-01T23-44.md; evidence/qa-gates/final-static-powershell.2027-01-01T23-44.md; evidence/qa-gates/final-static-python.2027-01-01T23-44.md | `reviewer analyzer and formatter runs over the changed files` |  |
| 23 | AC-23 | UNVERIFIED | none yet | `Invoke-TestCadence.ps1 diagnose and resolve after the merge` | Cannot be verified on the branch. With the two present outliers it would not pass |
| 24 | AC-24 | PASS | OBS cases; evidence/regression-testing/aggregate-cases-alone.2027-01-01T22-23.md | `reviewer diff reading` | Both twins are at 43.9 s in CI |

### Testsuite seconds in CI

| File | Baseline run 53187705660 | PR-head run 53218578094 |
|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 333.5 | 330.2 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 255.0 | 13.9 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 113.2 | 24.9 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 126.1 | 0.2 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 62.0 | 2.3 |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 113.6 | 2.2 |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 110.5 | 41.1 |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 108.8 | 35.9 |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 99.3 | 61.2 |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 86.3 | 40.4 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 75.6 | 12.5 |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 71.0 | 25.0 |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 49.1 | 27.9 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 17.9 | 20.9 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 83.8 | 43.9 |
| `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1 (now in the lane job)` | 67.4 | 53.6 |

---

## Summary

**Overall Feature Readiness:** FAIL

**Criteria summary:**
- **PASS:** 21 criteria
- **PARTIAL:** 1 criterion (AC-16)
- **UNVERIFIED:** 1 criterion (AC-23)
- **FAIL:** 1 criterion (AC-17)

**Top gaps preventing PASS:**

1. `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` is at 330.2 s, almost unchanged from the baseline.
2. `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` is at 61.2 s, 1.2 s above the limit.

The spec allows a residual to be recorded as a follow-up issue with the criterion unchecked. The reviewer still reports both as blocking: the criterion is required, the diagnostic that the item was opened for still fails, and both causes can be corrected on the branch.

**Recommended follow-up verification steps:**

1. Correct both files as stated in `remediation-inputs.2027-01-02T00-14.md`.
2. Run `diagnose -Suite pester -RunId` against the new PR-head run, and record the output and the per-file times under `evidence/regression-testing/`.
3. Complete AC-23 after the merge.

---

## Acceptance Criteria Check-off

The 19 criteria that the executor checked are each evaluated as PASS. The reviewer changed no source file. AC-9 and AC-20 pass in CI, but the item orchestrator owns the check-off of CI-dependent criteria at S9, and the remediation will create a new head.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 24
- Checked off (delivered): 19
- Remaining (unchecked): 5
- Items remaining: AC-9 and AC-20 (pass in CI, check-off at S9), AC-16 (PR-head figures to be recorded), AC-17 (not met), AC-23 (after the merge)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 24 | 19 | 5 | Checkbox-backed; no newly checked item |
