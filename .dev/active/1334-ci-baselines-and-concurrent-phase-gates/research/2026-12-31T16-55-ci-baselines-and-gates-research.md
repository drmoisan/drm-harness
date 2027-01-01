# Research: CI Baselines and Concurrent Phase Gates (Issue #1334)

- Issue: #1334
- Timestamp: 2026-12-31T16-55
- Method: file reading and searching in the item worktree, plus two public documentation pages. No command, test, or validator was run by the researcher.
- Evidence labels: **[tree]** read in the worktree; **[measured]** supplied by the orchestrator on 2026-12-31, not reproduced here; **[docs]** public documentation; **[inferred]** a conclusion, not directly observed.

## Recommendation Summary

1. **Baseline: adopt for CURRENT suites.** The Phase 0 baseline is the CI merge-base evidence. The strict no-drop comparison for such a suite moves from the local final gate to S9, CI against CI. Zero failures, thresholds, and new-behavior tests stay in the local final gate.
2. **Jest and bats: keep the local fallback.** No CI workflow changes.
3. **Code: one value and its test.** `baseline` and `compare` already work for a CURRENT suite.
4. **Concurrent gate: not in this item.** The benefit is limited and rests on one sample, and the design needs a new process-launching script in every surface. A design is recorded below for a follow-up. This leaves part of the issue undelivered, so **the owner must accept the scope reduction** (Open Question 1).
5. **Text: four rule edits** and one conditional brief edit, plus one ledger test change and ledger entry 0018.

## Current State

| Fact | Label |
|---|---|
| `Invoke-TestCadence.ps1 baseline` does not read the tier. It takes the newest green `push` run on the merge base whose `CI full run` job succeeded, and exits 3 when any suite is `local-fallback`. | [tree] |
| `compare` does not read the tier. It does not validate the event, status, conclusion, or SHA of the head run; it only reads that run's artifacts. | [tree] |
| `compare` flags any per-file or repo-wide drop with no tolerance, and any increase in failed tests. A baseline whose `source` is not `ci-merge-base`, or a missing head artifact, gives `COMPARE_ARTIFACT_MISSING` and exit 3. | [tree] |
| The CLI does not pass `-ChangedPath` to the comparison, so changed-file thresholds are not fully enforced by `compare`. | [tree] |
| `Get-TestCadenceCadence` returns `local-full` for the CURRENT `phase0_baseline`. All three suites of this item resolve to CURRENT. | [tree] |
| Coverage parsers exist only for Pester JaCoCo and coverage.py JSON. | [tree] |
| CI baseline read: pester 4 s, pytest 6 s. Local baseline on the same base: pester 520 s, pytest 127 s, jest-extension 41 s, bats about 4 to 5 min. | [measured] |
| CI Pester runs on Windows and local Pester on Linux. Of 520 files in both, 5 were lower locally (largest: 86.36 to 31.82) and 6 higher; repo-wide 97.15 against 97.07. For pytest, 1 of 386 files was lower. The local tree held a small uncommitted edit. | [measured] |

The baseline change therefore saves about 10.5 min per item that uses pester and pytest (647 s replaced by about 10 s) [inferred from measured values].

## Q1. Baseline Comparison Rule

### Candidates

- **A. CI against CI at S9 (recommended).** Compares like with like and reuses `compare -HeadRunId`. Limitation: a drop is found after the PR opens, not in the local final gate.
- **B. Local final gate against the CI baseline.** Finds drops earlier, but the measured platform differences would report five false Pester drops on an unchanged base. A tolerance large enough to hide them would weaken the no-drop rule.

### Semantics

