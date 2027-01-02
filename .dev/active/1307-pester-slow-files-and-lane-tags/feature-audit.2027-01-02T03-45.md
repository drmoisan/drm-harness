# Feature Audit: Pester slow files and lane tags (#1307), re-audit after remediation cycle 2

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main`
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` is at `5435fdaaa661a1fcdec4ca673a41a649bc59a252`)
- **Head branch/commit:** `bug/pester-slow-files-and-lane-tags-1307` (commit `dd3eb14988290d9103a8ca109236e96f292efa84`)
- **Merge base:** `5435fdaaa661a1fcdec4ca673a41a649bc59a252`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: CI run 53230316499 (merge base) and CI run 53242683843 (this head)
- **Feature folder used:** `.dev/active/1307-pester-slow-files-and-lane-tags`
- **Requirements source:** `spec.md`, section `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 187 files. The PR context carries the reviewed head, so it was not refreshed.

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
14. AC-14: the changes of R8 and R9 are present; the `Memo` and `HookReference` suites pass without assertion edits.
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

"Earlier review" means `feature-audit.2027-01-02T00-14.md` or `feature-audit.2027-01-02T02-25.md`. The cases named in those rows passed again in the full local run and in the CI shards of this head.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Reviewer diff of both paths is empty | `git diff origin/main HEAD -- <path>` |  |
| 2 | AC-2 | PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md | `read` | Earlier review |
| 3 | AC-3 | PASS | evidence/other/assertion-identity.2027-01-01T21-51.md; evidence/qa-gates/remediation2-merge-check.2027-01-02T03-04.md | reviewer line comparison of `PoshQcWorkflow.Tests.ps1` with both parents | Shard-step assertions follow the runner of #1370 |
| 4 | AC-4 | PASS | evidence/regression-testing/fail-before-lanes.2027-01-01T21-09.md | `read of the JUnit file` | Earlier review |
| 5 | AC-5 | PASS | TCD-LANES-REPO-FILE | `read of the JUnit file` | Earlier review |
| 6 | AC-6 | PASS | TCD-LANES-SOURCES-CLEAN | `read of the JUnit file` | Earlier review |
| 7 | AC-7 | PASS | AC-4 and AC-6 rows of both files in the JUnit file | `read of the JUnit file` | Earlier review |
| 8 | AC-8 | PASS | WF10 to WF15 | `read of the JUnit file` | Holds against the merged workflow |
| 9 | AC-9 | PASS | CI run 53242683843 | `gh run view 53242683843`; `gh run download 53242683843` | Lane job, aggregator, and CI Required Gate succeeded. The 8 lane files are only in the lane JUnit file. The orchestrator checks the criterion |
| 10 | AC-10 | PASS | DSC cases | `read of the JUnit file` | Earlier review |
| 11 | AC-11 | PASS | ENC cases | `read of the JUnit file` | Earlier review |
| 12 | AC-12 | PASS | MPM cases | `read of the JUnit file` | Earlier review |
| 13 | AC-13 | PASS | NWP cases | `git diff origin/main HEAD -- <path>` | The test file equals the merge base |
| 14 | AC-14 | PASS | evidence/qa-gates/remediation2-phase-gate.P1.2027-01-02T02-59.md | reviewer guard comparison | 4,000 generated suites, 0 differences |
| 15 | AC-15 | PASS | evidence/other/shared-scan-identity.2027-01-01T22-23.md | `read` | Earlier review |
| 16 | AC-16 | PARTIAL | evidence/regression-testing/runtime-before-after.2027-01-01T23-44.md; evidence/regression-testing/remediation-runtime.2027-01-02T02-00.md | `read` | The PR-head figures exist (table below) and must be written to the evidence |
| 17 | AC-17 | FAIL | JUnit files of CI run 53242683843 | `gh run download 53242683843` | Two files of the set are above 60 s (CR-11). R1 permits the residual, so the criterion stays unchecked and does not stop the merge |
| 18 | AC-18 | PASS | evidence/qa-gates/remediation2-merge-check.2027-01-02T03-04.md | `reviewer diff reading` | The merged text states both changes |
| 19 | AC-19 | PASS | evidence/qa-gates/remediation2-coverage-and-scope.2027-01-02T03-31.md | read of `artifacts/pester/powershell-coverage.xml` | Lowest 88.52% |
| 20 | AC-20 | PASS | Shard and lane coverage reports of CI runs 53242683843 and 53230316499 | reviewer per-file comparison of 543 common files | No file is lower. Total 97.32%, against 97.31%. The orchestrator checks the criterion |
| 21 | AC-21 | PASS | evidence/qa-gates/remediation2-final-static-powershell.2027-01-02T03-31.md | `reviewer line count` | Largest file 699 lines |
| 22 | AC-22 | PASS | evidence/qa-gates/remediation2-final-static-powershell.2027-01-02T03-31.md; evidence/qa-gates/remediation2-final-pester.2027-01-02T03-31.md; evidence/qa-gates/remediation2-final-pytest.2027-01-02T03-31.md | `read` |  |
| 23 | AC-23 | UNVERIFIED | none yet | `Invoke-TestCadence.ps1 diagnose and resolve after the merge` | Cannot be verified on the branch. Four shard files of this head are above 60 s, so `OUTLIERS_OK` is not likely with the present runner |
| 24 | AC-24 | PASS | OBS cases | `read of the JUnit file` | Earlier review |

### Times of the outlier file set in CI

Testsuite seconds with coverage. Both runs use the concurrent runner of #1370.

| File | `main`, run 53230316499 | This head, run 53242683843 | Below 60 s |
|---|---|---|---|
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 398.4 | 33.2 | yes |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | 96.6 | 19.4 | yes |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | 135.5 | 27.1 | yes |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | 223.5 | 0.7 | yes |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | 96.4 | 2.0 | yes |
| `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` | 126.4 | 7.1 | yes |
| `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | 82.9 | 91.3 | no |
| `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | 130.2 | 55.8 | yes |
| `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | 108.1 | 42.2 | yes |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | 86.5 | 64.6 | no |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | 35.0 | 6.5 | yes |
| `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` | 75.3 | 35.4 | yes |
| `tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1` | 75.6 | 30.6 | yes |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | 24.0 | 11.4 | yes |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | 75.6 | 42.2 | yes |

