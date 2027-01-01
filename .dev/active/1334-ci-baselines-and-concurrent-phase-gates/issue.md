# ci-baselines-and-concurrent-phase-gates (Issue #1334)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1334-ci-baselines-and-concurrent-phase-gates/ (Issue #1334)

- Issue: #1334
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1334
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

Orchestrated features spend substantial time on test runs that repeat work already done. In the #1294 run on 2026-12-31, the full-suite Phase 0 baseline took about 20 minutes although CI had already run the suites on the same base commit, and the first phase gate took about 19 minutes while mostly repeating tests that had passed in the task checks. Together they used about 40 of 75 working minutes. These figures come from one feature.

## Proposed Behavior

1. For every suite, read the Phase 0 baseline from the green CI run on the merge base. Today this applies only to suites at the T4 and T6 cadences. Keep one local run as the fallback when no usable CI run or artifact exists.
2. Let the next phase start while the previous phase gate runs. A gate failure is fixed before any later phase gate can close, and every gate must be clean before review.
3. Record baseline and gate durations so the effect can be measured.

## Acceptance Criteria (early draft)

- [ ] A suite at the CURRENT cadence takes its baseline from the CI run on the merge base when that run and its artifacts are usable.
- [ ] A missing, failed, or incomplete CI baseline falls back to one local run and records the reason.
- [ ] A phase gate can run while the next phase proceeds, against an identified commit.
- [ ] A failed gate blocks closing any later gate, the pre-review commit, and the pull request.
- [ ] No test, coverage threshold, or CI check is removed.

## Constraints & Risks

A gate must test a fixed commit, not a working tree that is changing under it; an isolated checkout or equivalent is needed. Two test runs at once can overload the machine or collide on shared output paths such as artifacts/pester. Issue #1332 edits another section of the same contract skill.

## Test Conditions to Consider

- [ ] CI baseline usable, missing, failed, and lacking coverage
- [ ] Gate passes, fails, and times out while the next phase is in progress
- [ ] Concurrent runs do not share output paths

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/ci-baselines-and-concurrent-phase-gates/` folder from the template