1. **Phase 0.** Run `baseline` for each suite in scope and record the `ci-baseline.` evidence. A `ci-merge-base` result is the `Phase 0 baseline`. A `local-fallback` result requires one local run, with the reason code recorded.
2. **Local final gate, CI baseline.** Full run with coverage: zero failing tests, repo-wide thresholds, thresholds for each changed file, and tests for new behavior. Record the figures, but do not judge a drop against the CI figures.
3. **Local final gate, local baseline.** Unchanged: the comparison stays local.
4. **S9.** After `ci_gate.conclusion == "success"`, run `compare` for each suite at T6 and each CURRENT suite whose baseline evidence has `source` `ci-merge-base`. Skip suites with a local baseline; including them would return exit 3 and create a false Blocking finding.
5. **Failure.** The existing path applies: exit 1 is a synthetic Blocking finding handled by `## Remediation Loop — CI-Failure Handling`; exit 3 is Blocking with a local full run as remedy; `step9_status` is `passed` only on exit 0. The shared three-attempt cap is unchanged.
6. **No S9 comparison available.** A Codex run, a `child_ci: integration_only` child, and a fast-mode child keep the local baseline at CURRENT. Otherwise the no-drop comparison would run nowhere.

T4 is left unchanged. Its text compares a local confirmation pass with CI evidence, so it has the same platform problem, but pester and pytest currently resolve to CURRENT because their diagnostic fails [tree]. See Open Question 3.

### Pull-request runs and an advanced main

- A `pull_request` run checks out the merge of the PR head with the base branch by default [docs: GitHub events reference]. The checkout steps in the test workflows set no `ref` [tree]. The head figures therefore include commits that reached main after the recorded merge base.
- Such commits can cause a drop the item did not make. They can also mask a drop in a file changed on both sides. T6 has the same limitation today.
- Rule: if `compare` exits 1 and `origin/main` is ahead of the recorded merge base, sync main, read the baseline again for the new merge base, and compare the new PR run. The drop is a finding if it remains. If the new merge base has no usable CI baseline, the original result stands, so the rule fails closed.
- `compare` does not validate its head run. S9 must pass the run already recorded by `ci_gate`. If the head is a docs-only commit whose run has no artifacts, use the newest run with a successful `CI full run` job at an ancestor, provided all later changes are in the feature folder. The concurrent-review join uses the same condition [tree].

### Why the no-drop requirement is not weakened

The same comparison code runs with no tolerance, on matching platforms, and still blocks `step9_status`. The differences are the time of detection and that Pester drops are judged on Windows figures. A drop visible only on Linux is no longer compared, although thresholds still apply to it locally. The spec should state this.

## Q2. Jest and bats

| Option | Cost | Benefit |
|---|---|---|
| Jest from CI | Artifact upload steps, two config mappings, a new coverage parser with tests, copies of the parser in each surface | About 41 s per TypeScript item |
| bats from CI | JUnit output from the kcov job, a kcov parser with tests, a config entry | About 4 to 5 min, only for items that touch shell |
| Keep local fallback (recommended) | None | None |

`shell-coverage` is already uploaded but contains no JUnit results [tree], so it cannot supply test counts. bats publishing is a reasonable follow-up if shell items become frequent. bats is not mapped in `config/test-cadence.json`, so the Phase 0 task should run it locally without expecting a CI result.

## Q3. Code and Test Changes

- `TestCadenceTier.psm1`: change the CURRENT row of `Get-TestCadenceCadence` from `'local-full','local-full'` to `'ci-merge-base','local-full'`.
- `TestCadenceTier.Tests.ps1`: change the CURRENT row of `$script:CadenceRow` the same way. It is the only test found that pins the value.
- `Invoke-TestCadence.Tests.ps1`: add one case showing `compare -HeadRunId` with a CURRENT suite's CI baseline evidence, if `ITC-COMPARE-HEAD-RUN` does not already cover it.
- The value describes the normal path. For Codex, `integration_only`, and fast-mode runs the contract text governs. Adding those inputs to the function would add branches for a descriptive field and is not recommended.
- No change to `baseline`, `compare`, the config file, or CI.

## Q4. Concurrent Gate

### Benefit

- A clean gate takes about 6 min: static checks about 130 s, pytest 27 s, Pester 121 s, Jest 74 s [measured, one gate].
- The saving is limited to the time the next phase works before it needs the suite lock. In the one sample that was about 7 min [measured], which would cover a clean gate.
- The last middle-phase gate saves nothing, because the final QA loop must wait for it. In the 12 filled December 2026 plan files there are 34 `[phase-gate]` tasks [tree, task-line search]; removing the last gate of each leaves 22 eligible, or about 1.8 per plan. Four of the plans have one gate and would save nothing.
- The upper bound is therefore about 11 min per item (1.8 gates at 6 min) [inferred], before lock contention and failed gates.
- There is also no saving when the next phase is short or when other worktrees hold the lock. Only one suite runs per machine; the suites use about 222 s of the 6 min. Two launcher calls in the sample already exited 75 after the 90 s wait [measured].
- A failed gate can cost time, because the fix lands on top of later edits. The sampled gate failed on its first pass.

