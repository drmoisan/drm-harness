# Feature Audit: CI baselines and concurrent phase gates (Issue #1334)

---

**Audit Date:** 2026-12-31
**Feature Folder:** `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`
**Base Branch:** `main`
**Head Branch:** `feature/ci-baselines-and-concurrent-phase-gates-1334`
**Work Mode:** `full-feature`
**Audit Type:** Re-audit after light remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main`, 9aec8aca0c049a696bccdf256633b5d6cb268453, equal to the merge base)
- **Head commit:** 5402fb4578df9c65754369b2c81daa9b9be63fd8
- **Evidence sources:** `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt`, the full `git diff`, the feature folder's `evidence/`, the coverage and JUnit files, and reviewer probes
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-feature`.
- **Scope note:** Full branch diff. The PR context names the reviewed head. The Phase 0 baselines describe the earlier merge base e263b616. "Final pester run" is `evidence/qa-gates/final-pester.2026-12-31T21-20.md`. The IPG cases passed again at the reviewed head, in `evidence/other/task-check.cycle1.P0-T1.2026-12-31T22-31.md`.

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
| AC-1 | A CURRENT suite reports `ci-merge-base` as its Phase 0 baseline cadence and `local-full` as its final-gate cadence | PASS | CURRENT row of `TestCadenceTier.Tests.ps1`; `TestCadenceTier.psm1` line 304 | Final pester run |  |
| AC-2 | A usable CI run gives `ci-merge-base`; a missing, failed, or coverage-lacking run gives `local-fallback` with its reason | PASS | `TCC-BASELINE-DETAIL` covers no green run, expired, absent, coverage-lacking, and unparseable; the usable case gives `ci-merge-base` | Final pester run |  |
| AC-3 | `compare -HeadRunId` with a CURRENT suite's CI baseline exits 0 without a drop and 1 with a drop | PASS | `ITC-COMPARE-CURRENT-CI-BASELINE`, exits 0 and 1 | Final pester run |  |
| AC-4 | The contract, executor, and orchestrate text state behaviors A1 to A7, including the local-baseline runs, the advanced-main ... | PASS | `CBG-WORDING-BASELINE` rows A1 to A7; text read in review | Final pester run |  |
| AC-5 | This item's Phase 0 evidence records the source and elapsed seconds of each suite in scope, and the reason for any local run | PASS | `evidence/baseline/`: pester and pytest from CI run 52841640722 in 4 s each; jest-extension local in 33 s with its reason | Evidence read |  |
| AC-6 | S9 of this item runs `compare` on the `ci_gate` run, or on the run the docs-only-head rule selects, for each suite whose ... | UNVERIFIED | Needs the CI run on the pull request head | `Invoke-TestCadence.ps1 compare` at S9 | Pending CI, verified at S9. |
| AC-7 | `run` refuses an invalid phase, an abbreviated SHA, a SHA outside HEAD's history, and an unknown suite, and starts nothing | PASS | `IPG-RUN-REFUSES`, 15 refused inputs | Final pester run |  |
| AC-8 | `run` starts only the processes the spec permits and passes suite words to the launcher unchanged | PASS | `IPG-RUN-PROCESS-ALLOWLIST`, `IPG-RUN-ARGUMENTS` | Final pester run |  |
| AC-9 | The launcher runs from the gate checkout at the requested commit, so its outputs are outside the item worktree | PASS | `IPG-RUN-CHECKOUT-ISOLATION`; `gate-checkout-confirmation` | Final pester run |  |
| AC-10 | The checkout is reused, is under the state directory, reinstalls dependencies only for a changed lockfile or incomplete ... | PASS | The four `IPG-CHECKOUT-*` proofs named in the spec | Final pester run |  |
| AC-11 | A second gate on the same checkout does not start a suite while the first holds the lock | PASS | `IPG-CHECKOUT-LOCK` | Final pester run |  |
| AC-12 | Launcher exit 75 is retried, and reaching the overall limit gives `timeout`, never `passed`, including for a suite still running | PASS | `IPG-RUN-RETRY`, `IPG-RUN-TIMEOUT` | Final pester run |  |
| AC-13 | The result is `running` before any checkout work, ends in the correct state with every specified field, and stays `running` ... | PASS | `IPG-RESULT-STATES`, `IPG-RESULT-FIELDS`, `IPG-RESULT-INTERRUPTED` | Final pester run |  |
| AC-14 | A checkout that cannot be prepared gives exit 3 and leaves earlier results unchanged | PASS | `IPG-RUN-CHECKOUT-UNAVAILABLE`; reviewer probe gave exit 3 | Reviewer probe with a failing clone; final pester run | The later `check` now exits 0; F1 is resolved. |
| AC-15 | `check` fails for a newest result that is failed, timed out, running, unreadable, or for a commit outside HEAD's history, and ... | PASS | `IPG-CHECK`, 19 cases; `IPG-DEFAULT-LISTING`, 4 cases | Reviewer probe; final pester run | The no-result rule of the spec table now holds for an empty folder. |
| AC-16 | The contract and executor text state the eligibility, commit, closing, failure, and inline rules, and the orchestrate text ... | PASS | `CBG-WORDING-GATE` rows B1 to B8; text read in review | Final pester run | The inline path after exit 3 now works in practice. |
| AC-17 | This item's own run uses the concurrent gate at least once and records the measured gate seconds, the queue seconds, and the ... | PASS | `concurrent-gate-measurement.2026-12-31T20-07.md`: 593 s gate, 2 s queue, 593 s overlap | Evidence read | The gate was 6 s slower, so the evidence must go to the owner. |
| AC-18 | The diff removes no test, threshold, review step, or CI check, and changes no file under `.github/workflows/` | PASS | Diff inspected at this head: no workflow path, no deleted file, no removed test title, threshold, or review step | `git diff 9aec8aca0..HEAD` | The comparison point for coverage drops moves to S9. |
| AC-19 | The contract skill stays within the line budget and its preflight section is unchanged | PASS | Reviewer count: 0 net lines, 247 net words per copy; preflight section untouched | `git diff --numstat`; `wc -w` on both versions |  |
| AC-20 | Ledger entry 0018 exists with its README row and reverts cleanly, and `RTL-BLOCK-ORDER` still fails for an unrecorded change ... | PASS | Entry 0018 and README row; ledger tests pass in the full run; `RTL-BLOCK-ORDER-UNRECORDED-CHANGE` added | Final pester run |  |
| AC-21 | Generated files, bundle copies, and pack manifests match their sources, including the new script | PASS | Reviewer run of the generator check at this head: no drift; equal hashes; parity tests pass in the full runs and in cycle 1 | `Invoke-HarnessGeneration.ps1 -Check`; `sha256sum` |  |
| AC-22 | The final QA loop passes locally with thresholds met, and the new script's line coverage meets the repository threshold | PASS | `final-pester`, `final-pytest`, `final-jest-extension`; script lines 91.05% | Evidence read | The full runs precede the one-line F1 fix. The cycle 1 selection passed on the fixed code: 282 Pester, 45 pytest, 53 Jest, script lines 91.05%. CI repeats the full suites. |
| AC-23 | CI is green on the PR head | UNVERIFIED | Needs CI on the pull request head | S9 CI gate | Pending CI, verified at S9. |
| US-1 | From this feature's evidence alone, the owner can tell where each suite's baseline came from, why any local run was needed, ... | PASS | `evidence/baseline/`, `phase-gate.P1` to `P3`, and the measurement record | Evidence read |  |
| US-2 | The owner can compare the recorded gate time and overlap with an inline gate and decide whether to keep the concurrent gate. | PASS | `concurrent-gate-measurement` gives both totals and its own limits | Evidence read |  |
| US-3 | The owner can revert both changes by following ledger entry 0018, which states the reason, the evidence, and the signals that ... | PASS | Entry 0018 holds reason, evidence, revert blocks, steps, and signals | Evidence read |  |

---

## Summary

**Overall Feature Readiness:** READY for a pull request. All 24 criteria that can be judged now pass, and no finding prevents the pull request.

- **F1 is resolved.** After a first exit 3, `check` exits 0, so a gate that passes inline no longer stops the item.
- **Pending CI.** AC-6 and AC-23 are verified at S9.
- **Owner condition.** No test, threshold, review, or CI check is dropped, and a failed gate blocks the pull request. For pester and pytest, a coverage drop that stays above the thresholds is now found at S9, after the pull request opens, and blocks completion.
- **Owner decision input.** The single measurement does not show that the concurrent gate saves time: 810 s against 804 s inline, with about 80 s of useful overlap under the normal single lock.

---

## Acceptance Criteria Check-off

The executor had already checked the 24 passing items. The re-audit confirmed them and changed no check mark. AC-6 and AC-23 stay unchecked.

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
