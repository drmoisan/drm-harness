# Feature Audit: CPU-based local test admission (#1339)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1339-cpu-based-local-test-admission/`
**Base Branch:** `main`
**Head Branch:** `feature/cpu-based-local-test-admission-1339`
**Work Mode:** `full-feature`
**Audit Type:** Repeat acceptance review of the current pull-request head (#1351)

---

## Scope and Baseline

- **Base branch:** `main` (commit `3a23b49db470da73919106c246965920389eef66`)
- **Head branch/commit:** `feature/cpu-based-local-test-admission-1339` (commit `f31f36d193e07ce1ccaecd92cac3252a5cebb407`)
- **Merge base:** `3a23b49db470da73919106c246965920389eef66`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `evidence/**` of the feature folder
  - Additional evidence: `evidence/qa-gates/review-selection.2026-12-31T23-48.md` (reviewer run at this head) and `evidence/other/review-concurrency-stress.2026-12-31T23-31.md` (reviewer run at 161b8d7ba; the exercised files are unchanged)
- **Feature folder used:** `.dev/active/1339-cpu-based-local-test-admission/`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Scope note:** the audit covers the full branch diff against the merge base. The branch contains the current `main`.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `spec.md` — primary, 16 criteria
- `user-story.md` — secondary, 11 of the same criteria with identical text (AC-1 to AC-8 and AC-10 to AC-12)

### Acceptance criteria

1. AC-1: A small selection runs while a full Pester suite is running in another worktree, or with another runner, when the budget allows it.
2. AC-2: Two runs whose combined declared cost exceeds the effective budget never overlap, including when two launchers attempt admission at the same time; a combined cost equal to the budget is admitted.
3. AC-3: A run whose cost exceeds the whole budget is admitted when nothing else runs and no overdue earlier waiter holds a reservation.
4. AC-4: A run that has waited 5 minutes and is still polling, or returns within 60 seconds of an exit 75, is not delayed by any later run; a later run that leaves room for it may still start.
5. AC-5: Two runs with the same worktree root and runner never overlap, and the run-scope record is written before the run is released.
6. AC-6: The budget held by a launcher that crashed or was killed, while running or during admission, is released at the next admission attempt without manual cleanup.
7. AC-7: Worker counts, test selection, coverage arguments, lane exclusions, the meaning of exit codes 75 and 2, and the results of `Get-TestSuiteRunScope` are unchanged.
8. AC-8: Every CPU cost in `config/test-execution-policy.json` equals the value that the Cost Measurement Method gives for a measurement recorded in this feature's `evidence/other/`; a suite or scope without a recorded measurement declares no value and costs 100, or the value of `full` for a selection.
9. AC-9: The configured budget satisfies the non-suite load rule of the Cost Measurement Method, using the load recorded in the same evidence.
10. AC-10: The hook denies an MCP Pester run exactly when that run could not be admitted, which is whenever any suite is running, and names a running suite from its run record.
11. AC-11: An old launcher or MCP template that uses the default state directory and a new launcher run never overlap, whichever starts first; new launchers with different `XDG_STATE_HOME` values share one state directory; and `PoshQC.McpTemplateLock.Tests.ps1` passes unchanged.
12. AC-12: `machineLock.cpuBudgetPercent: 0` allows one suite at a time, and a run started with 0 stays alone even when a later launcher has a higher budget.
13. AC-13: An out-of-range or non-integer value of a new configuration key stops the launcher with exit 2 and a `TEST_EXECUTION_POLICY_BLOCKED:` line that names the field, before any lock file is touched.
14. AC-14: A recorded Linux probe with real files shows that shared opens coexist, that shared and exclusive opens exclude each other in both directions, and that a killed holder's lock is released.
15. AC-15: No instruction or message in the changed files states that only one suite can run per machine or that the lock serializes suites; `Invoke-HarnessGeneration.ps1 -Check` reports no drift, and the helper, hook, and skill bundle copies match their sources.
16. AC-16: Each changed PowerShell file has line coverage of at least 85 percent, with no regression on changed lines, and the full toolchain passes.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 | PASS | LAUNCH-SELECTION-BESIDE-FULL-* and REPO-DECISION-MATCHES-SUM; costs 65 + 15 = 80 | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | Applies to Pester selections with the committed costs; see CR-4 for pytest and jest |
| 2 | AC-2 | PASS | DEC-EQUAL-BUDGET, DEC-ONE-ABOVE-BUDGET, ADM-RACE-ONE-ADMITTED; evidence/other/review-concurrency-stress.2026-12-31T23-31.md: highest overlapping cost 80, 0 violations | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 3 | AC-3 | PASS | DEC-EMPTY-ADMITS-OVER-BUDGET, RSV-EMPTY-MACHINE-WAITS; the cost-90 worker of the stress run was admitted 23 times | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 4 | AC-4 | PASS | RSV-* and TIME-* cases, LAUNCH-RETRY-KEEPS-PLACE, LAUNCH-HARMLESS-RUN-PASSES; bounded waits in evidence/other/review-concurrency-stress.2026-12-31T23-31.md | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | CR-1 concerns the instruction text, not the behavior |
| 5 | AC-5 | PASS | LAUNCH-SAME-KEY-WAITS, LAUNCH-EVENT-ORDER; 0 same-key overlaps in evidence/other/review-concurrency-stress.2026-12-31T23-31.md | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 6 | AC-6 | PASS | FAIL-KILL-* cases; evidence/other/linux-lock-probe.2026-12-31T22-50.md checks 8a to 8c; 25 kills in evidence/other/review-concurrency-stress.2026-12-31T23-31.md | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 7 | AC-7 | PASS | The diff does not touch `Get-TestSuiteRunScope`, the suite commands, or the lane words; RSCOPE-LAUNCH-SCOPE rows | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 8 | AC-8 | PASS | evidence/other/cost-measurements.2026-12-31T22-34.md: the reviewer recomputed the six values from the recorded samples (65, 15, 75, 80, 90, 10); each equals the configuration | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | See CR-4 for the two-sample minimum |
| 9 | AC-9 | PASS | evidence/other/cost-measurements.2026-12-31T22-34.md: 100 - 22.27 = 77.73, nearest multiple of 5 is 80 | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | Close to the rounding boundary |
| 10 | AC-10 | PASS | Hook probe unchanged and exclusive; COMPAT-HOOK-PROBE, HOOK-MCP-NAMES-RUN-RECORD, HOLD-RUN-RECORD-FALLBACK | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | After a kill beside a live suite the name can be missing until the next attempt (CR-2) |
| 11 | AC-11 | PASS | COMPAT-OLD-THEN-NEW, COMPAT-NEW-THEN-OLD, COMPAT-XDG-VALUES-SHARE-STATE; evidence/other/linux-lock-probe.2026-12-31T22-50.md; `PoshQC.McpTemplateLock.Tests.ps1` has no diff and passed | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 12 | AC-12 | PASS | LAUNCH-BUDGET-ZERO and the three DEC-BUDGET-ZERO cases | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 13 | AC-13 | PASS | CFG-*-INVALID and LAUNCH-INVALID-KEY (the lock directory is not read) | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 14 | AC-14 | PASS | evidence/other/linux-lock-probe.2026-12-31T22-50.md: 13 observations | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 15 | AC-15 | PASS | TEXT-NO-SINGLE-SUITE-CLAIM; reviewer text search of the changed files; no drift in evidence/other/sync-check.2026-12-31T23-40.md; one hash per copy group | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |
| 16 | AC-16 | PASS | evidence/qa-gates/pester.2026-12-31T23-07.md: lowest changed file 91.67%, all changed lines covered; evidence/qa-gates/review-selection.2026-12-31T23-48.md confirms the changed lines at this head; evidence/qa-gates/static-powershell.2026-12-31T22-55.md, evidence/qa-gates/pytest.2026-12-31T23-12.md, evidence/qa-gates/jest-extension.2026-12-31T23-13.md | `git -C <worktree> diff 3a23b49db4...HEAD` and the named evidence | None. |

The named test cases passed in `evidence/qa-gates/pester.2026-12-31T23-07.md` and again in `evidence/qa-gates/review-selection.2026-12-31T23-48.md`. Finding identifiers refer to `code-review.2026-12-31T23-48.md`.

---

## Summary

**Overall Feature Readiness:** PASS

**Criteria summary:**
- **PASS:** 16 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None.

**Recommended follow-up verification steps:**

1. Confirm the CI result of pull request #1351 on this head, because the full local suites ran before the last two merges of `main`.
2. Measure pytest and jest selections with a shorter sampling interval, so that they can declare a `selection` cost.

---

## Acceptance Criteria Check-off

No source file was changed: every criterion was already checked in both files, and each evaluation is PASS.

### Acceptance Criteria Status

- Source: `spec.md`, `user-story.md`
- Total AC items: 16 in `spec.md`; 11 in `user-story.md`
- Checked off (delivered): 16; 11
- Remaining (unchecked): 0; 0
- Items remaining: None.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 16 | 16 | 0 | Checkbox-backed |
| `user-story.md` | 11 | 11 | 0 | Checkbox-backed; same text as `spec.md` |