### Safety findings

- **Fixed commit.** The launcher derives the repository root from its own location, so a launcher in a second checkout writes its outputs there [tree]. Output separation needs no new code.
- **Direct call.** Calling the launcher inside an unregistered checkout is denied by the preimplementation gate [measured]. A linked worktree would be registered, which affects target resolution, and its removal is denied by the removal gate [measured].
- **Entry script.** A script in the item worktree is therefore required. It would start a launcher where a direct call is denied, so it is acceptable only as a reviewed, repository-owned script with a fixed stage list. Placing the call in a scratch script would be evasion.
- **Stop control.** The executor stop hook refuses completion while any task is unchecked [tree]. An unchecked gate task therefore keeps the executor from returning, and the pre-review commit and PR come later in the sequence.
- **Not verified.** Whether the hidden-runner scan accepts a script that calls a launcher at a variable path, and whether an agent-isolated worktree permits the second checkout. Claude Code documentation says a background subagent can leave a background Bash command running past its turn and is notified when it ends [docs]; behavior after the subagent stops is not stated in the part read.

### Verdict

Do not implement it in #1334. The baseline change saves a similar amount (about 10.5 min) with one code value and a few sentences. The concurrent gate needs a new script and tests in every surface, manifest entries, an exception to in-order task execution, and unverified runtime behavior. That conflicts with the condition that the change stay small and replace text.

### Design for a follow-up

- **Starter:** the executor, with one script beside the launcher that accepts a commit SHA and the union test selections, and nothing free-form.
- **Commit:** the item HEAD after the phase's task commits. The script refuses a SHA that is not an ancestor of HEAD.
- **Checkout:** one reused detached shared clone per repository, on disk under the user state directory, with its own lock. Creation took about 15 s and 3.5 GB [measured], so reuse is preferred to deletion; dependencies are reinstalled only when a lockfile changes.
- **Limits:** retry exit 75 until an overall limit. A timeout is recorded as unfinished, never as passed.
- **Result:** a file naming the SHA, from which the executor writes the usual `phase-gate.P<N>` evidence.
- **Blocking:** the gate task stays unchecked until a clean result is collected. No later gate and no final QA task starts while an earlier gate is unchecked. A failure is fixed at the current HEAD and the gate reruns there.
- **Entry condition:** durations from several items, and a probe of the unverified points.

## Q5. Files to Edit

`B1` is `extensions/drm-harness/resources/claude-customizations/`; `B2` is `extensions/drm-harness/resources/codex-and-agents-customizations/`.

### Edit

| Source | Change | Copies |
|---|---|---|
| `.claude/skills/atomic-plan-contract/SKILL.md` and `.agents/skills/atomic-plan-contract/SKILL.md` (both hand-edited) | Replace the second paragraph of `## Phase 0 Requirements` | B1, B2 |
| `scripts/harness-generation/sources/agents/atomic-executor.md` | Replace the sentence "The Phase 0 baseline and the final gate are each one run of these gates..." with a reference to that paragraph | Generated: `.claude` agent, `.codex` base and variants; then B1, B2 |
| `.claude/skills/orchestrate/SKILL.md` | Replace the trigger clause of the S9 runtime-tier coverage gate paragraph; add the main-sync rule | B1 |
| `.claude/skills/feature-review-workflow/SKILL.md` and `.agents/skills/feature-review-workflow/SKILL.md` | One clause on the `Baseline fields are read from...` bullet | B1, B2 |
| `.agents/skills/evidence-and-timestamp-conventions/SKILL.md` | "For a suite at the T4 or T6 runtime tier" becomes "For a suite whose baseline is read from CI" | Generated `.claude`; then B1, B2 |
| `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` | The CURRENT row (Q3) | Generated `.claude`; then B1, B2 |
| `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` | The pinned row | None |
| `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` | `RTL-BLOCK-ORDER` input (Q6) | None |
| `.dev/engineering/process-reductions/` | Entry 0018 and its README row | None |

