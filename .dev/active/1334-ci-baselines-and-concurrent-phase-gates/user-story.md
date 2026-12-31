# `ci-baselines-and-concurrent-phase-gates` — User Story

- Issue: #1334
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-12-31

## Story Statement

- As the repository owner, I want orchestrated features to reuse test results CI has already produced, so that Phase 0 does not repeat them.
- As the repository owner, I want the next phase to proceed while the previous phase's tests run on a fixed commit, so that waiting time is used without weakening any gate.

## Problem / Why

In the #1294 run on 2026-12-31, the Phase 0 baseline and the first phase gate used about 40 of 75 working minutes, mostly repeating test runs already done. These figures come from one feature. `spec.md` states the design and its limits.

## Personas & Scenarios

- **Persona: repository owner.** Runs several orchestrated features on one machine. Wants shorter runs, and accepts no reduction in tests, thresholds, reviews, or CI checks.
- **Scenario: normal run.** The owner starts a feature. Phase 0 reads the pester and pytest baselines from the CI run on the merge base. After phase 1, the executor passes the static checks, commits, starts the gate's tests in the background, and begins phase 2. The gate passes and phase 1 closes. After the pull request opens, S9 compares CI with CI and finds no drop.
- **Scenario: failed gate.** The phase 1 tests fail while phase 2 is in progress. The executor fixes the cause at the current HEAD and runs the gate again. No later gate, pre-review commit, or pull request happens until it passes.
- **Scenario: no usable CI baseline.** The merge-base run is missing coverage. Phase 0 runs the suite once locally and records the reason.

## Acceptance Criteria

These are outcomes for the owner. `spec.md` holds the detailed criteria and their proofs.

- [x] US-1: From this feature's evidence alone, the owner can tell where each suite's baseline came from, why any local run was needed, and how long each baseline and gate took.
- [x] US-2: The owner can compare the recorded gate time and overlap with an inline gate and decide whether to keep the concurrent gate.
- [x] US-3: The owner can revert both changes by following ledger entry 0018, which states the reason, the evidence, and the signals that would justify a revert.

## Non-Goals

- Publishing Jest or bats baselines from CI.
- Changing the T4 or T6 cadences, any CI workflow, or any threshold.
- Running more than one suite at a time on a machine, or more than one gate at a time per repository.
- Concurrent gates for Codex runs, for the last phase before final QA, or for phases with expected failures.
- Changing the preflight process (#1332).
