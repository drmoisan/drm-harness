# ci-baselines-and-concurrent-phase-gates — Spec

- **Issue:** #1334
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Research:** `research/2026-12-31T16-55-ci-baselines-and-gates-research.md` ("the research")

## Overview

In the #1294 run, the Phase 0 baseline and the first phase gate used about 40 of 75 working minutes, mostly repeating test runs already done. This is one sample. The feature makes two changes: suites at the CURRENT cadence read their baseline from CI (A), and the unit stage of a phase gate can run on a fixed commit while the next phase proceeds (B). Durations are recorded so the effect can be measured (C).

**Scope decision.** The research recommends deferring B. This spec includes it. The owner approved both changes and asked to drop the gate only if it proved unsafe or slower; the evidence shows neither. The design below is also narrower than the one the research objected to: static stages stay in the foreground, one script is added, and it accepts no free-form command. The research stands except where this spec differs.

**Probes run after the research (orchestrator, 2026-12-31).**

- `compare -HeadRunId` against the `e263b616` baseline gave zero findings for pester and pytest on all six recent CI runs that had artifacts (one main push, five pull requests). A docs-only run gave `COMPARE_ARTIFACT_MISSING`. The zero-tolerance comparison did not fail on noise in this sample.
- The preimplementation gate and the test-execution-policy hook allow `pwsh -NoProfile -File <item worktree>/<script>.ps1` for a script that calls the launcher in a second checkout, because the call is judged against the item's own checkpoint.

## Behavior

### A. CI baseline for CURRENT suites

1. Phase 0 runs `Invoke-TestCadence.ps1 baseline` for each mapped suite in scope and records the evidence. `ci-merge-base` is the `Phase 0 baseline`. `local-fallback` requires one local run, with the reason code recorded.
2. `jest`, `jest-extension`, and `bats` keep the local run. No CI workflow changes.
3. With a CI baseline, the local final gate still requires zero failing tests, the repo-wide and changed-file thresholds, and tests for new behavior. It does not judge a drop against CI figures, because the platforms differ. With a local baseline, the final gate is unchanged.
4. After `ci_gate.conclusion` is `success`, S9 runs the strict no-drop `compare`, CI against CI, on the run recorded in `ci_gate`. At CURRENT it covers only suites whose recorded source is `ci-merge-base`. T6 is unchanged. Exit 1 and exit 3 keep their current handling, and `step9_status` is `passed` only when `compare` exits 0.
5. **Advanced main.** If `compare` exits 1 and `origin/main` is ahead of the recorded merge base, sync main, read the baseline for the new merge base, and compare the new PR run. The drop is a finding if it remains. If the new merge base has no usable CI baseline, the original result stands.
6. **Docs-only head.** If the head run has no artifacts because the head is docs-only, compare the newest run with a successful `CI full run` job at an ancestor whose diff to the head lists only feature-folder paths.
7. Codex, `child_ci: integration_only`, and fast-mode runs have no S9 comparison and keep the local baseline.

**Stated change in what is compared.** CI runs Pester on Windows. A Pester coverage drop visible only on Linux is no longer compared with a baseline. The thresholds still apply to it locally.

### B. Concurrent phase gate

1. **Eligibility.** A `[phase-gate]` task with a following non-final phase and no expected failures. Every other gate runs inline as today, as does any gate whose checkout cannot be prepared.
2. **Foreground.** The static stages and the stage 6 commands run on the working tree. The executor then commits the phase, including any static fix.
3. **Background.** `Invoke-PhaseGate.ps1 run` starts as a background command on that commit, with the launcher suites and selections of the phase's union. The next phase starts. A language with an empty union is recorded as "no selected tests" and is not passed to the script.
4. **Closing.** The gate task stays unchecked until its result is `passed`. The executor closes a gate only on its own run: that run exited 0, its result is `passed` for the commit it was started on, and `check` exits 0. It also runs `check` before the final QA loop. No later gate starts or closes while an earlier gate task is unchecked. The usual `phase-gate.P<N>` evidence is then written from the result, and the usual push follows.
5. **Failure.** Fix at the current HEAD, rerun the static stages, commit, and run the gate again on the new commit before any later gate closes.
6. **Timeout or killed run.** Neither is a pass. Run the gate again through the script.
7. **Pull request.** The orchestrator runs `check` in `## Pre-Feature-Review Commit`, before staging. The PR comes after that step, so a failed or unfinished gate blocks it.
8. **Codex.** The script is mirrored: `.claude/skills/test-execution-policy/scripts/` is generated from `.agents/skills/test-execution-policy/scripts/`, and both are bundled. Background execution was not verified for Codex, so Codex gates stay inline.

### C. Durations

The baseline evidence and the gate result record elapsed whole seconds from the clock. The gate result separates run and queue seconds.

## API / CLI Surface

New script `Invoke-PhaseGate.ps1`, beside `Invoke-TestSuite.ps1`.

```text
pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 2 <full sha> --suite pester -TestPath tests/a.Tests.ps1 --suite pytest tests/test_b.py
pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check
```

