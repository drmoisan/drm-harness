# ci-baselines-and-concurrent-phase-gates — Plan

- **Issue:** #1334
- **Requirements:** `spec.md` (AC-1 to AC-23), `user-story.md` (US-1 to US-3)
- **Research:** `research/2026-12-31T16-55-ci-baselines-and-gates-research.md`
- **Work Mode:** full-feature
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT
- **Last Updated:** 2026-12-31
- **Status:** Draft

## Execution Context

- `<W>` is the root of this item's sibling worktree and `<FEATURE>` is `.dev/active/1334-ci-baselines-and-concurrent-phase-gates`. Commands use the literal absolute path of `<W>`, name one worktree, hold no shell variable, and call git as `git -C <W>`. Tool routes and launchers: `execution-environment` skill.
- `SCRATCH` = `<session scratchpad>/issue-1334/`. Every scratch file lives under it.
- Pester runs have the `.venv/bin` directory of `<W>` first on `PATH`, set in a `.sh` file under `SCRATCH`, because the suite needs a `python` executable. Integration and golden lanes run in CI only.
- "Copies" means: the generated `.claude` file where the source is under `.agents` or `scripts/harness-generation/sources/`, and the bundle copies under `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`. `scripts/harness-generation/Invoke-HarnessGeneration.ps1` generates. A task that edits a source produces its copies in the same task.
- **Ledger rule.** Entry 0018 is created in P1-T2 and extended by each later task that edits a ledgered region or a file that reverting the reduction must restore. Each such commit carries `reduction: 0018` in its subject and holds the entry's update. Each block's `Current` occurs once in its file. Entry 0016 is not edited.
- **Baseline rule.** By owner approval, this item follows its own new rule: pester and pytest baselines come from the merge-base CI run and jest-extension runs once locally. The earlier tier evidence still names a local baseline, because it was resolved before the change.
- **Gate plan.** The P1 gate is inline: the script exists only from P1, and no suite has yet been confirmed to run in the gate checkout. The P2 gate is concurrent, except for the inline cases P2-T4 names. The P2-T3 confirmation is recorded as phase 1, whose gate is already closed, so only the P2 gate writes a phase 2 result. The P3 gate is inline because the final phase follows it. P2-T4 is the one task that stays unchecked while later tasks run; this plan authorizes that order.
- **Pending-CI criteria (orchestrator, S9; no task here):** AC-6 and AC-23.
- **Out of scope:** the preflight sections of the contract skill (#1332), `.github/workflows/`, permission settings, and hook decision logic.

## Script Contract (P1)

Source: `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`. Target size is about 500 lines at most. If it needs more, split it into the script and `PhaseGateCheckout.psm1`, and register both files everywhere P1-T2 registers the first, which raises the exception count asserted in P1-T2 from 8 to 9. Decisions the spec leaves open:

- The script dot-sources the sibling `Invoke-TestSuite.ps1` for `Get-TestSuiteScriptArgument`, and the test-execution policy and lock helpers from `.claude/hooks`, else `.codex/hooks`. The item root is the fourth parent of the script folder, as in the launcher.
- Every process start, file operation, lock, clock, and sleep goes through a scriptblock parameter. No seam is read from the caller's scope.
- State directory: `phase-gate/<key>/` under `Get-TestExecutionCurrentLockDirectory`, where `<key>` is a hash of the absolute common git directory. It holds the checkout, the lock file, a clone-complete marker, and the dependency record (lockfile hashes and a completed flag). The marker and record sit beside the checkout, so cleaning does not remove them. A checkout with no clone-complete marker is recreated.
- Result file names use a clock stamp to the millisecond, so that two runs in one minute do not collide and the newest sorts last.
- All requested suites run, in order, even after one fails. Any launcher exit code other than 0 and 75 is a failure.
- The 60-minute limit is measured from the result's start instant and covers preparation, the checkout lock, and suites. At the limit the running process tree is stopped, and a suite that never started has a null exit code.
- Run seconds come from the checkout's `run-scope.<suite>.json` record when its start is not earlier than the attempt's start; otherwise they are the last attempt's duration, or zero when that attempt exited 75. Queue seconds are the suite's remaining elapsed seconds.
- `check` judges the newest result of each phase. An unreadable older result that a newer clean one supersedes does not block. A result file whose name carries no phase blocks.

### Phase 0 — Baseline Capture

- [ ] [P0-T1] Capture static baselines for PowerShell, TypeScript, and Python in `<FEATURE>/evidence/baseline/`.
  - Format check, lint, and (TypeScript, Python) type check on the unchanged tree.
  - Acceptance: `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`, `static-typescript.<timestamp>.md`, and `static-python.<timestamp>.md` each hold every command, exit code, and finding count.
- [ ] [P0-T2] Capture the pester and pytest `Phase 0 baseline` from the merge-base CI run in `<FEATURE>/evidence/baseline/` (AC-5, US-1).
  - Run `Invoke-TestCadence.ps1 baseline` with `-Format evidence` once per suite. Write each body to `<FEATURE>/evidence/baseline/ci-baseline.<suite>.<timestamp>.md` with its single `Result JSON:` record unchanged, and add `Duration seconds:` read from the clock, because the command does not print it.
  - Fallback: on source `local-fallback`, run that suite once locally with coverage, and record its reason, detail, and duration.
  - Acceptance: each file names its source, counts, repo-wide coverage, and duration, and a local run also names its reason.
- [ ] [P0-T3] Capture the jest-extension `Phase 0 baseline` with one local coverage run in `<FEATURE>/evidence/baseline/` (AC-5, US-1).
  - Use the launcher `jest-extension` suite with coverage, a text-summary reporter, and a json-summary reporter.
  - Acceptance: `<FEATURE>/evidence/baseline/jest-extension.<timestamp>.md` records the reason for the local run (CI publishes no Jest coverage), pass and fail counts, repo-wide coverage, coverage of `extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts`, and `Duration seconds:`.

### Phase 1 — Gate Script

- [ ] [P1-T1] Make `RTL-BLOCK-ORDER` in `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` read its text from the revert chain (AC-20).
  - Obtain the text of each 0016 block's path from `FinalText` of `Invoke-ProcessReductionChain` with `-StopBefore '0016-runtime-tiered-test-cadence.md'` over `Read-ProcessReductionChainInput`. The order, overlap, and once-only assertions stay.
  - Add `RTL-BLOCK-ORDER-UNRECORDED-CHANGE`: an in-memory edit of one 0016 `Current` region that no later entry records makes the same check fail.
  - Acceptance: both tests pass, and every other test in the file is unchanged and passes.
- [ ] [P1-T2] Create `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` with its entry, argument reading, and `check`, registered on every surface (AC-15, AC-20, AC-21).
  - Tests, in the new `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1`, which dot-sources the `.claude` copy so that coverage is attributed: `IPG-CHECK` with the cases of the rule table below; `IPG-NO-SEAM-VARIABLE`; and `IPG-HOOK-CLEAN`, which asserts that `Get-TestExecutionHiddenWrapperMatch` and `Get-TestExecutionSeamOverrideMatch` find nothing in the script text.
  - Registration: the copies; both `pack-manifests/core.json` files, with the new path directly after the `run-test-suite.sh` path so that the 0016 blocks stay intact; an entry with a reason at the start of `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS` in `push-down-shared-layer.ts`; and `toHaveLength(8)` in "keeps each ecosystem-layer exception in Codex core.json with a reason". `shared.json` does not change.
  - Ledger: create `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md` with all sections of the README's entry format and `Merge commit: pending (PR #1334)`, which the orchestrator corrects when the pull request opens. Blocks: both manifests, `push-down-shared-layer.ts`, and its test. Add the README row after 0017 with status Active.
  - Acceptance: the named tests, the ledger suites, the pack-manifest and bundle parity tests, and the three push-down Jest files named in `## Existing Tests` pass, and generator `-Check` reports no drift.
- [ ] [P1-T3] Add `run` input validation and gate-checkout preparation to `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` (AC-7, AC-10, AC-14).
  - Behavior: the spec's first `run` rule, `## Data & State` "Gate checkout", and exit codes 2 and 3. This task writes the initial `running` file and removes it on exit 3; P1-T4 adds the final states and the full field set. Exit 2 writes no result and starts nothing except the git calls that validate the SHA.
  - Tests: `IPG-RUN-REFUSES`, `IPG-CHECKOUT-REUSE`, `IPG-CHECKOUT-LOCATION`, `IPG-CHECKOUT-DEPENDENCIES`, `IPG-CHECKOUT-ENVIRONMENT`, `IPG-RUN-CHECKOUT-UNAVAILABLE`, with the cases of the rule table.
  - Acceptance: the named tests pass, the copies match, and generator `-Check` reports no drift.
- [ ] [P1-T4] Add launcher supervision and result recording to `run` in `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1` (AC-8, AC-9, AC-11, AC-12, AC-13).
  - Behavior: the remaining `run` rules, the checkout lock, the time limit, and `## Data & State` "Result file".
  - Tests: `IPG-RUN-PROCESS-ALLOWLIST`, `IPG-RUN-ARGUMENTS`, `IPG-RUN-CHECKOUT-ISOLATION`, `IPG-CHECKOUT-LOCK`, `IPG-RUN-RETRY`, `IPG-RUN-TIMEOUT`, `IPG-RESULT-STATES`, `IPG-RESULT-FIELDS`, `IPG-RESULT-INTERRUPTED`, with the cases of the rule table.
  - Acceptance: every `IPG` test passes, the copies match, generator `-Check` reports no drift, and the script and its test file are each at most 800 lines, with a split as stated above if the script passes 500.
- [ ] [P1-T5] [phase-gate] Run the Phase 1 gate inline and record it in `<FEATURE>/evidence/qa-gates/`.
  - Stages 1 to 6, with the unit stage over the union of the P1 test selections: Pester, pytest (bundle and manifest parity), and Jest (push-down).
  - Acceptance: one clean pass, recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` with the union, its rule, the reason the gate is inline, and the seconds of each suite.

### Phase 2 — CI Baseline Rule

- [ ] [P2-T1] Change the CURRENT baseline cadence in `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` and prove the CI comparison (AC-1, AC-2, AC-3).
  - `TestCadenceTier.psm1`, `Get-TestCadenceCadence`: the CURRENT row becomes `'ci-merge-base','local-full'` in place, with copies and a ledger block. Do not change `Invoke-TestCadence.ps1` or `config/test-cadence.json`.
  - `TestCadenceTier.Tests.ps1`: the CURRENT row of `$script:CadenceRow` changes to match; `TCT-TRS-CASE` asserts it.
  - `Invoke-TestCadence.Tests.ps1`: add `ITC-COMPARE-CURRENT-CI-BASELINE` with two cases that compare a baseline from one CI run with a different head run: equal coverage exits 0, and a lower figure exits 1 with `COMPARE_FILE_COVERAGE_DROP`.
  - Acceptance: these tests pass, as do the existing cases that prove AC-2: `ITC-BASELINE-MERGE-BASE`, `ITC-BASELINE-REJECT-*`, `ITC-BASELINE-FALLBACK-*`, and `TCC-BASELINE-DETAIL-*`.
- [ ] [P2-T2] State behaviors A1 to A7 in the contract, executor, orchestrate, review, and evidence text, pinned by `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1` (AC-4, AC-19).
  - Both `atomic-plan-contract/SKILL.md` sources: replace the second paragraph of `## Phase 0 Requirements` with the research's "Proposed contract paragraph (draft)", adjusted to state A1, A2, A3, and A7.
  - `scripts/harness-generation/sources/agents/atomic-executor.md`, `## Toolchain Commands`: the sentence on the Phase 0 baseline and final gate states A1 and A3. Regenerate the base files, then the Codex variants with `scripts/dev_tools/generate_codex_agent_variants.py`.
  - `.claude/skills/orchestrate/SKILL.md` and its bundle copy: extend the paragraph `Runtime-tier coverage gate (issue #1244):` with A4 (at CURRENT, suites whose recorded source is `ci-merge-base`, on the `ci_gate` run), A5, and A6. The T6 trigger, the exit handling, and the `step9_status` sentence stay. `.agents/skills/orchestrate/SKILL.md` has no such paragraph and does not change.
  - `feature-review-workflow/SKILL.md` (both sources): one clause on the bullet "Baseline fields are read from". `.agents/skills/evidence-and-timestamp-conventions/SKILL.md`: the CI baseline sentence covers any suite whose baseline is read from CI, and names the duration field (C). `.agents/skills/execution-environment/SKILL.md`, `## Runtime-Tiered Test Cadence`: one clause on the CURRENT baseline.
  - Test: the new `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1` with `CBG-WORDING-BASELINE`, one case per behavior A1 to A7 and C and per surface, scoped to the named section. The A5 cases include "the original result stands" for an unusable new merge base; the A6 case includes the feature-folder-only diff condition.
  - Acceptance: the new test and the unchanged wording tests of `## Existing Tests` pass, the copies match, both generator checks report no drift, and entry 0018 records each edit.
- [ ] [P2-T3] Confirm by a real run that each suite works in the gate checkout, recorded in `<FEATURE>/evidence/other/`.
  - On the committed HEAD, run `Invoke-PhaseGate.ps1 run 1 <full sha>` with a small selection of each suite: `Invoke-PhaseGate.Tests.ps1` for pester, `test_push_down_claude_pack_manifest_completeness.py` for pytest, and `push-down-shared-layer.test.ts` for jest-extension. Then confirm with `git -C <W> worktree list` that the checkout is not a registered worktree.
  - On exit 1 or 75, or a killed run: fix the cause and commit, or drop each suite that cannot run there and record its error, then repeat the run until the newest phase 1 result is `passed`. A dropped suite's part of the P2 gate runs inline.
  - If no suite can pass there, report a blocker and do not start P2-T4 or P3-T3. No result file is deleted.
  - On exit 3, the whole P2 gate runs inline, because that run leaves no result. If an earlier result still makes `check` exit 1, report a blocker instead.
  - Acceptance: `<FEATURE>/evidence/other/gate-checkout-confirmation.<timestamp>.md` records, for every attempt, the command, exit code, per-suite exit codes, run and queue seconds, and preparation seconds, and the decision for each suite. The last attempt exited 0 with a `passed` phase 1 result, or exited 3. `check` exits 0.
- [ ] [P2-T4] [phase-gate] Run the Phase 2 gate concurrently with Phase 3 and record it in `<FEATURE>/evidence/qa-gates/` (AC-17, US-2).
  - Start: run the static stages and stage 6, and the P2 selection of any suite dropped in P2-T3, on the working tree. Commit the phase including any fix, start `Invoke-PhaseGate.ps1 run 2 <full sha>` in the background with the P2 union of the other suites, and begin P3-T1. A language with an empty union is recorded as "no selected tests" and is not passed.
  - Close: at the first task boundary after the run ends, and before P3-T3, confirm that this run exited 0, that its phase 2 result file is `passed` for the commit it was started on and lists the P2 union arguments of every suite not dropped, and that `check` exits 0. When all hold, write the gate evidence, check this task off, and push. `check` alone does not close the gate.
  - Otherwise: on a failure, a timeout, or a killed run, follow B5 and B6 of the spec and start the gate again on the current commit. On exit 2, correct the input and start again.
  - Inline: if P2-T3 ended with exit 3 (the script is not started, and the pass comes before P3-T1), or this run exits 3 (the pass comes before P3-T3), run the static stages, stage 6, and the whole P2 union inline. The task closes on one clean inline pass with `check` at exit 0. If an earlier result still makes `check` exit 1, report a blocker.
  - Acceptance, concurrent: `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md` records this run's exit code 0, its result file name, commit, and `passed` status, the `check` exit code 0, the union, and its rule, with the clean inline result of each dropped suite beside the script result.
  - Acceptance, inline after exit 3: the same file records one clean inline pass, the union, its rule, the `check` exit code 0, the reason for exit 3, and AC-17 as unmet, for report to the owner. No measurement file is required.
  - Measurement, concurrent only: `<FEATURE>/evidence/other/concurrent-gate-measurement.<timestamp>.md` records total gate seconds, run and queue seconds per suite, seconds of overlap with P3 tasks, seconds P3 task checks waited for the machine lock, any repeated gate runs, and whether the gate was slower than its inline equivalent (static stages plus run seconds).

### Phase 3 — Concurrent Gate Rule

- [ ] [P3-T1] State behaviors B1 to B8 in the contract, executor, and orchestrate text, pinned by `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1` (AC-16, AC-19).
  - Both `atomic-plan-contract/SKILL.md` sources, bullet `**Phase gate (after each phase).**`: eligibility, commit before the background run, closing, failure, and inline rules, including Codex. The closing rule: a gate closes on its own run, so the executor confirms that the run it started exited 0 and that its result is `passed` for the commit it was started on, and that `check` exits 0. Across P2 and P3 each copy grows by at most 2 net lines and 250 net words, and the preflight sections do not change.
  - `scripts/harness-generation/sources/agents/atomic-executor.md`: in `## Plan Authority`, an open concurrent gate task is not a reordering; in `## Execution Protocol`, the gate step and the `Task commits` paragraph state commit, background run, confirmation of that run's exit code and commit, `check`, evidence, then push, for an eligible gate. An inline gate keeps its current order. In `## Resume Behavior`, an open gate runs again unless its own run is confirmed by the closing rule. Regenerate the base files and variants.
  - `.claude/skills/orchestrate/SKILL.md`, `## Pre-Feature-Review Commit`, and its bundle copy: insert a `check` step directly after step 1, renumber, and change the later reference "before step 2" to match the staging step. A nonzero exit blocks the commit.
  - Test: `CBG-WORDING-GATE` in `ci-baseline-gate-wording.Tests.ps1`, one case per behavior B1 to B8 and surface. The B4 case, on the contract and executor text, requires the started run's exit code, its commit, and `check`, so text that names `check` alone fails. The B7 case asserts that the `check` step precedes `git add -A` and that the memory commit reference names the staging step.
  - Acceptance: the new cases and the unchanged tests of `## Existing Tests` pass, the copies match, both generator checks report no drift, and entry 0018 records each edit.
- [ ] [P3-T2] Document the script, update the brief, and complete `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md` (AC-20, US-3).
  - `.agents/skills/test-execution-policy/SKILL.md`: a section after `## Runtime Tier Commands` with the `run` and `check` commands, exit codes, checkout location, result file, 60-minute limit, and the rule that a result is never deleted to clear a blocker.
  - `.agents/skills/execution-environment/SKILL.md`: one bullet on the gate script and its checkout, and the new contract test in `## Contract Tests That Pin Mirrored Files`. Copies of both.
  - Entry 0018: complete `## Reason and Evidence` with the spec's figures and the P2 measurement when available, `## Files Changed` with every changed file, the six revert steps, and `## Revert Signals`: a coverage drop reaches main after a passing S9; S9 comparisons fail repeatedly because main advanced; most items fall back to a local baseline; and failed or timed-out gates cost more time than the overlap saves.
  - Test: `CBG-WORDING-GATE` cases for the two skills' text.
  - Acceptance: the new cases, `ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`, `runtime-tier-ledger.Tests.ps1`, and `test_execution_environment_brief_contracts.py` pass, and generator `-Check` reports no drift.
- [ ] [P3-T3] [phase-gate] Run the Phase 3 gate inline and record it in `<FEATURE>/evidence/qa-gates/`.
  - Precondition: P2-T4 is checked off and `check` exits 0. Stages 1 to 6, with the unit stage over the union of the P3 selections.
  - Acceptance: one clean pass, recorded in `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`, including the union, its rule, the `check` exit code, and the seconds of each suite.

### Phase 4 — Final QA

- [ ] [P4-T1] Run `check` and the static and contract stages, recorded in `<FEATURE>/evidence/qa-gates/` (AC-21, AC-22).
  - Run `check` first; a nonzero exit stops the loop. Then format, lint, and type check per language, `Invoke-HarnessGeneration.ps1 -Check`, and `generate_codex_agent_variants.py --check`. Any failure or rewrite in P4 restarts here.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-static-powershell.<timestamp>.md`, `final-static-typescript.<timestamp>.md`, and `final-static-python.<timestamp>.md` record each command, exit code, and finding count; the PowerShell file also records the `check` and generator results.
- [ ] [P4-T2] Run the full pester suite once with coverage, recorded in `<FEATURE>/evidence/qa-gates/` (AC-22).
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md` records zero failures, repo-wide line coverage of at least 85 percent, the line coverage of `Invoke-PhaseGate.ps1`, any split module, and `TestCadenceTier.psm1`, each at least 85 percent, and the evidence fields of `### Runtime Tiers`. Against a CI baseline no drop is judged here; against a local fallback baseline no drop is allowed.
- [ ] [P4-T3] Run the full pytest and jest-extension suites once each with coverage, recorded in `<FEATURE>/evidence/qa-gates/` (AC-21, AC-22).
  - Acceptance: `final-pytest.<timestamp>.md` and `final-jest-extension.<timestamp>.md` under `<FEATURE>/evidence/qa-gates/` each record zero failures, line coverage of at least 85 percent, branch coverage of at least 75 percent, and the same evidence fields. The Jest figures, repo-wide and for `push-down-shared-layer.ts`, show no drop against P0-T3. pytest follows the baseline rule of P4-T2.
- [ ] [P4-T4] Record the scope, contract budget, and coverage comparison in `<FEATURE>/evidence/qa-gates/` (AC-18, AC-19).
  - Compare the merge base of `origin/main` and `HEAD` with the working tree, and pair the name list with `git -C <W> status --porcelain`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/scope-and-coverage.<timestamp>.md` records: no path under `.github/workflows/`; every changed test with its reason, and no removed test, threshold, review step, or CI check; for each of the four contract copies, net lines at most 2, net words at most 250, and byte-equal text in `## Preflight Validation (Planner ↔ Executor)` and its subsections; and baseline, post-change, and changed-file coverage per language, with the drop judgment for a CI baseline stated as made at S9.
- [ ] [P4-T5] Write the self-review in `<FEATURE>/evidence/qa-gates/`.
  - Resolve the `template`, `code-review-template`, and `feature-audit-template` selectors with `resolve_policy_audit_template_asset`, and walk each checklist against the branch diff from the merge base. List AC-6 and AC-23 as pending-CI. If P2-T4 recorded AC-17 as unmet, list it separately as an unmet criterion for the owner's decision, not as PASS or N/A. Fix each other FAIL row and run P4 again from P4-T1.
  - Acceptance: `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` holds PASS, FAIL, or N/A per row, with no FAIL row, plus the separate AC-17 entry when it is unmet.

## Rule Table

Each rule names its task and the test that fails if the rule breaks.

| Rule or boundary | Task | Test and cases |
|---|---|---|
| Phase is a positive integer | P1-T3 | `IPG-RUN-REFUSES`: `0`, `-1`, `x`, missing |
| SHA is full, and is HEAD or its ancestor | P1-T3 | `IPG-RUN-REFUSES`: abbreviated, outside history, missing; HEAD and an ancestor accepted |
| Suite is configured or built in; at least one | P1-T3 | `IPG-RUN-REFUSES`: unknown, none; `pester` and `jest-extension` accepted |
| Invalid input or action: exit 2, no result, nothing started | P1-T3 | `IPG-RUN-REFUSES`: every case, plus unknown and missing action, asserts the starts and the writes |
| Only the permitted processes start | P1-T4 | `IPG-RUN-PROCESS-ALLOWLIST`: every recorded start |
| `poetry install` only with a root `poetry.lock`; `npm ci` only for a requested suite's working directory | P1-T3 | `IPG-CHECKOUT-DEPENDENCIES`: pester only, jest-extension, no lockfile |
| Words unchanged, including `:` and leading `-`, split per suite | P1-T4 | `IPG-RUN-ARGUMENTS` |
| No caller-scope seam; launcher seam not named; hook scan clean | P1-T2 | `IPG-NO-SEAM-VARIABLE`, `IPG-HOOK-CLEAN` |
| Launcher runs from the checkout at the requested commit | P1-T4 | `IPG-RUN-CHECKOUT-ISOLATION` |
| Shared, detached, keyed by the common git directory, reused | P1-T3 | `IPG-CHECKOUT-REUSE`: two worktrees of one repository, second run, incomplete clone recreated |
| Forced to the commit; other files removed except `.venv` and `node_modules` | P1-T3 | `IPG-CHECKOUT-REUSE`: git argument assertions |
| State directory per platform, never the scratchpad | P1-T3 | `IPG-CHECKOUT-LOCATION`: XDG set, XDG unset, Windows |
| Reinstall only on changed content or an incomplete install | P1-T3 | `IPG-CHECKOUT-DEPENDENCIES`: unchanged, changed, incomplete |
| `.venv` executable directory first on `PATH`; `VIRTUAL_ENV` unset | P1-T3 | `IPG-CHECKOUT-ENVIRONMENT`: `bin` and `Scripts` |
| Checkout failure: exit 3, own `running` file removed, others kept | P1-T3 | `IPG-RUN-CHECKOUT-UNAVAILABLE`: clone, checkout, and install failures |
| One gate per checkout | P1-T4 | `IPG-CHECKOUT-LOCK`: busy then free; busy to the limit |
| Exit 75 retried | P1-T4 | `IPG-RUN-RETRY`: 75 then 0; attempts and queue seconds |
| 60-minute limit over preparation, lock, retry, and a running suite | P1-T4 | `IPG-RUN-TIMEOUT`: just below and at the limit; each phase; process stopped; exit 75 |
| `running` before the lock; `passed`, `failed`, `timeout`; exits 0, 1, 75 | P1-T4 | `IPG-RESULT-STATES`: including a later suite run after a failure |
| Every result field, whole seconds, run and queue apart (C) | P1-T4 | `IPG-RESULT-FIELDS`: scope record present, stale, and absent |
| Interrupted run stays `running` | P1-T4 | `IPG-RESULT-INTERRUPTED` |
| `check`: newest `passed` for a commit in HEAD's history, per phase | P1-T2 | `IPG-CHECK`: none, passed, failed, timeout, running, unreadable, foreign commit, failed then passed, passed then failed, two phases, name without a phase |
| CURRENT cadence row | P2-T1 | `TCT-TRS-CASE` |
| A1 to A7 | P2-T2 | `CBG-WORDING-BASELINE`, one case each |
| B1 to B8 | P3-T1 | `CBG-WORDING-GATE`, one case each; B4 includes the started run's exit code and commit |
| Script registered and bundled | P1-T2 | the parity tests below |
| 0018 reverts cleanly; unrecorded 0016 change fails | P1-T1, P3-T2 | `PRC-LEDGER-CHAIN-HOLDS`, `RTL-BLOCK-ORDER-UNRECORDED-CHANGE` |

## Existing Tests

| Test | Disposition |
|---|---|
| `TestCadenceTier.Tests.ps1` `$script:CadenceRow` | CURRENT row updated (P2-T1) |
| `runtime-tier-ledger.Tests.ps1` `RTL-BLOCK-ORDER` | input changed to the chain text (P1-T1); `RTL-FILES-CHANGED`, `RTL-LK-*`, `RTL-LI-*`, and `RTL-README-COMMITTED` unchanged |
| `push-down-shared-layer.test.ts` "keeps each ecosystem-layer exception in Codex core.json with a reason" | count updated from 7 to 8 (P1-T2) |
| `push-down-shared-layer.test.ts` "shared.json paths equal the D15 shared set", `push-down-bundle-manifest-completeness.test.ts`, `push-down-harness.real-bundle.test.ts` | unchanged; read the constant |
| `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the two `*_pack_manifest_completeness.py` files, `test_push_down_pack_manifest_dependency_closure.py` | unchanged; pass after registration |
| `Invoke-TestCadence.Tests.ps1` existing cases, `TestCadenceCoverage.Tests.ps1` | unchanged |
| `less-evidence-contract.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1` | unchanged; edits keep every required token, add no forbidden one, and add no row to `runtime-tier-wording.json` |
| `test_single_pass_preflight_contracts.py` `test_pre_feature_review_commit_starts_with_self_review_check`, `agent-memory-skill-contract.Tests.ps1` | unchanged; step 1 stays first |
| `HarnessGeneration.RepoGate.Tests.ps1`, `FileSizePolicy.RepoGate.Tests.ps1`, `ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`, `test_execution_environment_brief_contracts.py` | unchanged |

## Pre-Mortem

- **Review checklists:** P4-T5 walks all three templates before review. The likeliest finding is a spec rule with no test; the rule table lists each.
- **Coverage:** the default seam bodies of `Invoke-PhaseGate.ps1` start real processes, so unit tests do not run them. Keep each default to one or two statements, and read its per-file figure in P4-T2. No file is excluded.
- **Mirror parity:** P2-T2 and P3-T2 update the `execution-environment` brief in all four copies. Each source edit regenerates and copies in the same task, and P4-T1 runs both generator checks.
- **File size:** `Invoke-PhaseGate.ps1` and its tests are the risk; P1-T4 measures both. `TestCadenceTier.psm1` changes in place and gains no line. `Invoke-TestCadence.Tests.ps1` gains one test and stays below 700.
- **Test isolation:** no test uses a temporary file, a real process, or the network; the clock and sleep are seams. Suites run as one `Invoke-PoshQCParallelTest`, one `pytest -n auto`, and Jest with its normal workers, and each is run again only after a fix.
- **CI-only behavior:** CI runs Pester on Windows, so path joins, `.venv/Scripts`, and state-directory cases pass the platform as a parameter. A Pester drop is judged only at S9.
- **Evidence:** the baseline command prints no duration, so P0-T2 adds it. A P2 gate that fails or times out still yields the AC-17 measurement; one that exits 3 does not, and P2-T4 records AC-17 as unmet. `check` can pass on an older result, so P2-T4 also confirms its own run. All evidence is under `<FEATURE>/evidence/`.
