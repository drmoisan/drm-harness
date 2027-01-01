# Feature Audit: CI baselines and concurrent phase gates (Issue #1334)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`
**Base Branch:** `main`
**Head Branch:** `feature/ci-baselines-and-concurrent-phase-gates-1334` (PR #1349)
**Work Mode:** `full-feature`
**Audit Type:** Re-audit after remediation cycle 2

---

## Scope and Baseline

- **Base branch:** `main`, merge base 4b22c27b750af71025c8acc0ffd8bb72f7852fc8 (`origin/main` has since moved to 3a23b49db)
- **Head commit:** cd4a76efb1d48428e859cd3cd09ff85451f2bc66
- **Evidence sources:** `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt`, the full `git diff`, the feature folder's `evidence/`, CI run records, and a reviewer test run
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-feature`.
- **Scope note:** Full branch diff. "Reviewer run" is the Pester run of 13 files on the reviewed head: 925 pass, 0 fail. It includes every Pester proof named in the criteria.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:** `spec.md` (23 items) and `user-story.md` (3 items)

### Acceptance criteria

- AC-1: A CURRENT suite reports `ci-merge-base` as its Phase 0 baseline cadence and `local-full` as its final-gate cadence. Proof: the CURRENT row in `TestCadenceTier.Tests.ps1`.
- AC-2: A usable CI run gives `ci-merge-base`; a missing, failed, or coverage-lacking run gives `local-fallback` with its reason. Proof: the `ci-merge-base` case and the `TCC-BASELINE-DETAIL` cases pass, extended where one of these conditions is not covered.
- AC-3: `compare -HeadRunId` with a CURRENT suite's CI baseline exits 0 without a drop and 1 with a drop. Proof: `ITC-COMPARE-CURRENT-CI-BASELINE`.
- AC-4: The contract, executor, and orchestrate text state behaviors A1 to A7, including the local-baseline runs, the advanced-main rule, and the docs-only-head rule. Proof: `CBG-WORDING-BASELINE` in a contract test.
- AC-5: This item's Phase 0 evidence records the source and elapsed seconds of each suite in scope, and the reason for any local run. Proof: observation of `evidence/baseline/`.
- AC-6: S9 of this item runs `compare` on the `ci_gate` run, or on the run the docs-only-head rule selects, for each suite whose source is `ci-merge-base`, and it exits 0. Proof: the `ci-coverage-gate` evidence.
- AC-7: `run` refuses an invalid phase, an abbreviated SHA, a SHA outside HEAD's history, and an unknown suite, and starts nothing. Proof: `IPG-RUN-REFUSES`.
- AC-8: `run` starts only the processes the spec permits and passes suite words to the launcher unchanged. Proof: `IPG-RUN-PROCESS-ALLOWLIST`, which asserts every recorded start, and `IPG-RUN-ARGUMENTS`.
- AC-9: The launcher runs from the gate checkout at the requested commit, so its outputs are outside the item worktree. Proof: `IPG-RUN-CHECKOUT-ISOLATION`.
- AC-10: The checkout is reused, is under the state directory, reinstalls dependencies only for a changed lockfile or incomplete installation, and sets `PATH` and `VIRTUAL_ENV` as specified. Proof: `IPG-CHECKOUT-REUSE`, `IPG-CHECKOUT-LOCATION`, `IPG-CHECKOUT-DEPENDENCIES`, `IPG-CHECKOUT-ENVIRONMENT`.
- AC-11: A second gate on the same checkout does not start a suite while the first holds the lock. Proof: `IPG-CHECKOUT-LOCK`.
- AC-12: Launcher exit 75 is retried, and reaching the overall limit gives `timeout`, never `passed`, including for a suite still running. Proof: `IPG-RUN-RETRY`, `IPG-RUN-TIMEOUT`.
- AC-13: The result is `running` before any checkout work, ends in the correct state with every specified field, and stays `running` when the run is interrupted. Proof: `IPG-RESULT-STATES`, `IPG-RESULT-FIELDS`, `IPG-RESULT-INTERRUPTED`.
- AC-14: A checkout that cannot be prepared gives exit 3 and leaves earlier results unchanged. Proof: `IPG-RUN-CHECKOUT-UNAVAILABLE`.
- AC-15: `check` fails for a newest result that is failed, timed out, running, unreadable, or for a commit outside HEAD's history, and passes when a later clean result replaces a failed one. Proof: `IPG-CHECK`.
- AC-16: The contract and executor text state the eligibility, commit, closing, failure, and inline rules, and the orchestrate text runs `check` before the pre-review commit, so a failed gate blocks later gates, that commit, and the pull request. Proof: `CBG-WORDING-GATE`.
- AC-17: This item's own run uses the concurrent gate at least once and records the measured gate seconds, the queue seconds, and the overlap with the next phase, whatever the values. Proof: observation of `evidence/other/concurrent-gate-measurement.<timestamp>.md`. If it was unsafe or slower, the evidence goes to the owner.
- AC-18: The diff removes no test, threshold, review step, or CI check, and changes no file under `.github/workflows/`. Proof: observation of the branch diff, recorded in the feature audit.
- AC-19: The contract skill stays within the line budget and its preflight section is unchanged. Proof: diff figures recorded in evidence.
- AC-20: Ledger entry 0018 exists with its README row and reverts cleanly, and `RTL-BLOCK-ORDER` still fails for an unrecorded change to a 0016 block. Proof: `ProcessReductionChain.Ledger` and `runtime-tier-ledger` tests.
- AC-21: Generated files, bundle copies, and pack manifests match their sources, including the new script. Proof: generator `-Check`, the bundle parity tests, and `push-down-harness.real-bundle.test.ts`.
- AC-22: The final QA loop passes locally with thresholds met, and the new script's line coverage meets the repository threshold. Proof: final-QA evidence.
- AC-23: CI is green on the PR head. Proof: `ci_gate` with conclusion `success` at the final head.
- US-1: From this feature's evidence alone, the owner can tell where each suite's baseline came from, why any local run was needed, and how long each baseline and gate took.
- US-2: The owner can compare the recorded gate time and overlap with an inline gate and decide whether to keep the concurrent gate.
- US-3: The owner can revert both changes by following ledger entry 0018, which states the reason, the evidence, and the signals that would justify a revert.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| AC-1 | Cadence of a CURRENT suite | PASS | CURRENT row of `TestCadenceTier.Tests.ps1` | Reviewer run |  |
| AC-2 | CI baseline or local fallback with its reason | PASS | `TCC-BASELINE-DETAIL` and the `ci-merge-base` case | Reviewer run |  |
| AC-3 | `compare -HeadRunId` exit codes | PASS | `ITC-COMPARE-CURRENT-CI-BASELINE` | Reviewer run | It also exited 1 for a real drop, F10. |
| AC-4 | Text states behaviors A1 to A7 | PASS | `CBG-WORDING-BASELINE` | Reviewer run | Text unchanged since the last audit. |
| AC-5 | Phase 0 evidence records source, seconds, and local reasons | PASS | `evidence/baseline/`: pester and pytest from CI in 4 s each; jest-extension local in 33 s with its reason | Evidence read | The files refreshed at 23-43 omit the seconds; the first Phase 0 files have them. |
| AC-6 | S9 `compare` exits 0 | UNVERIFIED | On the previous head, pytest exited 0 and pester exited 1 (F10). The cause is fixed. | `Invoke-TestCadence.ps1 compare` at S9 | Pending CI on this head. |
| AC-7 | `run` refuses invalid input | PASS | `IPG-RUN-REFUSES` | Reviewer run |  |
| AC-8 | Permitted processes and unchanged words | PASS | `IPG-RUN-PROCESS-ALLOWLIST`, `IPG-RUN-ARGUMENTS`; now also `IPGD-PROCESS-START-INFO` | Reviewer run |  |
| AC-9 | Launcher runs from the gate checkout | PASS | `IPG-RUN-CHECKOUT-ISOLATION`; `gate-checkout-confirmation` | Reviewer run |  |
| AC-10 | Checkout reuse, location, dependencies, environment | PASS | The four `IPG-CHECKOUT-*` proofs; `IPGD-PROCESS-ENVIRONMENT` | Reviewer run |  |
| AC-11 | Checkout lock | PASS | `IPG-CHECKOUT-LOCK` | Reviewer run |  |
| AC-12 | Retry of exit 75, and timeout | PASS | `IPG-RUN-RETRY`, `IPG-RUN-TIMEOUT`; `IPGD-PROCESS-LIMIT` | Reviewer run |  |
| AC-13 | Result states and fields | PASS | `IPG-RESULT-STATES`, `IPG-RESULT-FIELDS`, `IPG-RESULT-INTERRUPTED` | Reviewer run | The changed default write keeps the same bytes. |
| AC-14 | Exit 3 for an unavailable checkout | PASS | `IPG-RUN-CHECKOUT-UNAVAILABLE` | Reviewer run |  |
| AC-15 | `check` judges the newest results | PASS | `IPG-CHECK`, `IPG-DEFAULT-LISTING` | Reviewer run |  |
| AC-16 | Text states the gate rules | PASS | `CBG-WORDING-GATE` | Reviewer run |  |
| AC-17 | This item uses and measures the concurrent gate | PASS | `concurrent-gate-measurement.2026-12-31T20-07.md` | Evidence read | The gate was 6 s slower, so the evidence must go to the owner. |
| AC-18 | The diff removes no test, threshold, review step, or CI check | PASS | Diff at this head: no deleted file and no path under `.github/`; cycle 2 adds 21 tests and changes no existing one | `git diff --name-status 4b22c27b7..HEAD` |  |
| AC-19 | Contract skill budget | PASS | 0 net lines; file unchanged since the last audit, which counted 247 net words | `git diff --numstat` |  |
| AC-20 | Ledger entry 0018 | PASS | Ledger tests pass; the entry lists every changed path outside the feature folder and names PR #1349 | Reviewer run; path check by script |  |
| AC-21 | Generated files, copies, and manifests match | PASS | No drift; equal hashes; parity tests in the cycle 2 gate | `Invoke-HarnessGeneration.ps1 -Check`; `sha256sum` |  |
| AC-22 | Final QA loop and script coverage | PASS | `final-pester`, `final-pytest`, `final-jest-extension`; script lines 98.95% | Reviewer run; evidence read | The full runs precede cycles 1 and 2. The affected selections passed on the changed code, and CI repeats the full suites. |
| AC-23 | CI is green on the PR head | UNVERIFIED | Run 53057512679 was in progress; no completed job had failed | S9 CI gate | Pending CI. The previous head passed every check. |
| US-1 | Baseline sources, reasons, and times are visible | PASS | `evidence/baseline/`, `phase-gate.P1` to `P3`, and the measurement record | Evidence read |  |
| US-2 | Gate time can be compared with an inline gate | PASS | `concurrent-gate-measurement` | Evidence read |  |
| US-3 | Both changes can be reverted from entry 0018 | PASS | Entry 0018, which now also lists the new test file | Evidence read; ledger tests |  |

---

## Summary

**Overall Feature Readiness:** READY, subject to CI on this head. All 24 criteria that can be judged now pass, and no finding is blocking.

- **F10 is resolved in the code.** The script's covered share, 98.95%, is above the repository figure of 97.15%, so the script raises that figure. The CI comparison must confirm it.
- **Pending CI.** AC-6 and AC-23 are verified at S9. If `compare` exits 1, the advanced-main rule applies first, because `origin/main` has moved.
- **Owner condition.** No test, threshold, review, or CI check is dropped, and a failed gate blocks the pull request.
- **Owner decision input.** The single measurement does not show that the concurrent gate saves time: 810 s against 804 s inline.

---

## Acceptance Criteria Check-off

The 24 passing items were already checked. The re-audit confirmed them and changed no check mark. AC-6 and AC-23 stay unchecked.

### Acceptance Criteria Status

- Source: `spec.md`, `user-story.md`
- Total AC items: 26
- Checked off (delivered): 24
- Remaining (unchecked): 2
- Items remaining: AC-6 (S9 `compare` exits 0) and AC-23 (CI green on the final head), both CI-dependent

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 23 | 21 | 2 | AC-6 and AC-23 pending CI |
| `user-story.md` | 3 | 3 | 0 | |
