# Feature Audit: CI tool install fails without PSGallery (#1368)

**Audit Date:** 2027-01-02
**Reviewer:** feature-review
**Work Mode:** full-bug

## Scope and Baseline

- Base branch: `origin/main`, merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d`.
- Head: `69268597486a01efa37abf88c97fe80b803ed18f`.
- Scope: the full branch diff, 32 files.
- Acceptance-criteria source: `spec.md` only.
- Coverage baseline: local fallback (`CI_BASELINE_UNAVAILABLE`), 97.24% repository lines, 88.52% for `PoshQC.psm1`.

## Acceptance Criteria Inventory

`spec.md` holds 18 criteria: AC-1 to AC-6 (module), AC-7 to AC-14 (workflow step), AC-15 to AC-17 (general), and AC-18 (CI-dependent). At review start AC-1 to AC-16 were checked and AC-17 and AC-18 were unchecked.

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
| AC-17 | UNVERIFIED | Format, analyze, and test are clean for every changed PowerShell file and the full Pester gate passes. The criterion is held unchecked by the recorded main-session decision until the CI job `poshqc / PowerShell QC static` runs; no such run exists. |
| AC-18 | UNVERIFIED | CI-dependent; no pull request or CI run exists for the head. |

### Requirement test inventory

Every `TEST:` row of the plan (R-001 to R-025 and PF-001 to PF-003) names a test that exists and asserts the requirement. PF-003 names the Jest suite `harness workflow inputs (table I)` in `push-down-ci-harness-inputs.test.ts`, which is in the recorded push-down selection. The `NO-TEST:` reasons of R-026 to R-034 hold: they are diff properties, coverage or toolchain measurements, a CI-only observation, or pull request text. R-034 (state the Windows-only gap in the pull request) remains to be done when the pull request is written.

## Summary

16 criteria pass. AC-17 and AC-18 await CI. No criterion is unmet by the code. The review verdict is `AWAITING_CI`.

## Acceptance Criteria Check-off

No checkbox was changed. Every PASS criterion was already checked in `spec.md`; AC-17 and AC-18 stay unchecked.

### Acceptance Criteria Status
- Source: `.dev/active/1368-ci-tool-install-fails-without-psgallery/spec.md`
- Total AC items: 18
- Checked off (delivered): 16
- Remaining (unchecked): 2
- Items remaining: AC-17 (toolchain completes clean in a single pass); AC-18 (Windows `poshqc` jobs, `powershell-reference`, and `powershell-copy` succeed on the pull request head)
