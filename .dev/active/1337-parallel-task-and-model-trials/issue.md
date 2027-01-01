# parallel-task-and-model-trials (Issue #1337)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1337-parallel-task-and-model-trials/ (Issue #1337)

- Issue: #1337
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1337
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

One executor runs every task of a feature in order, although some tasks share no files. The delegation model is chosen per feature phase, so routine tasks use the same model as difficult ones. Whether changing either saves time without adding rework has not been measured.

## Proposed Behavior

1. Trial A: tasks that the plan marks independent, with no shared files, run in separate executors and worktrees, and are merged in plan order.
2. Trial B: routine tasks, such as copying a bundle or updating documentation, use a faster model chosen by an explicit rule.
3. Both are off by default, are enabled per run, and record time, usage, conflicts, and rework for comparison with a normal run.

## Acceptance Criteria (early draft)

- [ ] Both trials are disabled by default, and a disabled run behaves as today.
- [ ] Trial A refuses tasks that share a file, generated output, or dependency.
- [ ] A merge conflict or failure in Trial A falls back to sequential execution without losing committed work.
- [ ] Trial B never applies to tasks with a complexity floor signal.
- [ ] Each trial produces a comparison report with enough detail to decide whether to adopt it.

## Constraints & Risks

Parallel executors can conflict on generated files and shared test output, and add machine load. A faster model may increase rework. Adoption as a default is a later owner decision based on the reports. This depends on the task context blocks and on issues #1332 and #1333.

## Test Conditions to Consider

- [ ] Independence rule for shared, generated, and dependent files
- [ ] One executor fails while another succeeds
- [ ] Trial flags on, off, and invalid

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/parallel-task-and-model-trials/` folder from the template

