# `parallel-task-and-model-trials` — User Story

- Issue: #1337
- Owner: drmoisan
- Status: Draft
- Last Updated: 2027-01-01T06-26

## Story Statement

As the repository owner, I want to try parallel tasks and a faster model on selected runs, and to receive a report from each trial, so that I can decide from measurements whether to adopt either one.

## Problem / Why

Tasks in S5 run one at a time and on one model, even when two tasks are independent or a task is routine. Either change could save time, but each has a risk: parallel work can conflict, and a faster model can cause rework. The effect has not been measured. Waiting for the machine test lock could also remove the gain from parallel work.

## Personas & Scenarios

- **Owner:** turns on a trial for one run, reviews the report, and decides on adoption.
- **Orchestrator:** checks whether tasks qualify, runs them, and records the results.

**Two independent tasks succeed.** The owner adds `Parallel task trial: true.` to a kickoff. Two tasks qualify and run in separate worktrees. Both branches merge, and the phase gate tests the result.

**One task fails.** The successful task is merged. The failed task's commits stay on its branch, and the normal executor does that task in sequence.

**Two tasks do not qualify.** They edit the same file. The trial is refused with a code, and the tasks run in sequence.

**A routine task uses the faster model.** The owner adds `Routine model trial: true.` to a kickoff. A documentation task with no complexity floor signal runs on the faster model. If it fails, the normal model finishes it and the report counts the rework.

**No trial is requested.** The run proceeds as it does today.

## Acceptance Criteria

- [x] Without a kickoff line, neither trial runs and the run behaves as it does today.
- [x] Tasks that share a file, a generated output, or a dependency are not run in parallel.
- [x] After a merge conflict or a failed task, the work is completed in sequence and no committed work is lost.
- [x] A task with a complexity floor signal never runs on the faster model.
- [x] Each trial's report shows time, queue time, usage, conflicts, fallbacks, and rework, and marks missing figures as `not recorded`.
- [x] The pull request tells the owner that an enforcement hook changed, and why. PR-dependent: checked after the pull request exists and before the merge.

`spec.md` names the tests that verify these criteria.

## Non-Goals

- Running a live trial, or making either trial a default.
- More than two parallel tasks.
- Trials in epic children, parallel items, remediation cycles, or small-path runs.
- Codex support.
- Changes to settings, permissions, the test launcher, or the batch-budget hooks.
