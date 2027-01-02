# Feature Audit: Pester slow files and lane tags (#1307), re-audit after remediation cycle 1

---

**Audit Date:** 2027-01-02 (UTC)
**Feature Folder:** `.dev/active/1307-pester-slow-files-and-lane-tags`
**Base Branch:** `main`
**Head Branch:** `bug/pester-slow-files-and-lane-tags-1307`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` is at `5435fdaaa661a1fcdec4ca673a41a649bc59a252`)
- **Head branch/commit:** `bug/pester-slow-files-and-lane-tags-1307` (commit `ec8bbb1368c9d2566300ac4c6ff856f028f50883`)
- **Merge base:** `245f8a0f1548d5aa8d77c482fc7d5117ca318ae1`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff` of the range
  - Feature evidence: `evidence/**` in the feature folder
  - Additional evidence: CI run 53187705660 (merge base) and CI run 53218578094 (head before this cycle)
- **Feature folder used:** `.dev/active/1307-pester-slow-files-and-lane-tags`
- **Requirements source:** `spec.md`, section `## Acceptance Criteria`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only source.
- **Scope note:** full branch diff, 163 files. The PR context carries the reviewed head, so it was not refreshed.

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

"First review" means `feature-audit.2027-01-02T00-14.md`; the files behind those rows did not change in cycle 1.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | Reviewer diff of both paths is empty | `git diff --stat 245f8a0f1 HEAD -- <path>` |  |
| 2 | AC-2 | PASS | evidence/baseline/ci-baseline.2027-01-01T20-28.md | `read` | First review |
| 3 | AC-3 | PASS | evidence/other/assertion-identity.2027-01-01T21-51.md; evidence/other/assertion-identity.2027-01-01T22-23.md | `git diff --name-status e5f524bec HEAD` | Cycle 1 changes no existing suite. CR-8 is a defect in a helper, not a changed assertion |
| 4 | AC-4 | PASS | evidence/regression-testing/fail-before-lanes.2027-01-01T21-09.md | `read of the JUnit file` | First review |
| 5 | AC-5 | PASS | TCD-LANES-REPO-FILE | `read of the JUnit file` | First review |
| 6 | AC-6 | PASS | TCD-LANES-SOURCES-CLEAN | `read of the JUnit file` | First review |
| 7 | AC-7 | PASS | AC-4 and AC-6 rows of both files in the final JUnit file | `read of the JUnit file` | The reviewer's guard comparison covers both files |
| 8 | AC-8 | PASS | WF07 to WF12 | `read of the JUnit file` | Holds on this head. The merge of CR-7 must restore it against the new runner |
| 9 | AC-9 | UNVERIFIED | none for this head | `gh api .../actions/runs?head_sha=<head>` | Awaiting CI. It passed on the head before this cycle |
| 10 | AC-10 | PASS | DSC cases | `read of the JUnit file` | First review |
| 11 | AC-11 | PASS | ENC cases | `read of the JUnit file` | First review |
| 12 | AC-12 | PASS | MPM cases | `read of the JUnit file` | First review |
| 13 | AC-13 | PASS | NWP cases | `read of the JUnit file` | First review |
| 14 | AC-14 | PASS | evidence/qa-gates/remediation-phase-gate.P1.2027-01-02T01-42.md | `reviewer diff reading` | The literal criterion holds. CR-8 shows that the existing suites do not test the order |
| 15 | AC-15 | PASS | evidence/other/shared-scan-identity.2027-01-01T22-23.md | `read` | First review |
| 16 | AC-16 | PARTIAL | evidence/regression-testing/runtime-before-after.2027-01-01T23-44.md; evidence/regression-testing/remediation-runtime.2027-01-02T02-00.md | `read` | Local and baseline figures are complete. The PR-head figures await CI |
| 17 | AC-17 | UNVERIFIED | none for this head | `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <new run>` | Awaiting CI. The local decision input of the executor for the epic-state guard is 65 s, so the result is not certain |
| 18 | AC-18 | PASS | evidence/other/task-check.P2-T5.2027-01-01T21-35.md | `reviewer diff reading` | Holds on this head. All four copies conflict with `main` (CR-7) |
| 19 | AC-19 | PASS | evidence/qa-gates/remediation-coverage-and-scope.2027-01-02T02-00.md | read of `artifacts/pester/powershell-coverage.xml` | Lowest 88.52% |
| 20 | AC-20 | UNVERIFIED | none for this head | `gh run download` | Awaiting CI. It passed on the head before this cycle |
| 21 | AC-21 | PASS | evidence/qa-gates/remediation-final-static-powershell.2027-01-02T02-00.md | `reviewer line count` | Largest file 699 lines |
| 22 | AC-22 | PASS | evidence/qa-gates/remediation-final-static-powershell.2027-01-02T02-00.md; evidence/qa-gates/remediation-final-pester.2027-01-02T02-00.md; evidence/qa-gates/remediation-final-pytest.2027-01-02T02-00.md | `reviewer analyzer and formatter runs over the changed files` |  |
| 23 | AC-23 | UNVERIFIED | none yet | `Invoke-TestCadence.ps1 diagnose and resolve after the merge` | Cannot be verified on the branch |
| 24 | AC-24 | PASS | OBS cases | `read of the JUnit file` | First review |

### Findings of the first review

| Finding | State |
|---|---|
| CR-1, epic-state guard time | Implemented. The output is identical for the committed tree. CR-8 and CR-10 come from this change. CI decides the time |
| CR-2, historical runs time | Implemented, output identical. CI decides the time |
| CR-3, CR-4, CR-5, CR-6 | Open and not blocking |

---

## Summary

**Overall Feature Readiness:** FAIL

**Criteria summary:**
- **PASS:** 19 criteria
- **PARTIAL:** 1 criterion (AC-16)
- **UNVERIFIED:** 4 criteria (AC-9, AC-17, AC-20, AC-23)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. The branch conflicts with `main` in eight files (CR-7).
2. The guard can miss a `Mock` before the hook dot-source (CR-8).
3. No CI run exists for the head (CR-9).

**Recommended follow-up verification steps:**

1. Correct CR-7 and CR-8 as stated in `remediation-inputs.2027-01-02T02-25.md`.
2. Run CI on the new head, then run `diagnose` against that run and record the per-file times.
3. Complete AC-23 after the merge.

---

## Acceptance Criteria Check-off

The 19 criteria that are checked in `spec.md` are each evaluated as PASS. The reviewer changed no source file.

### AC Status Summary

- Source: `spec.md`
- Total AC items: 24
- Checked off (delivered): 19
- Remaining (unchecked): 5
- Items remaining: AC-9, AC-16, AC-17, and AC-20 (awaiting CI), AC-23 (after the merge)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 24 | 19 | 5 | Checkbox-backed; no newly checked item |