Files above 60 s that are not in the set: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` (71.0 s, 97.7 s on `main`) and `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` (61.8 s, 56.7 s on `main`).

`DocsLedgerCommands.UpdateLedger` is not faster than on `main` in these two runs, although its local time fell from 36.1 s to 23.1 s. The follow-up needs to measure it under the concurrent runner.

In CI run 53218578094, with the earlier runner, `DocsLedgerCommands.UpdateLedger` took 41.1 s and `DocsPythonTokens` took 40.4 s. The concurrent runner is the likely cause of the increase, because neither the files nor their modules changed after that run.

### Findings of the previous reviews

| Finding | State |
|---|---|
| CR-1, epic-state guard time | Resolved: 33.2 s in CI |
| CR-2, historical runs time | Resolved: 42.2 s in CI |
| CR-7, CR-8, CR-10 | Resolved |
| CR-9 | Resolved: the run finished with success on this head |
| CR-3, CR-4, CR-5, CR-6 | Open; they do not stop the merge |
| CR-11 (new) | AC-17 residual; follow-up issue needed |

---

## Summary

**Overall Feature Readiness:** PASS, with the residual of AC-17 that R1 permits

**Criteria summary:**
- **PASS:** 21 criteria
- **PARTIAL:** 1 criterion (AC-16)
- **UNVERIFIED:** 1 criterion (AC-23)
- **FAIL:** 1 criterion (AC-17, permitted residual)

**Top gaps preventing PASS:**

1. AC-17: two files take 91.3 s and 64.6 s in CI (CR-11). `diagnose` reports `LANES_OK` for the run.
2. AC-16: the PR-head figures are not yet in the evidence folder.
3. AC-23 can be checked only after the merge.

**Recommended follow-up verification steps:**

1. File the follow-up issue of R1 with the two files of CR-11 and the two further files above 60 s.
2. Run `diagnose` against run 53242683843 and record its output and the per-file times under `evidence/regression-testing/` (AC-16).
3. Complete AC-23 after the merge.

---

## Acceptance Criteria Check-off

The 19 criteria that are checked in `spec.md` are each evaluated as PASS. The reviewer changed no source file. The orchestrator checks the CI-dependent criteria.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 24
- Checked off (delivered): 19
- Remaining (unchecked): 5
- Items remaining: AC-9, AC-16, AC-17, AC-20, AC-23

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 24 | 19 | 5 | Checkbox-backed; no newly checked item |
