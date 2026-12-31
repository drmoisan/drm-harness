# cpu-based-local-test-admission (Issue #1339)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1339-cpu-based-local-test-admission/ (Issue #1339)

- Issue: #1339
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1339
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

The local test launcher holds one machine-wide lock, so at most one suite runs at a time, whatever it costs. The owner stated on 2026-12-31 that the purpose of the limit was excessive CPU usage, and that suites may run together when CPU usage allows it.

With six orchestrations running on 8 cores on 2026-12-31, a full Pester suite used a steady 4.2 cores and the whole machine stood at about 60 to 75 percent, while five other test runs waited, some of them small selections. This was one sample of about one minute. A full pytest run (`-n auto`) and a full Jest run were not measured; both start enough workers to use most or all cores.

A waiting run gives up after 90 seconds with exit 75 and must be started again, so agents write retry loops and poll.

## Proposed Behavior

1. Replace the single machine-wide lock with admission by CPU budget: a run starts when its expected CPU cost fits the free budget, and otherwise waits.
2. Estimate the cost from the suite and its scope (full or selection), because load measured at the start of a run does not show the load it is about to add.
3. Keep overload protection: two runs that together exceed the budget do not overlap.
4. Admit waiting runs in a fair order so that none is starved by smaller runs.
5. Keep mutual exclusion for runs that share output, for example two runs of the same suite in one worktree.
6. Keep a configuration value that restores one suite at a time.

## Acceptance Criteria (early draft)

- [ ] A small selection runs while a full Pester suite is running and the budget allows it.
- [ ] Two runs whose combined estimated cost exceeds the budget never overlap.
- [ ] A run whose cost exceeds the whole budget is still admitted when nothing else runs.
- [ ] A waiting full suite is admitted in bounded order and is not overtaken indefinitely by smaller runs.
- [ ] Runs that share output paths never overlap.
- [ ] Budget held by a process that crashed or was killed is released.
- [ ] Worker counts, test selection, coverage, and excluded lanes are unchanged.
- [ ] The per-suite costs in the configuration are based on recorded measurements.
- [ ] The hooks that report a busy lock follow the same admission rule as the launcher.

## Constraints & Risks

Too low an estimate overloads the machine and can cause timing-sensitive tests to fail; estimates should be conservative. Memory is a second limit on this machine (23 GB). Admission must be atomic across processes. During rollout, worktrees on older commits still use the old single lock, so old and new launchers must not both admit full suites. The launcher, hooks, and skill have Claude, Codex, and bundle copies.

## Test Conditions to Consider

- [ ] Admission decision for fits, does not fit, larger than the budget, and empty machine
- [ ] Order of waiting runs and starvation
- [ ] Holder crash, stale record, and concurrent acquisition
- [ ] Shared output in one worktree and separate output in two worktrees
- [ ] Old launcher and new launcher on one machine
- [ ] Invalid, missing, and single-suite configuration

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/cpu-based-local-test-admission/` folder from the template

