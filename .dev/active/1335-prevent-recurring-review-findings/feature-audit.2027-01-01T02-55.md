# Feature Audit: Prevent recurring review findings (Issue #1335)

---

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1335-prevent-recurring-review-findings`
**Base Branch:** `main`
**Head Branch:** `feature/prevent-recurring-review-findings-1335`
**Work Mode:** `full-feature`
**Audit Type:** New acceptance review after the merge of `origin/main`

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, commit `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`)
- **Head branch/commit:** `feature/prevent-recurring-review-findings-1335` (commit `651674c511f9308c63a4aee7eec92b12c6ef9431`)
- **Merge base:** `63bd5c69db1142bf45ee8a3924a0d01cccce8a6d`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt` and `git diff`
  - Feature evidence: `.dev/active/1335-prevent-recurring-review-findings/evidence/`
  - Additional evidence: `.dev/active/1335-prevent-recurring-review-findings/evidence/qa-gates/review-rerun.2027-01-01T02-55.md`
- **Feature folder used:** `.dev/active/1335-prevent-recurring-review-findings`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-feature`.
- **Scope note:** Full branch diff. The PR context artifacts name the reviewed head.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1335-prevent-recurring-review-findings/spec.md` — criteria 1 to 13
- `.dev/active/1335-prevent-recurring-review-findings/user-story.md` — criteria 14 to 18

### Acceptance criteria