| Action | Exit codes |
|---|---|
| `run` | 0 passed; 1 failed; 2 invalid input, nothing started; 3 checkout could not be prepared, run the gate inline; 75 timeout |
| `check` | 0 clean or no results; 1 any newest phase result is not clean, or a result is unreadable |

**`run` rules**

- The phase is a positive integer. The SHA is a full commit SHA equal to, or an ancestor of, the item's HEAD. Each suite is configured in `config/test-execution-policy.json` or built in. Words after a suite name pass to the launcher unchanged, using the launcher's own command-line reading so that words containing `:` survive.
- It starts only: the launcher in the gate checkout; git to validate the SHA and to create and update that checkout; `poetry install` for a root `poetry.lock`; and `npm ci` for a `package-lock.json` in a requested suite's working directory. The launcher keeps its lane exclusions and worker-reduction refusals.
- It exposes no caller-scope seam variable and does not name the launcher's. Tests dot-source the script and pass seams as function parameters.
- Exit 75 from the launcher is retried until an overall limit of 60 minutes, which also covers the checkout lock and a running suite. A suite still running at the limit is stopped and the result is `timeout`.

**`check` rule.** It exits 0 only when the newest result of every phase that has a result is `passed` for a commit in HEAD's history.

## Data & State

**Gate checkout**

- One detached `git clone --shared` per repository, keyed by the repository's common git directory and reused. It is not a registered worktree.
- Location: under the launcher's state directory (`$XDG_STATE_HOME` or `$HOME/.local/state`; LocalApplicationData on Windows), never the session scratchpad, which is tmpfs here.
- Each run forces the checkout to the requested commit and removes other files except `.venv` and `node_modules`, so stale outputs cannot affect a result.
- Dependencies are reinstalled only when a lockfile's content changes, or the last installation did not complete.
- The checkout's `.venv` executable directory comes first on `PATH`, and `VIRTUAL_ENV` is unset.
- A file lock allows one gate per checkout, and so one per repository. The machine lock still allows one suite per machine. Output paths are separate because the launcher derives its root from its own location.

**Result file**

- One per run: `artifacts/phase-gates/phase-gate.P<N>.<timestamp>.json` in the item worktree (git-ignored).
- Fields: phase, commit, status, start and end instants, total seconds, and per suite the arguments, exit code, attempts, run seconds, and queue seconds.
- Written as `running` once the input is valid, before the checkout lock. It ends as `passed`, `failed`, or `timeout`. A killed run stays `running`.
- When the checkout cannot be prepared (exit 3), the script removes only its own `running` file. An earlier failed result of that phase still blocks `check`; if the script then stays unusable, the executor reports a blocker and never deletes a result to clear it.

## Constraints & Risks

