# 0018: CI baselines and concurrent phase gates

## Summary

reduction: 0018
Date: 2026-12-31
Issue: #1334
Merge commit: pending (PR #1349)

Records two reductions of local waiting time in an orchestrated item:

- R1: for a suite at the CURRENT cadence, the local `Phase 0 baseline` test-suite run is replaced by the CI run on the merge base of `origin/main` and `HEAD` when that run is usable. The strict no-drop comparison of such a suite moves from the local final gate to S9, which compares CI with CI. The local final gate still requires zero failing tests, the thresholds, and tests for new behavior.
- R2: the unit stage of an eligible phase gate runs on a fixed commit in a separate checkout through `Invoke-PhaseGate.ps1`, while the next phase proceeds. The gate still runs the same selection and still blocks later gates, the pre-review commit, and the pull request.

## Reason and Evidence

In the #1294 run on 2026-12-31, the Phase 0 baseline and the first phase gate used about 40 of 75 working minutes, mostly repeating test runs already done. This is one sample. The owner approved both changes.

- Measured on one machine: a local baseline took 520 s for pester and 127 s for pytest, and the CI baseline read took 4 s and 6 s.
- CI runs Pester on Windows. On an unchanged base, 5 of 520 files had lower local coverage than CI, so a local comparison with CI figures would report false drops. A comparison of CI with CI gave no finding for pester and pytest on six recent CI runs. A Pester coverage drop visible only on Linux is no longer compared with a baseline; the thresholds still apply to it locally.
- The research estimates a saving of at most about 11 minutes per item from R2 and about 10.5 minutes from R1, from one sample each.
- Measured in this item's own run, one gate: the concurrent P2 gate took 593 s (587 s of suite run time) and passed on the first run, and P3-T1 overlapped it for all 593 s. The gate itself was 6 s slower than its inline equivalent. The gate and the P3 task check held different locks in that run; under the normal single machine lock the P3 Pester check would have waited about 500 s for the gate, which leaves about 80 s of useful overlap. The benefit of R2 is therefore not established by this sample.

## Files Changed

Every path the item changes outside its feature folder. Each path carries one kind marker: `source`, `generated`, or `bundle copy`; a path this item creates is also marked `created`.

- `.agents/skills/atomic-plan-contract/SKILL.md`, source
- `.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, source
- `.agents/skills/execution-environment/SKILL.md`, source
- `.agents/skills/feature-review-workflow/SKILL.md`, source
- `.agents/skills/test-execution-policy/SKILL.md`, source
- `.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, source (created)
- `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, source
- `.claude/agents/atomic-executor.md`, generated
- `.claude/skills/atomic-plan-contract/SKILL.md`, source
- `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, generated
- `.claude/skills/execution-environment/SKILL.md`, generated
- `.claude/skills/feature-review-workflow/SKILL.md`, source
- `.claude/skills/orchestrate/SKILL.md`, source
- `.claude/skills/test-execution-policy/SKILL.md`, generated
- `.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, generated (created)
- `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, generated
- `.codex/agents/atomic-executor-c1.toml`, generated
- `.codex/agents/atomic-executor-c2.toml`, generated
- `.codex/agents/atomic-executor-c3-elevated.toml`, generated
- `.codex/agents/atomic-executor-c3.toml`, generated
- `.codex/agents/atomic-executor-c4.toml`, generated
- `.codex/agents/atomic-executor.toml`, generated
- `.dev/engineering/process-reductions/0018-ci-baselines-and-concurrent-phase-gates.md`, source (created)
- `.dev/engineering/process-reductions/README.md`, source
- `.dev/potential/promoted/2026-12-31-ci-baselines-and-concurrent-phase-gates.md`, source (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/atomic-executor.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, bundle copy (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, bundle copy
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1`, bundle copy (created)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml`, bundle copy
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`, source
- `extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts`, source
- `extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts`, source
- `scripts/harness-generation/sources/agents/atomic-executor.md`, source
- `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1`, source (created)
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.DefaultSeams.Tests.ps1`, source (created)
- `tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1`, source (created)
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`, source

## Prior Text

### Revert Block: .claude/skills/atomic-plan-contract/SKILL.md

````Current
Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` of its test gate. For each suite mapped in `config/test-cadence.json`, `Invoke-TestCadence.ps1 baseline` reports it: `ci-merge-base` evidence is the baseline, and `local-fallback` requires one local run with the reason code recorded. `jest`, `jest-extension`, and `bats` keep the local run, and so, at CURRENT, does every suite of an orchestration without the S9 comparison (a Codex run, a `child_ci: integration_only` child, or a fast-mode child). A local run is one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run. Each test-suite baseline artifact records the pass and fail counts, the repo-wide coverage, the coverage of each in-scope file, and the elapsed seconds. Every comparison with the `Phase 0 baseline` allows no new failing test and no per-file or repo-wide coverage drop, and uses figures from one platform: at CURRENT, S9 compares CI with CI for a CI baseline, and the final gate judges a drop only against a local baseline. The final gate always requires zero failing tests, the thresholds, and tests for new behavior. A new file has no pre-change run and is judged against the thresholds. Baseline artifact conventions (location + required fields) are defined in `evidence-and-timestamp-conventions`.
````

````Prior
Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` run of its test gate: one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, and one Jest coverage run where TypeScript is in scope. Each test-suite baseline artifact records the pass and fail counts, the repo-wide coverage, and the coverage of each in-scope file. The final gate's run of the same gate is compared with it: no new failing test, no per-file or repo-wide coverage drop, the thresholds still apply, and new behavior is tested. A new file has no pre-change run and is judged against the thresholds. Baseline artifact conventions (location + required fields) are defined in `evidence-and-timestamp-conventions`.
````

### Revert Block: .claude/skills/atomic-plan-contract/SKILL.md

````Current
- **Phase gate (after each phase).** The last task of every phase between Phase 0 and the final QA phase carries the `[phase-gate]` tag, placed after the task ID as `[expect-fail]` is. That task runs stages 1 to 6 of the toolchain loop: format, lint, type check, architecture-boundary tests, and contract checks across the repository, and a unit stage over the union of the test selections of the phase's tasks. The unit stage runs that union in parallel through the test-execution launcher: one `Invoke-PoshQCParallelTest` run through the `pester` suite with `-TestPath` and the union's Pester files, one `pytest -n auto` run of the union's pytest files, and Jest through its normal parallel workers over the union's Jest files. The phase gate measures no coverage. A language whose union is empty records "no selected tests" for its unit stage. On a failure or an auto-fix, fix the cause and restart from step 1; the phase closes only after one clean pass. Its evidence is `<FEATURE>/evidence/qa-gates/phase-gate.P<N>.<timestamp>.md`, which also records the union and the rule that produced it. Phase 0 needs no gate task, and the loop of the final QA phase is its own gate. On Claude Code, a gate with a following non-final phase and no expected failures runs its unit stage concurrently: after the static stages and stage 6 pass on the working tree, the executor commits the phase, starts `Invoke-PhaseGate.ps1 run` (`test-execution-policy` skill) in the background on that commit with the union, and begins the next phase. The gate closes only on its own run: that run exited 0, its result is `passed` for the commit it was started on, and `Invoke-PhaseGate.ps1 check` exits 0. Until then its task stays unchecked and no later gate starts or closes; `check` also exits 0 before the final QA loop. After a failure, fix at the current HEAD, rerun the static stages, commit, and run the gate again; a timeout or a killed run is not a pass and is run again. Every other gate, every Codex gate, and a gate whose checkout cannot be prepared (exit 3) runs inline.
````

````Prior
- **Phase gate (after each phase).** The last task of every phase between Phase 0 and the final QA phase carries the `[phase-gate]` tag, placed after the task ID as `[expect-fail]` is. That task runs stages 1 to 6 of the toolchain loop: format, lint, type check, architecture-boundary tests, and contract checks across the repository, and a unit stage over the union of the test selections of the phase's tasks. The unit stage runs that union in parallel through the test-execution launcher: one `Invoke-PoshQCParallelTest` run through the `pester` suite with `-TestPath` and the union's Pester files, one `pytest -n auto` run of the union's pytest files, and Jest through its normal parallel workers over the union's Jest files. The phase gate measures no coverage. A language whose union is empty records "no selected tests" for its unit stage. On a failure or an auto-fix, fix the cause and restart from step 1; the phase closes only after one clean pass. Its evidence is `<FEATURE>/evidence/qa-gates/phase-gate.P<N>.<timestamp>.md`, which also records the union and the rule that produced it. Phase 0 needs no gate task, and the loop of the final QA phase is its own gate.
````

### Revert Block: .agents/skills/atomic-plan-contract/SKILL.md

````Current
Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` of its test gate. For each suite mapped in `config/test-cadence.json`, `Invoke-TestCadence.ps1 baseline` reports it: `ci-merge-base` evidence is the baseline, and `local-fallback` requires one local run with the reason code recorded. `jest`, `jest-extension`, and `bats` keep the local run, and so, at CURRENT, does every suite of an orchestration without the S9 comparison (a Codex run, a `child_ci: integration_only` child, or a fast-mode child). A local run is one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run. Each test-suite baseline artifact records the pass and fail counts, the repo-wide coverage, the coverage of each in-scope file, and the elapsed seconds. Every comparison with the `Phase 0 baseline` allows no new failing test and no per-file or repo-wide coverage drop, and uses figures from one platform: at CURRENT, S9 compares CI with CI for a CI baseline, and the final gate judges a drop only against a local baseline. The final gate always requires zero failing tests, the thresholds, and tests for new behavior. A new file has no pre-change run and is judged against the thresholds. Baseline artifact conventions (location + required fields) are defined in `evidence-and-timestamp-conventions`.
````

````Prior
Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` run of its test gate: one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, and one Jest coverage run where TypeScript is in scope. Each test-suite baseline artifact records the pass and fail counts, the repo-wide coverage, and the coverage of each in-scope file. The final gate's run of the same gate is compared with it: no new failing test, no per-file or repo-wide coverage drop, the thresholds still apply, and new behavior is tested. A new file has no pre-change run and is judged against the thresholds. Baseline artifact conventions (location + required fields) are defined in `evidence-and-timestamp-conventions`.
````

### Revert Block: .agents/skills/atomic-plan-contract/SKILL.md

````Current
- **Phase gate (after each phase).** The last task of every phase between Phase 0 and the final QA phase carries the `[phase-gate]` tag, placed after the task ID as `[expect-fail]` is. That task runs stages 1 to 6 of the toolchain loop: format, lint, type check, architecture-boundary tests, and contract checks across the repository, and a unit stage over the union of the test selections of the phase's tasks. The unit stage runs that union in parallel through the test-execution launcher: one `Invoke-PoshQCParallelTest` run through the `pester` suite with `-TestPath` and the union's Pester files, one `pytest -n auto` run of the union's pytest files, and Jest through its normal parallel workers over the union's Jest files. The phase gate measures no coverage. A language whose union is empty records "no selected tests" for its unit stage. On a failure or an auto-fix, fix the cause and restart from step 1; the phase closes only after one clean pass. Its evidence is `<FEATURE>/evidence/qa-gates/phase-gate.P<N>.<timestamp>.md`, which also records the union and the rule that produced it. Phase 0 needs no gate task, and the loop of the final QA phase is its own gate. On Claude Code, a gate with a following non-final phase and no expected failures runs its unit stage concurrently: after the static stages and stage 6 pass on the working tree, the executor commits the phase, starts `Invoke-PhaseGate.ps1 run` (`test-execution-policy` skill) in the background on that commit with the union, and begins the next phase. The gate closes only on its own run: that run exited 0, its result is `passed` for the commit it was started on, and `Invoke-PhaseGate.ps1 check` exits 0. Until then its task stays unchecked and no later gate starts or closes; `check` also exits 0 before the final QA loop. After a failure, fix at the current HEAD, rerun the static stages, commit, and run the gate again; a timeout or a killed run is not a pass and is run again. Every other gate, every Codex gate, and a gate whose checkout cannot be prepared (exit 3) runs inline.
````

````Prior
- **Phase gate (after each phase).** The last task of every phase between Phase 0 and the final QA phase carries the `[phase-gate]` tag, placed after the task ID as `[expect-fail]` is. That task runs stages 1 to 6 of the toolchain loop: format, lint, type check, architecture-boundary tests, and contract checks across the repository, and a unit stage over the union of the test selections of the phase's tasks. The unit stage runs that union in parallel through the test-execution launcher: one `Invoke-PoshQCParallelTest` run through the `pester` suite with `-TestPath` and the union's Pester files, one `pytest -n auto` run of the union's pytest files, and Jest through its normal parallel workers over the union's Jest files. The phase gate measures no coverage. A language whose union is empty records "no selected tests" for its unit stage. On a failure or an auto-fix, fix the cause and restart from step 1; the phase closes only after one clean pass. Its evidence is `<FEATURE>/evidence/qa-gates/phase-gate.P<N>.<timestamp>.md`, which also records the union and the rule that produced it. Phase 0 needs no gate task, and the loop of the final QA phase is its own gate.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
- Execute tasks in the exact order written. A concurrent `[phase-gate]` task that stays open while the next phase runs is not a reordering.
````

````Prior
- Execute tasks in the exact order written.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`, concurrently when that section makes it eligible and inline otherwise. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.

**Concurrent phase gate (issue #1334).** For an eligible gate, run the static stages and stage 6, commit the phase, start `Invoke-PhaseGate.ps1 run` in the background on that commit, and begin the next phase. At the first task boundary after the run ends, confirm that the run you started exited 0, that its result is `passed` for the commit it was started on, and that `Invoke-PhaseGate.ps1 check` exits 0; `check` alone does not close a gate. Then write the gate evidence, check the task off, commit, and push. Until then no later gate starts or closes. After a failure, fix at the current HEAD, rerun the static stages, commit, and run the gate again. A timeout or a killed run is not a pass: run the gate again. On exit 3, and for every gate that is not eligible, including every Codex gate, run the gate inline in the order above. Run `check` before the final QA loop, and never delete a result file.
````

````Prior
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
The `Phase 0 baseline` of a suite is its `ci-merge-base` evidence from `Invoke-TestCadence.ps1 baseline`, or one local run of its gate, with the reason recorded, where `## Phase 0 Requirements` of the `atomic-plan-contract` skill states one. The final gate is one run of these gates and requires zero failing tests, the thresholds, and tests for new behavior. It is compared with a local baseline (no new failing test and no per-file or repo-wide coverage drop); against a CI baseline it judges no drop, because S9 compares CI with CI.
````

````Prior
The Phase 0 baseline and the final gate are each one run of these gates, and the final gate is compared with the `Phase 0 baseline`: no new failing test and no per-file or repo-wide coverage drop.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
2. Identify the next unchecked task. Run an open concurrent gate again unless its own run is confirmed as `## Execution Protocol` states.
````

````Prior
2. Identify the next unchecked task.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
- Execute tasks in the exact order written. A concurrent `[phase-gate]` task that stays open while the next phase runs is not a reordering.
````

````Prior
- Execute tasks in the exact order written.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`, concurrently when that section makes it eligible and inline otherwise. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.

**Concurrent phase gate (issue #1334).** For an eligible gate, run the static stages and stage 6, commit the phase, start `Invoke-PhaseGate.ps1 run` in the background on that commit, and begin the next phase. At the first task boundary after the run ends, confirm that the run you started exited 0, that its result is `passed` for the commit it was started on, and that `Invoke-PhaseGate.ps1 check` exits 0; `check` alone does not close a gate. Then write the gate evidence, check the task off, commit, and push. Until then no later gate starts or closes. After a failure, fix at the current HEAD, rerun the static stages, commit, and run the gate again. A timeout or a killed run is not a pass: run the gate again. On exit 3, and for every gate that is not eligible, including every Codex gate, run the gate inline in the order above. Run `check` before the final QA loop, and never delete a result file.
````

````Prior
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
The `Phase 0 baseline` of a suite is its `ci-merge-base` evidence from `Invoke-TestCadence.ps1 baseline`, or one local run of its gate, with the reason recorded, where `## Phase 0 Requirements` of the `atomic-plan-contract` skill states one. The final gate is one run of these gates and requires zero failing tests, the thresholds, and tests for new behavior. It is compared with a local baseline (no new failing test and no per-file or repo-wide coverage drop); against a CI baseline it judges no drop, because S9 compares CI with CI.
````

````Prior
The Phase 0 baseline and the final gate are each one run of these gates, and the final gate is compared with the `Phase 0 baseline`: no new failing test and no per-file or repo-wide coverage drop.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
2. Identify the next unchecked task. Run an open concurrent gate again unless its own run is confirmed as `## Execution Protocol` states.
````

````Prior
2. Identify the next unchecked task.
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
- Execute tasks in the exact order written. A concurrent `[phase-gate]` task that stays open while the next phase runs is not a reordering.
````

````Prior
- Execute tasks in the exact order written.
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`, concurrently when that section makes it eligible and inline otherwise. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
4. **Verify**: Explicitly verify acceptance criteria and run the task check; a `[phase-gate]` task runs the phase gate of `## Test Cadence (Mandatory)`. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.

**Concurrent phase gate (issue #1334).** For an eligible gate, run the static stages and stage 6, commit the phase, start `Invoke-PhaseGate.ps1 run` in the background on that commit, and begin the next phase. At the first task boundary after the run ends, confirm that the run you started exited 0, that its result is `passed` for the commit it was started on, and that `Invoke-PhaseGate.ps1 check` exits 0; `check` alone does not close a gate. Then write the gate evidence, check the task off, commit, and push. Until then no later gate starts or closes. After a failure, fix at the current HEAD, rerun the static stages, commit, and run the gate again. A timeout or a killed run is not a pass: run the gate again. On exit 3, and for every gate that is not eligible, including every Codex gate, run the gate inline in the order above. Run `check` before the final QA loop, and never delete a result file.
````

````Prior
**Task commits (issue #1274).** During the S5 execution delegation only, and not in an R3 remediation delegation, once a task is checked off the executor stages only the paths that task changed or created, with `git add -- <paths>` (or `git -C <abs W> add -- <paths>` when it is bound to a sibling worktree); it never runs `git add -A` or `git add .`, and never stages a path under `.claude/agent-memory/`. It then runs `git commit` with a single-quoted `-m` argument, or with `-F` and a message file under `SCRATCH`, never with a heredoc. After a `[phase-gate]` task passes and is committed, it runs `git push -u origin <branch>`, never a forced push.
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
The `Phase 0 baseline` of a suite is its `ci-merge-base` evidence from `Invoke-TestCadence.ps1 baseline`, or one local run of its gate, with the reason recorded, where `## Phase 0 Requirements` of the `atomic-plan-contract` skill states one. The final gate is one run of these gates and requires zero failing tests, the thresholds, and tests for new behavior. It is compared with a local baseline (no new failing test and no per-file or repo-wide coverage drop); against a CI baseline it judges no drop, because S9 compares CI with CI.
````

````Prior
The Phase 0 baseline and the final gate are each one run of these gates, and the final gate is compared with the `Phase 0 baseline`: no new failing test and no per-file or repo-wide coverage drop.
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
2. Identify the next unchecked task. Run an open concurrent gate again unless its own run is confirmed as `## Execution Protocol` states.
````

````Prior
2. Identify the next unchecked task.
````

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
2. Run `Invoke-PhaseGate.ps1 check` (`test-execution-policy` skill) in the item worktree. A nonzero exit blocks this commit, and so the review and the pull request: return the item to the executor, and never delete a result file to clear it.
3. Stage all modified and new files: `git add -A`. Directly after it, run the repository-local Python CLI `scripts.dev_tools.check_quality_tiers` with `--repo-root <worktree>`, through Poetry in module form; the check reads only tracked and staged files. When the worktree environment lacks `yaml`, run it from the main checkout with an absolute `--repo-root`.

   | Condition | Action |
   |---|---|
   | `quality-tiers.yml` or the script is absent | Skip |
   | Exit 0 | Continue to the commit |
   | Exit 1 with any of QT002 to QT008 | Correct the manifest, stage it, and run the check again before the commit |
   | Any other failure, including QT009 or an import failure | State it in the run's final report and continue; CI still runs the check |

4. Delegate to `Agent(commit-message)` to generate a conventional commit message from the staged diff. The agent is read-only and returns message text only; it does not commit.
5. Commit using the generated message: `git commit -m "<generated message>"`. The `git add` and `git commit` actions remain on the orchestrator.
6. Only after a successful commit may the orchestrator proceed to the `feature-review` delegation.

The review subagent compares against a base branch; uncommitted changes are invisible to the diff tool and cannot be audited.

Memory commit point: run the sequence of `## Agent Memory Commit Points` for this commit. Run it before step 3, so the checked path list, not the implicit `git add -A` inclusion, decides which memory paths the commit carries.
````

````Prior
2. Stage all modified and new files: `git add -A`. Directly after it, run the repository-local Python CLI `scripts.dev_tools.check_quality_tiers` with `--repo-root <worktree>`, through Poetry in module form; the check reads only tracked and staged files. When the worktree environment lacks `yaml`, run it from the main checkout with an absolute `--repo-root`.

   | Condition | Action |
   |---|---|
   | `quality-tiers.yml` or the script is absent | Skip |
   | Exit 0 | Continue to the commit |
   | Exit 1 with any of QT002 to QT008 | Correct the manifest, stage it, and run the check again before the commit |
   | Any other failure, including QT009 or an import failure | State it in the run's final report and continue; CI still runs the check |

3. Delegate to `Agent(commit-message)` to generate a conventional commit message from the staged diff. The agent is read-only and returns message text only; it does not commit.
4. Commit using the generated message: `git commit -m "<generated message>"`. The `git add` and `git commit` actions remain on the orchestrator.
5. Only after a successful commit may the orchestrator proceed to the `feature-review` delegation.

The review subagent compares against a base branch; uncommitted changes are invisible to the diff tool and cannot be audited.

Memory commit point: run the sequence of `## Agent Memory Commit Points` for this commit. Run it before step 2, so the checked path list, not the implicit `git add -A` inclusion, decides which memory paths the commit carries.
````

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
Runtime-tier coverage gate (issue #1244): when the tier evidence of the item records T6 for a suite, or records CURRENT for a suite whose `evidence/baseline/` record has the source `ci-merge-base` (issue #1334), after step 5 records `ci_gate.conclusion == "success"`, S9 runs Invoke-TestCadence.ps1 compare -HeadRunId with the PR-head CI run id recorded in `ci_gate` over that run's coverage artifacts and the CI baseline evidence of the suite, writes the comparison evidence to the feature folder's `evidence/qa-gates/` file whose name starts with ci-coverage-gate. and the clock-read timestamp, and records step9_status as passed only when the compare command exits 0. When compare exits 1 and `origin/main` is ahead of the recorded merge base, first sync main, read the baseline for the new merge base, and compare the new PR run: the drop is a finding if it remains, and when the new merge base has no usable CI baseline, the original result stands. When the head run has no artifacts because the head is docs-only, compare the newest run with a successful `CI full run` job at an ancestor whose diff to the head lists only feature-folder paths. A compare exit 1 is a synthetic Blocking finding handled by ## Remediation Loop — CI-Failure Handling. A compare exit 3 on a completed run (COMPARE_ARTIFACT_MISSING) is also a synthetic Blocking finding, and its remediation runs the local full run with coverage for that suite as the coverage gate. No checkpoint key is added.
````

````Prior
Runtime-tier coverage gate (issue #1244): when the tier evidence of the item records T6 for a suite, after step 5 records `ci_gate.conclusion == "success"`, S9 runs Invoke-TestCadence.ps1 compare -HeadRunId with the PR-head CI run id over that run's coverage artifacts and the CI baseline evidence of the suite, writes the comparison evidence to the feature folder's `evidence/qa-gates/` file whose name starts with ci-coverage-gate. and the clock-read timestamp, and records step9_status as passed only when the compare command exits 0. A compare exit 1 is a synthetic Blocking finding handled by ## Remediation Loop — CI-Failure Handling. A compare exit 3 on a completed run (COMPARE_ARTIFACT_MISSING) is also a synthetic Blocking finding, and its remediation runs the local full run with coverage for that suite as the coverage gate. No checkpoint key is added.
````

### Revert Block: .claude/skills/feature-review-workflow/SKILL.md

````Current
- Baseline fields are read from the plan's `Phase 0 baseline` artifact. When its source is `ci-merge-base`, S9 judges a drop by comparing CI with CI, so a local figure below the CI figure is not a finding; the thresholds still apply. A baseline field is recorded as `N/A - no pre-change run` only for a language or file with no pre-change run (a new file, or an item whose plan predates the `Phase 0 baseline` rule and captured static baselines only), and the comparison line then reads `Baseline: N/A - no pre-change run -> Post-change: <percent>. Change: N/A.`
````

````Prior
- Baseline fields are read from the plan's `Phase 0 baseline` artifact. A baseline field is recorded as `N/A - no pre-change run` only for a language or file with no pre-change run (a new file, or an item whose plan predates the `Phase 0 baseline` rule and captured static baselines only), and the comparison line then reads `Baseline: N/A - no pre-change run -> Post-change: <percent>. Change: N/A.`
````

### Revert Block: .agents/skills/feature-review-workflow/SKILL.md

````Current
- Baseline fields are read from the plan's `Phase 0 baseline` artifact. When its source is `ci-merge-base`, S9 judges a drop by comparing CI with CI, so a local figure below the CI figure is not a finding; the thresholds still apply. A baseline field is recorded as `N/A - no pre-change run` only for a language or file with no pre-change run (a new file, or an item whose plan predates the `Phase 0 baseline` rule and captured static baselines only), and the comparison line then reads `Baseline: N/A - no pre-change run -> Post-change: <percent>. Change: N/A.`
````

````Prior
- Baseline fields are read from the plan's `Phase 0 baseline` artifact. A baseline field is recorded as `N/A - no pre-change run` only for a language or file with no pre-change run (a new file, or an item whose plan predates the `Phase 0 baseline` rule and captured static baselines only), and the comparison line then reads `Baseline: N/A - no pre-change run -> Post-change: <percent>. Change: N/A.`
````

### Revert Block: .agents/skills/evidence-and-timestamp-conventions/SKILL.md

````Current
For a suite whose baseline is read from CI (`## Phase 0 Requirements` and `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back. Either artifact records `Duration seconds:`, the elapsed whole seconds from the clock.
````

````Prior
For a suite at the T4 or T6 runtime tier (issue #1244, `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back.
````

### Revert Block: .claude/skills/evidence-and-timestamp-conventions/SKILL.md

````Current
For a suite whose baseline is read from CI (`## Phase 0 Requirements` and `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back. Either artifact records `Duration seconds:`, the elapsed whole seconds from the clock.
````

````Prior
For a suite at the T4 or T6 runtime tier (issue #1244, `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back.
````

### Revert Block: .agents/skills/execution-environment/SKILL.md

````Current
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`: the child resume and recovery text of issue #1274 in the child-worktree-recovery, epic-run, parallel-orchestrate, and orchestrate skills, the orchestrator-state rule, every atomic-executor copy, and this brief, in every copy.
- `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1`: the CI-baseline and concurrent-gate wording of issue #1334 in the contract, executor, orchestrate, review, evidence, and test-execution surfaces and in this brief.
````

````Prior
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`: the child resume and recovery text of issue #1274 in the child-worktree-recovery, epic-run, parallel-orchestrate, and orchestrate skills, the orchestrator-state rule, every atomic-executor copy, and this brief, in every copy.
````

### Revert Block: .agents/skills/execution-environment/SKILL.md

````Current
- Run-scope record (#1228): after each suite run the launcher writes `artifacts/test-execution/run-scope.<suite>.json` with scope `selection` or `full` and the run's start and end instants; a write failure prints a line starting `TEST_EXECUTION_RUN_SCOPE_UNWRITTEN:` and leaves the exit code unchanged.
- Phase-gate script (#1334): `Invoke-PhaseGate.ps1`, beside the launcher, runs a gate's unit stage on a fixed commit through the launcher of one detached shared clone per repository. The clone lies beneath the machine lock directory and is not a registered worktree. The call names the script by its absolute path in the item worktree, because a direct launcher call inside the clone is denied; results are under `artifacts/phase-gates/`.
````

````Prior
- Run-scope record (#1228): after each suite run the launcher writes `artifacts/test-execution/run-scope.<suite>.json` with scope `selection` or `full` and the run's start and end instants; a write failure prints a line starting `TEST_EXECUTION_RUN_SCOPE_UNWRITTEN:` and leaves the exit code unchanged.
````

### Revert Block: .agents/skills/execution-environment/SKILL.md

````Current
- At CURRENT the `Phase 0 baseline` of `pester` and `pytest` is the CI merge-base evidence when it is usable, and S9 compares CI with CI (issue #1334); `## Phase 0 Requirements` of the `atomic-plan-contract` skill lists the runs that keep the local baseline. At T4 the green CI run on the merge base replaces the local `Phase 0 baseline` run, and a final-QA restart is a scoped pass followed by one full confirmation pass. At T6 there is also no local full run: the local step runs the selection of changed code in coverage mode, and S9 compares the PR-head CI coverage with the baseline in the feature folder's `ci-coverage-gate.` evidence. A Codex run, a `child_ci: integration_only` child, a fast-mode child, and a suite whose CI run publishes no per-file coverage are capped at T4.
````

````Prior
- At T4 the green CI run on the merge base replaces the local `Phase 0 baseline` run, and a final-QA restart is a scoped pass followed by one full confirmation pass. At T6 there is also no local full run: the local step runs the selection of changed code in coverage mode, and S9 compares the PR-head CI coverage with the baseline in the feature folder's `ci-coverage-gate.` evidence. A Codex run, a `child_ci: integration_only` child, a fast-mode child, and a suite whose CI run publishes no per-file coverage are capped at T4.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`: the child resume and recovery text of issue #1274 in the child-worktree-recovery, epic-run, parallel-orchestrate, and orchestrate skills, the orchestrator-state rule, every atomic-executor copy, and this brief, in every copy.
- `tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1`: the CI-baseline and concurrent-gate wording of issue #1334 in the contract, executor, orchestrate, review, evidence, and test-execution surfaces and in this brief.
````

````Prior
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`: the child resume and recovery text of issue #1274 in the child-worktree-recovery, epic-run, parallel-orchestrate, and orchestrate skills, the orchestrator-state rule, every atomic-executor copy, and this brief, in every copy.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Run-scope record (#1228): after each suite run the launcher writes `artifacts/test-execution/run-scope.<suite>.json` with scope `selection` or `full` and the run's start and end instants; a write failure prints a line starting `TEST_EXECUTION_RUN_SCOPE_UNWRITTEN:` and leaves the exit code unchanged.
- Phase-gate script (#1334): `Invoke-PhaseGate.ps1`, beside the launcher, runs a gate's unit stage on a fixed commit through the launcher of one detached shared clone per repository. The clone lies beneath the machine lock directory and is not a registered worktree. The call names the script by its absolute path in the item worktree, because a direct launcher call inside the clone is denied; results are under `artifacts/phase-gates/`.
````

````Prior
- Run-scope record (#1228): after each suite run the launcher writes `artifacts/test-execution/run-scope.<suite>.json` with scope `selection` or `full` and the run's start and end instants; a write failure prints a line starting `TEST_EXECUTION_RUN_SCOPE_UNWRITTEN:` and leaves the exit code unchanged.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- At CURRENT the `Phase 0 baseline` of `pester` and `pytest` is the CI merge-base evidence when it is usable, and S9 compares CI with CI (issue #1334); `## Phase 0 Requirements` of the `atomic-plan-contract` skill lists the runs that keep the local baseline. At T4 the green CI run on the merge base replaces the local `Phase 0 baseline` run, and a final-QA restart is a scoped pass followed by one full confirmation pass. At T6 there is also no local full run: the local step runs the selection of changed code in coverage mode, and S9 compares the PR-head CI coverage with the baseline in the feature folder's `ci-coverage-gate.` evidence. A Codex run, a `child_ci: integration_only` child, a fast-mode child, and a suite whose CI run publishes no per-file coverage are capped at T4.
````

````Prior
- At T4 the green CI run on the merge base replaces the local `Phase 0 baseline` run, and a final-QA restart is a scoped pass followed by one full confirmation pass. At T6 there is also no local full run: the local step runs the selection of changed code in coverage mode, and S9 compares the PR-head CI coverage with the baseline in the feature folder's `ci-coverage-gate.` evidence. A Codex run, a `child_ci: integration_only` child, a fast-mode child, and a suite whose CI run publishes no per-file coverage are capped at T4.
````

### Revert Block: .agents/skills/test-execution-policy/SKILL.md

````Current

## Concurrent Phase Gate

`Invoke-PhaseGate.ps1`, beside the launcher, runs the unit stage of a phase gate on a fixed commit in a separate checkout, so that the next phase can proceed (issue #1334). `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill states when a gate may use it and how the gate closes. Name the script by its absolute path in the item worktree.

- `pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run <phase> <full sha> --suite <suite> [words] [--suite <suite> [words]]` runs the suites in order, each through the launcher of the checkout. The SHA is HEAD or one of its ancestors. The words after a suite name reach the launcher unchanged. Start `Invoke-PhaseGate.ps1 run` as a background command.
- `pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check` judges the newest result of each phase. `Invoke-PhaseGate.ps1 check` passes only when each is `passed` for a commit in HEAD's history.

| Action | Exit codes |
|---|---|
| `run` | 0 passed; 1 failed; 2 invalid input, nothing started; 3 the checkout could not be prepared, so the gate runs inline; 75 the time limit was reached |
| `check` | 0 clean or no results; 1 a newest result is not clean, or a result is unreadable |

- **Checkout.** One detached shared clone per repository at `phase-gate/<key>/checkout` beneath the machine lock directory above, with its own lock. It is reused and is not a registered worktree. Each run forces it to the commit, removes other files except `.venv` and `node_modules`, and reinstalls dependencies only when a lockfile changed or the last installation did not complete. A suite that needs untracked build output fails there and runs inline.
- **Limit.** A run takes at most 60 minutes, including preparation, the checkout lock, and repeated queue timeouts. A suite still running at the limit is stopped.
- **Result.** Each run writes `artifacts/phase-gates/phase-gate.P<N>.<stamp>.json` in the item worktree, as `running` before any checkout work and as `passed`, `failed`, or `timeout` at the end. It records run and queue seconds per suite. A killed run stays `running`. A result is never deleted to clear a blocker: a later clean run of the same phase replaces it. If the script stays unusable while an earlier result blocks `check`, report a blocker.

````

````Prior

````

### Revert Block: .claude/skills/test-execution-policy/SKILL.md

````Current

## Concurrent Phase Gate

`Invoke-PhaseGate.ps1`, beside the launcher, runs the unit stage of a phase gate on a fixed commit in a separate checkout, so that the next phase can proceed (issue #1334). `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill states when a gate may use it and how the gate closes. Name the script by its absolute path in the item worktree.

- `pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run <phase> <full sha> --suite <suite> [words] [--suite <suite> [words]]` runs the suites in order, each through the launcher of the checkout. The SHA is HEAD or one of its ancestors. The words after a suite name reach the launcher unchanged. Start `Invoke-PhaseGate.ps1 run` as a background command.
- `pwsh -NoProfile -File <item worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check` judges the newest result of each phase. `Invoke-PhaseGate.ps1 check` passes only when each is `passed` for a commit in HEAD's history.

| Action | Exit codes |
|---|---|
| `run` | 0 passed; 1 failed; 2 invalid input, nothing started; 3 the checkout could not be prepared, so the gate runs inline; 75 the time limit was reached |
| `check` | 0 clean or no results; 1 a newest result is not clean, or a result is unreadable |

- **Checkout.** One detached shared clone per repository at `phase-gate/<key>/checkout` beneath the machine lock directory above, with its own lock. It is reused and is not a registered worktree. Each run forces it to the commit, removes other files except `.venv` and `node_modules`, and reinstalls dependencies only when a lockfile changed or the last installation did not complete. A suite that needs untracked build output fails there and runs inline.
- **Limit.** A run takes at most 60 minutes, including preparation, the checkout lock, and repeated queue timeouts. A suite still running at the limit is stopped.
- **Result.** Each run writes `artifacts/phase-gates/phase-gate.P<N>.<stamp>.json` in the item worktree, as `running` before any checkout work and as `passed`, `failed`, or `timeout` at the end. It records run and queue seconds per suite. A killed run stays `running`. A result is never deleted to clear a blocker: a later clean run of the same phase replaces it. If the script stays unusable while an earlier result blocks `check`, report a blocker.

````

````Prior

````

### Revert Block: .agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1

````Current
        'CURRENT' = @('ci-merge-base', 'local-full')
````

````Prior
        'CURRENT' = @('local-full', 'local-full')
````

### Revert Block: extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json

````Current
    ".claude/skills/test-execution-policy/scripts/run-test-suite.sh",
    ".claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
````

````Prior
    ".claude/skills/test-execution-policy/scripts/run-test-suite.sh",
````

### Revert Block: extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json

````Current
    ".agents/skills/test-execution-policy/scripts/run-test-suite.sh",
    ".agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
````

````Prior
    ".agents/skills/test-execution-policy/scripts/run-test-suite.sh",
````

### Revert Block: extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts

````Current
  Object.freeze([
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1",
      layer: "codex",
      reason:
        "dot-sources the sibling Invoke-TestSuite.ps1 and helpers from .claude/hooks or .codex/hooks, none of which is in the shared set",
    }),
````

````Prior
  Object.freeze([
````

### Revert Block: extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts

````Current
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(8);
````

````Prior
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(7);
````

### Revert Block: tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1

````Current
    $script:CadenceRow = @{ CURRENT = @('ci-merge-base', 'local-full'); T4 = @('ci-merge-base', 'local-full-scoped-restart'); T6 = @('ci-merge-base', 'local-selection-ci-gate') }
````

````Prior
    $script:CadenceRow = @{ CURRENT = @('local-full', 'local-full'); T4 = @('ci-merge-base', 'local-full-scoped-restart'); T6 = @('ci-merge-base', 'local-selection-ci-gate') }
````

## Revert Steps

1. Apply the blocks: replace each `Current` fence with its `Prior` fence in the named file. Then delete each file marked `created` in `## Files Changed`, and remove the 0018 row from `README.md`.
2. Re-copy mirrors and bundles: run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (write), then copy each source and generated file in `## Files Changed` to its bundle copy.
3. Regenerate Codex variants: run `scripts/dev_tools/generate_codex_agent_variants.py` in module form, then `Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check`, each reporting no drift.
4. Restore pinned hashes: not applicable, because no pinned hash covers a file this entry changes.
5. Restore contract-test literals: the blocks restore the exception count of `push-down-shared-layer.test.ts` and the other edited tests; the created tests are deleted in step 1. The chain-based `RTL-BLOCK-ORDER` check and `ITC-COMPARE-CURRENT-CI-BASELINE` stay valid after the revert, so they carry no block.
6. Run the contract tests: run `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, the wording tests under `tests/scripts/claude-runtime/`, the ledger tests under `tests/scripts/dev-tools/`, the push-down resource contract and pack-manifest tests, and the three push-down Jest files that read the exception list.

## Revert Signals

- A coverage drop reaches main after a passing S9.
- S9 comparisons fail repeatedly because main advanced.
- Most items fall back to a local baseline.
- Failed or timed-out concurrent gates cost more time than the overlap saves.