1. AC-1: Classifier tests cover blocking, non-blocking, malformed, and older-format input, block splitting, PASS files, the date fallback, and each correction R1 to R7.
2. AC-2: Tests show that carried findings are merged as defined, that the same identifier with a different title stays separate, that two generic titles with different descriptions stay separate, and that output is identical for the same input supplied in a different file order.
3. AC-3: Entry-script tests cover the default root, report and sample output, and exit code 0 and each stated error condition.
4. AC-4: `review-finding-report.md` is committed, is the output of the committed classifier, and contains every item listed under Report.
5. AC-5: The holdout sample meets the size, seed, exclusion, and labelling-order rules under Sampling check, its evidence is committed, and the report shows the measured agreement beside each cause's count.
6. AC-6: Both `orchestrate` skills run the tier check inside the existing staging step, directly after `git add -A`, with the skip and failure table, and contract tests pin the command and the skip condition.
7. AC-7: The tier check tests fail the recorded `.claude/lib/agent-memory` example with QT008 and pass it when the entry is present.
8. AC-8: Both `atomic-plan-contract` skills contain rows P2 and P3 at the stated insertion points, contract tests pin both rows, the `Final-phase self-review` bullet is unedited, and the ledger chain suite passes.
9. AC-9: The duplicate `Output Summary:` paragraph is deleted from both `atomic-plan-contract` skills, and the measured byte change of each skill file is reported, with any net increase stated as an increase.
10. AC-10: Each edited skill file is byte-identical to its bundle copy.
11. AC-11: The branch diff from the merge base contains no change to the `feature-review` or `feature-reviewer` agents, `scripts/harness-generation/sources/agents/feature-review.json`, the `feature-review-workflow` skills, the templates under `extensions/drm-harness/resources/templates/policy_audit/`, or the `*feature-review-coverage*` hooks, in any runtime or bundle copy.
12. AC-12: The final local QA loop passes for PowerShell and Python, and the new PowerShell files meet the line coverage threshold.
13. AC-13 (CI-dependent): All required CI checks pass on the PR head.
14. A committed analysis reports finding counts by cause and period, with waits separated from rework and with method, limits, and measured holdout agreement stated.
15. Each selected cause names its frequency and the prevention added for it, and hand-grouped frequencies are identified as such and kept separate from classifier totals.
16. The tier check has a test that fails on the recorded example of the finding and a test that passes on the corrected form.
17. Independent feature review and its blocking criteria are unchanged.
18. Added instruction text is offset by the removed duplicate paragraph where possible, and the measured net change is reported.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | RF-BLOCKING, RF-NOT-BLOCKING, RF-MALFORMED, RF-SPLIT, RF-SECTION, RF-PASS, RF-DATE, RF-R1 to RF-R5, RF-FINDING-TEST (R6), and RF-R7; review-rerun.2027-01-01T02-55.md | launcher `pester -TestPath` |  |
| 2 | AC-2 | PASS | RF-R7-FILE, RF-R7-ACROSS, RF-R7-GENERIC, RF-STABLE | launcher `pester -TestPath` |  |
| 3 | AC-3 | PASS | RE-DEFAULT-ROOT, RE-REPORT, RE-SAMPLE, RE-EMPTY, RE-ERRORS | launcher `pester -TestPath` |  |
| 4 | AC-4 | PASS | The reviewer regenerated the report at this head from the 521 recorded inputs, whose hashes all match; it equals the committed report. Each listed item is present | `Get-ReviewFindingReport.ps1 -Root SCRATCH/inputs/.dev -LabelPath <labels>` | Inputs added by merges are outside the recorded list, as the plan permits |
| 5 | AC-5 | PASS | The reviewer redrew the sample with seed 13350 and the exclusion list; it equals the committed sample. Commits are in the order draw, label, report, and the module hash equals the draw hash | `Get-ReviewFindingReport.ps1 -SampleSeed 13350 -SampleSize 40 -ExcludePath <list>`; `git log`; `sha256sum` | That no classifier label was seen before labelling rests on the executor's statement. The labeller also wrote the classifier; see the code review |
| 6 | AC-6 | PASS | Diff and merge resolution read: Claude step 3 and Codex step 1, directly after `git add -A`; the three `test_staging_step_*` tests in four copies | launcher `pytest` | The command is named in module form; see the code review |
| 7 | AC-7 | PASS | The two `test_recorded_agent_memory_folder_*` tests | launcher `pytest` |  |
| 8 | AC-8 | PASS | Diff against the new merge base read: the bullet is not in the diff. Contract tests and `ProcessReductionChain.Ledger.Tests.ps1` pass | launcher `pytest` and `pester -TestPath` |  |
| 9 | AC-9 | PASS | Reviewer measurement: +703, +703, +732, and +732 bytes, unchanged against the new merge base and equal to `skill-byte-change.2026-12-31T19-44.md`, which states an increase of 2870 | `git show` size comparison |  |
| 10 | AC-10 | PASS | Reviewer comparison at the head: four of four identical | `git show` byte comparison |  |
| 11 | AC-11 | PASS | No such path in the branch diff | `git diff --name-only` |  |
| 12 | AC-12 | PASS | Static checks and pytest exit 0. The full Pester run has no failure beyond the baseline; its one failure passes in CI run 53039277390. New files: 100.00% (369 of 369 lines) and 100.00% (19 of 19 lines); review-rerun.2027-01-01T02-55.md | launcher `pester` and `pytest` | Judged on the baseline comparison that the plan defines. The latest merged tree has a sync check and no further full local run; CI at the head covers it |
| 13 | AC-13 (CI-dependent) | UNVERIFIED | Pull request #1345 is open; run 53078092803 at the reviewed head was pending. Run 53039277390 at the earlier head `e6dee96f4` concluded success | `gh pr checks 1345` | CI-dependent; stays unchecked until S9 |
| 14 | User story: A committed analysis reports finding counts by ... | PASS | `review-finding-report.md` | read; regenerated | See the Minor findings on stated limits |
| 15 | User story: Each selected cause names its frequency and ... | PASS | `spec.md`, `## Selected Causes and Preventions`; last limit of the report | read |  |
| 16 | User story: The tier check has a test that ... | PASS | As AC-7 | launcher `pytest` |  |
| 17 | User story: Independent feature review and its blocking criteria ... | PASS | As AC-11 | `git diff --name-only` |  |
| 18 | User story: Added instruction text is offset by the ... | PASS | As AC-9 | `git show` size comparison |  |

---

## Summary

**Overall Feature Readiness:** PASS, with one criterion that depends on CI

**Criteria summary:**
- **PASS:** 17 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None that requires a change on the branch. AC-13 needs a CI result at the pull request head. It is CI-dependent under the acceptance-criteria tracking rules, so it is not a remediation trigger.

**Recommended follow-up verification steps:**

1. After CI is green at the pull request head, the item's orchestrator checks off AC-13 in `spec.md` and re-runs the CI gate on the new head.
2. Refresh the pull request description for the latest merge.
3. Consider a follow-up for the three Minor findings in the code review.

---

## Acceptance Criteria Check-off

No source-file checkbox was changed by this review. The 17 criteria evaluated as PASS were already checked, and the reviewer verified each one. AC-13 stays unchecked.

### Acceptance Criteria Status

- Source: `.dev/active/1335-prevent-recurring-review-findings/spec.md` and `.dev/active/1335-prevent-recurring-review-findings/user-story.md`
- Total AC items: 18
- Checked off (delivered): 17
- Remaining (unchecked): 1
- Items remaining: AC-13 (CI-dependent): All required CI checks pass on the PR head.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 13 | 12 | 1 | Checkbox-backed; AC-13 is pending CI |
| `user-story.md` | 5 | 5 | 0 | Checkbox-backed |
