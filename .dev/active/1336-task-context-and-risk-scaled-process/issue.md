# task-context-and-risk-scaled-process (Issue #1336)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1336-task-context-and-risk-scaled-process/ (Issue #1336)

- Issue: #1336
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1336
- Last Updated: 2026-12-31
- Work Mode: full-feature

## Problem / Why

Two parts of the process do not scale with the work. In the #1294 run, about 22 of 75 working minutes went to finding and reading code, although planning had already located it. Separately, a bug outside the 1 to 3 file small path receives the full research, specification, planning, and review process whatever its risk.

## Proposed Behavior

1. Each plan task carries the exact files, functions, and line anchors or signatures it needs, taken from what the planner already read, so that a fresh agent can also take over at any task.
2. Route selection considers risk as well as file count. Low-risk work with a clear cause uses a shorter path: a brief plan, one check, the tests, and an independent review. Work touching gates, contracts, security, concurrency, or data keeps the full process.
3. An item moves to the full process when execution shows more risk than assessed.

## Acceptance Criteria (early draft)

- [ ] Plan tasks that change code carry a bounded context block, and the plan validator checks its presence for new plans.
- [ ] Existing plans without the block remain valid.
- [ ] A deterministic rule selects the shorter path from recorded risk signals, and any floor signal forces the full path.
- [ ] The shorter path keeps task tests, the final QA loop, independent review, and CI.
- [ ] Escalation to the full path is defined and tested.

## Constraints & Risks

Line anchors become stale as earlier tasks edit files, so anchors need symbol names too. Longer plans add context cost. A small path (minor-audit) already exists and should be extended rather than duplicated.

## Test Conditions to Consider

- [ ] Risk rule for each floor signal, no signal, and unknown input
- [ ] Escalation during execution
- [ ] Plan validation with and without context blocks

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/task-context-and-risk-scaled-process/` folder from the template