- No test, threshold, review, or CI check is removed.
- **Line budget.** Each copy of the contract skill grows by at most 2 net lines and 250 net words. Replace text rather than add to it; operating detail belongs in the `test-execution-policy` skill.
- Do not edit the preflight section of the contract skill (#1332). A merge conflict remains possible because both items edit that file.
- Tests use injected seams, with no temporary files, real processes, or network.
- A gate suite that needs untracked build output fails in the checkout. This is fail-closed; the plan confirms each suite runs there before relying on it.
- A result left by an earlier item in a reused worktree can make `check` fail. The normal case is one worktree per item.
- **Measured benefit is uncertain.** The research estimates at most about 11 minutes per item from B and about 10.5 from A, from one sample each. A failed gate can cost time because the fix lands on later edits.

## Implementation Strategy

- **Baseline value.** `TestCadenceTier.psm1`: the CURRENT row becomes `'ci-merge-base','local-full'`, with its pinned test row. `baseline`, `compare`, and the configuration do not change.
- **New script and tests.** Source in `.agents`; tests in `tests/scripts/claude-skills/test-execution-policy/`. Register it in both core pack manifests and as an ecosystem exception in `push-down-shared-layer.ts`.
- **Contract skill (both hand-edited sources).** Replace the second paragraph of `## Phase 0 Requirements` using the research draft, and amend the phase-gate bullet.
- **Executor source.** `scripts/harness-generation/sources/agents/atomic-executor.md`: baseline sentence, gate step, and commit order for an eligible gate.
- **Orchestrate skill.** S9 coverage-gate paragraph and one `check` step in the pre-review commit.
- **Other text.** `feature-review-workflow` (both sources), `evidence-and-timestamp-conventions`, `execution-environment`, and `test-execution-policy`, as in the research Q5 plus the script's usage.
- **Ledger.** Entry 0018 and its README row as in the research Q6. `RTL-BLOCK-ORDER` reads its text from the revert chain; entry 0016 is not edited.
- **Order.** Deliver the script early enough that a later eligible gate of this item can use it.
- **Dependencies.** No new package. **Rollback:** the ledger entry's revert steps.

## Acceptance Criteria

Test names are the identifiers the implementation must use. `IPG` tests are in `Invoke-PhaseGate.Tests.ps1`.

**Baseline**

- [x] AC-1: A CURRENT suite reports `ci-merge-base` as its Phase 0 baseline cadence and `local-full` as its final-gate cadence. Proof: the CURRENT row in `TestCadenceTier.Tests.ps1`.
- [x] AC-2: A usable CI run gives `ci-merge-base`; a missing, failed, or coverage-lacking run gives `local-fallback` with its reason. Proof: the `ci-merge-base` case and the `TCC-BASELINE-DETAIL` cases pass, extended where one of these conditions is not covered.
- [x] AC-3: `compare -HeadRunId` with a CURRENT suite's CI baseline exits 0 without a drop and 1 with a drop. Proof: `ITC-COMPARE-CURRENT-CI-BASELINE`.
- [x] AC-4: The contract, executor, and orchestrate text state behaviors A1 to A7, including the local-baseline runs, the advanced-main rule, and the docs-only-head rule. Proof: `CBG-WORDING-BASELINE` in a contract test.
- [x] AC-5: This item's Phase 0 evidence records the source and elapsed seconds of each suite in scope, and the reason for any local run. Proof: observation of `evidence/baseline/`.
- [x] AC-6 (CI-dependent): S9 of this item runs `compare` on the `ci_gate` run, or on the run the docs-only-head rule selects, for each suite whose source is `ci-merge-base`, and it exits 0. Proof: the `ci-coverage-gate` evidence.

**Concurrent gate**

- [x] AC-7: `run` refuses an invalid phase, an abbreviated SHA, a SHA outside HEAD's history, and an unknown suite, and starts nothing. Proof: `IPG-RUN-REFUSES`.
- [x] AC-8: `run` starts only the processes the spec permits and passes suite words to the launcher unchanged. Proof: `IPG-RUN-PROCESS-ALLOWLIST`, which asserts every recorded start, and `IPG-RUN-ARGUMENTS`.
- [x] AC-9: The launcher runs from the gate checkout at the requested commit, so its outputs are outside the item worktree. Proof: `IPG-RUN-CHECKOUT-ISOLATION`.
- [x] AC-10: The checkout is reused, is under the state directory, reinstalls dependencies only for a changed lockfile or incomplete installation, and sets `PATH` and `VIRTUAL_ENV` as specified. Proof: `IPG-CHECKOUT-REUSE`, `IPG-CHECKOUT-LOCATION`, `IPG-CHECKOUT-DEPENDENCIES`, `IPG-CHECKOUT-ENVIRONMENT`.
- [x] AC-11: A second gate on the same checkout does not start a suite while the first holds the lock. Proof: `IPG-CHECKOUT-LOCK`.
- [x] AC-12: Launcher exit 75 is retried, and reaching the overall limit gives `timeout`, never `passed`, including for a suite still running. Proof: `IPG-RUN-RETRY`, `IPG-RUN-TIMEOUT`.
- [x] AC-13: The result is `running` before any checkout work, ends in the correct state with every specified field, and stays `running` when the run is interrupted. Proof: `IPG-RESULT-STATES`, `IPG-RESULT-FIELDS`, `IPG-RESULT-INTERRUPTED`.
- [x] AC-14: A checkout that cannot be prepared gives exit 3 and leaves earlier results unchanged. Proof: `IPG-RUN-CHECKOUT-UNAVAILABLE`.
- [x] AC-15: `check` fails for a newest result that is failed, timed out, running, unreadable, or for a commit outside HEAD's history, and passes when a later clean result replaces a failed one. Proof: `IPG-CHECK`.
- [x] AC-16: The contract and executor text state the eligibility, commit, closing, failure, and inline rules, and the orchestrate text runs `check` before the pre-review commit, so a failed gate blocks later gates, that commit, and the pull request. Proof: `CBG-WORDING-GATE`.
- [x] AC-17: This item's own run uses the concurrent gate at least once and records the measured gate seconds, the queue seconds, and the overlap with the next phase, whatever the values. Proof: observation of `evidence/other/concurrent-gate-measurement.<timestamp>.md`. If it was unsafe or slower, the evidence goes to the owner.

**Preservation and distribution**

- [x] AC-18: The diff removes no test, threshold, review step, or CI check, and changes no file under `.github/workflows/`. Proof: observation of the branch diff, recorded in the feature audit.
- [x] AC-19: The contract skill stays within the line budget and its preflight section is unchanged. Proof: diff figures recorded in evidence.
- [x] AC-20: Ledger entry 0018 exists with its README row and reverts cleanly, and `RTL-BLOCK-ORDER` still fails for an unrecorded change to a 0016 block. Proof: `ProcessReductionChain.Ledger` and `runtime-tier-ledger` tests.
- [x] AC-21: Generated files, bundle copies, and pack manifests match their sources, including the new script. Proof: generator `-Check`, the bundle parity tests, and `push-down-harness.real-bundle.test.ts`.
- [x] AC-22: The final QA loop passes locally with thresholds met, and the new script's line coverage meets the repository threshold. Proof: final-QA evidence.
- [x] AC-23 (CI-dependent): CI is green on the PR head. Proof: `ci_gate` with conclusion `success` at the final head.
