# Feature Audit: CI tool install fails without PSGallery (#1368)

**Audit Date:** 2027-01-02
**Reviewer:** feature-review
**Work Mode:** full-bug

## Scope and Baseline

- Base branch: `origin/main`, merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d`.
- Head: `c4608c649995fadc1c808287c071698f17b98462` (pull request #1379).
- Scope: the full branch diff, 37 files.
- Acceptance-criteria source: `spec.md` only.
- Coverage baseline: local fallback (`CI_BASELINE_UNAVAILABLE`), 97.24% repository lines, 88.52% for `PoshQC.psm1`.

## Acceptance Criteria Inventory

`spec.md` holds 18 criteria: AC-1 to AC-6 (module), AC-7 to AC-14 (workflow step), AC-15 to AC-17 (general), and AC-18 (CI-dependent). At review start all 18 were checked; AC-17 and AC-18 were checked in commit `c4608c649` after CI run 53250003215.

## Acceptance Criteria Evaluation

| AC | Verdict | Evidence |
|---|---|---|
| AC-1 | PASS | IG01 |
| AC-2 | PASS | IG02, IG03 |
| AC-3 | PASS | IG04 |
| AC-4 | PASS | IG05 |
| AC-5 | PASS | IG06, IG07, IG08; message formats unchanged in the diff |
| AC-6 | PASS | `cmp` by the reviewer |
| AC-7 | PASS | WF02 |
| AC-8 | PASS | WF04 |
| AC-9 | PASS | WF05 |
| AC-10 | PASS | WF06, WF07 |
| AC-11 | PASS | WF08, WF09 |
| AC-12 | PASS | WF10 |
| AC-13 | PASS | WF11 |
| AC-14 | PASS | WF12, WF13 |
| AC-15 | PASS | Name-status diff under `tests/` shows two added files only; full gate with 0 failures |
| AC-16 | PASS | 60 of 67 lines (89.55%), read from the coverage report; baseline 88.52% |
| AC-17 | PASS | CI run 53250003215: job `poshqc / PowerShell QC static` formatted with a clean tree and reported no analyzer findings, and the `poshqc` test jobs succeeded in the same run |
| AC-18 | PASS | Same run, head `bce1c8b9579149ea3406b7d27de48d70ef1e9d92`: static, shards 1 to 6, integration lane, aggregate, `powershell-reference`, and `powershell-copy` succeeded. Later commits change only the feature folder; the run on the current head (53251543902) is docs-only and skips these jobs, and the S9 gate covers the final head |

### Requirement test inventory

Every `TEST:` row of the plan (R-001 to R-025 and PF-001 to PF-003) names a test that exists and asserts the requirement. PF-003 names the Jest suite `harness workflow inputs (table I)` in `push-down-ci-harness-inputs.test.ts`, which is in the recorded push-down selection. The `NO-TEST:` reasons of R-026 to R-034 hold: they are diff properties, coverage or toolchain measurements, a CI-only observation, or pull request text. R-034 (state the Windows-only gap in the pull request) is met by the "What CI does not prove" section of the pull request body.

## Summary

All 18 criteria pass. No blocking finding remains. The review verdict is `PASS`.

## Acceptance Criteria Check-off

No checkbox was changed by this review. Every PASS criterion is already checked in `spec.md`.

### Acceptance Criteria Status
- Source: `.dev/active/1368-ci-tool-install-fails-without-psgallery/spec.md`
- Total AC items: 18
- Checked off (delivered): 18
- Remaining (unchecked): 0
- Items remaining: none