**Conditional:** `.agents/skills/execution-environment/SKILL.md`, `## Runtime-Tiered Test Cadence`. Its sentence says CI replaces the local baseline at T4. It stays true but becomes incomplete. A one-clause edit is recommended because agents read this brief first.

### Proposed contract paragraph (draft)

> Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` of its test gate. That baseline is the CI merge-base evidence that `Invoke-TestCadence.ps1 baseline` reports; when it reports a fallback, it is one local run of the gate (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run), with the reason recorded. At CURRENT, an orchestration without the S9 comparison (a Codex run, a `child_ci: integration_only` child, or a fast-mode child) uses the local run. Each baseline artifact records the pass and fail counts, the repo-wide coverage, and the coverage of each in-scope file. Every comparison with the `Phase 0 baseline` requires no new failing test and no per-file or repo-wide coverage drop. It uses figures from one platform: at CURRENT, S9 compares CI with CI for a CI baseline, and the final gate compares with a local baseline. The final gate always requires zero failing tests, the thresholds, and tests for new behavior. A new file is judged against the thresholds. Baseline artifact conventions are defined in `evidence-and-timestamp-conventions`.

"Every comparison with the `Phase 0 baseline`" makes this paragraph govern the other references in the contract, so they need no edit. It keeps the pinned text `Phase 0 baseline` and `no per-file or repo-wide coverage drop`.

### Can stay

- Other contract references to the `Phase 0 baseline`, including `## Final QA Loop` and the Test Cadence bullets. They defer to the paragraph above.
- `### Runtime Tiers`: "The cadence of this section applies unchanged" remains true, because the baseline rule is outside that section.
- `AGENTS.md`, the general and language rules, and the plan and audit templates: they name the baseline without defining its source.
- The planner's "one parallel test-suite baseline run per gate". It is pinned by `less-evidence-contract.Tests.ps1` and now describes the fallback imprecisely. Leave it unless review objects; changing it means editing the generator source and the test.
- `.github/agents/atomic_planning.agent.md`: its "one `Phase 0 baseline` run" is acceptable on the same basis. Other Copilot files were not all inspected.
- Pack manifests: no file is added or removed.
- **Must not change:** the preflight sections of the contract, which #1332 is editing. A merge conflict is still possible because both items edit the same file and its copies.

### Tests that pin nearby wording

`runtime-tier-wording`, `test-cadence-wording`, `less-evidence-contract`, `parallel-gate-wording`, `runtime-tier-ledger`, and `ProcessReductionChain.Ledger`, plus the Python execution-environment brief contracts. In the S9 paragraph, keep `compare -HeadRunId`, `COMPARE_ARTIFACT_MISSING`, and `records step9_status as passed only when the compare command exits 0`. Adding rows to `runtime-tier-wording.json` changes pinned case counts, so prefer a small separate assertion if new wording needs a pin.

## Q6. Ledger Entry 0018

- The next free number is 0018. Follow entry 0016: Summary, Reason and Evidence, Files Changed, Prior Text with revert blocks, Revert Steps, Revert Signals, and a README row. The entry's commit subject carries `reduction: 0018`.
- Generated `.claude` and `.codex` files need their own blocks; byte-identical bundle copies do not.
- **Obstacle.** The S9 paragraph and the evidence sentence lie inside `Current` blocks of entry 0016. The revert chain handles this, because it reverts 0018 first. `RTL-BLOCK-ORDER`, however, reads live files and requires every 0016 `Current` block to occur exactly once, so it would fail.
- **Fix.** Have that test take its text from `Invoke-ProcessReductionChain -StopBefore <entry 0016>` and read `FinalText`. The function stops before that entry's first landing and returns the state with later entries reverted [tree]. The assertion keeps its strength and later entries no longer break it. Do not edit entry 0016.
- Suggested revert signals: a coverage drop reaches main after a passing S9; S9 comparisons repeatedly fail because main advanced; most items fall back to a local run.

## Requirements Mapping

| Draft criterion | Design | Status |
|---|---|---|
| CURRENT suite uses the CI baseline when usable | Contract paragraph, `ci-merge-base` value | Met, except runs with no S9 comparison |
| Missing, failed, or incomplete CI baseline falls back to one local run with the reason | Existing reason codes and contract paragraph | Met |
| A gate can run on an identified commit while the next phase proceeds | Follow-up | **Not met; needs owner decision** |
| A failed gate blocks later gates, the pre-review commit, and the PR | Existing in-order execution and stop hook | Met by unchanged behavior |
| No test, threshold, or CI check removed | Local gates unchanged; comparison moved to S9 | Met, with the timing and platform change stated in Q1 |
| Baseline and gate durations recorded | Record them in this item's own evidence; add no standing rule | Partly met |

State flow for a suite: `baseline` read, then either `ci-merge-base` (local gate checks failures and thresholds; S9 compares) or `local-fallback` (local gate checks everything; S9 skips the suite).

## Testing Implications

- Unit: the changed cadence row; `compare` on a CURRENT suite with CI evidence. Existing fallback cases cover the reason codes.
- Contract: the wording suites above, the ledger chain, generator `-Check`, and bundle parity.
- Ledger test: confirm that `RTL-BLOCK-ORDER` still fails when a 0016 block is altered without a later entry recording it.
- End to end: this item can use its own rule. Its Phase 0 reads CI evidence for pester and pytest, and its S9 runs the comparison.

## Automation Feasibility

- Fully automatable: all edits, generation, copying, tests, the baseline read, and the S9 comparison. The baseline and comparison need GitHub access through the existing command.
- Needs a person: the scope decision on the concurrent gate.
- No new credentials, services, or CI jobs.

## Rejected Alternatives

- **Local final gate against the CI baseline:** false platform drops, or a tolerance that weakens the rule.
- **Publishing Jest or bats baselines now:** cost exceeds the benefit.
- **Concurrent gate in this item:** see the Q4 verdict.
- **Concurrent gate in the item's own worktree:** the tree changes during the run, so the result matches no commit.
- **Avoiding all 0016 regions:** would add a second S9 paragraph instead of replacing text.

## Pre-Mortem

- Review checklists: a reviewer could compare local figures with the CI baseline and report a false Blocking drop, or report the undelivered concurrent gate as a missing criterion. Mitigation: edit the `feature-review-workflow` bullet, and settle the acceptance criteria before planning.
- Coverage: a drop could go uncompared if S9 skips a suite wrongly or a run has no S9 comparison. Mitigation: select suites by the recorded `source`, and keep the local baseline where S9 does not compare.
- Mirror parity: two skills have two hand-edited sources, and others are generated. Mitigation: edit sources, run the generator, copy to the bundles, then run `-Check` and the parity tests in the same phase.
- File size: `TestCadenceTier.psm1` has 496 lines and changes in place. Mitigation: add no lines there, and check the size of `runtime-tier-ledger.Tests.ps1` after its edit.
- Test isolation: the ledger test reads repository files, and new `compare` cases could reach the network. Mitigation: use the existing read function and injected seams, with no temporary files.
- CI-only behavior: Pester runs on Windows in CI, PR runs test a merge commit, and docs-only heads publish no artifacts. Mitigation: apply the main-sync and ancestor-run rules in Q1, and compare text after line-ending normalization.
- Evidence: S9 needs one readable `Result JSON:` line in the baseline evidence, and a hand-edited file would give exit 3. Mitigation: write the evidence with `-Format evidence`, commit it in Phase 0, and record any fallback reason.

## Open Questions

1. **Owner decision:** does the owner accept delivering the baseline change alone and moving the concurrent gate to a follow-up issue? If not, the Q4 design applies, its unverified points need a probe first, and the 20-task limit should be reconsidered.
2. Is it acceptable that a Pester coverage drop visible only on Linux is no longer compared, while thresholds still apply locally? The recommendation assumes yes.
3. Should T4 later adopt the same S9 comparison? This has no effect while pester and pytest resolve to CURRENT.
