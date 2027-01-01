# preflight-reports-test-gaps-incrementally (Issue #1332)

- Date captured: 2026-12-31
- Author: repository owner
- Status: Promoted -> .dev/active/1332-preflight-reports-test-gaps-incrementally/ (Issue #1332)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1332
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1332
- Last Updated: 2026-12-31
- Work Mode: full-bug

## Summary

The atomic-executor single-pass preflight does not report every test-coverage gap in a plan at once. Each preflight round returns a different subset of missing named tests (spec rules, fields, or error codes with no failing test row), so a plan that receives its one permitted planner revision fails the next round on new gaps, and preparation halts with `validator_failed`. Preflight must find all test gaps in one pass, so that one planner revision is sufficient.

## Environment

- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: preparation-mode and standalone orchestrations with `DIRECTIVE: PREFLIGHT VALIDATION ONLY`; epic `ux-gated-workflow` (#1325), parallel run `open-bugs-20261230`, and standalone #1294
- Data source or fixture: plans for #1294, #1298, #1326, #1327, #1328, #1330

## Steps to Reproduce

1. Prepare a C3 feature whose spec states many rules, fields, and error codes.
2. Run preflight round one; it returns `PREFLIGHT: REVISIONS REQUIRED` with a set of missing-test defects.
3. Apply one planner revision that fixes exactly those defects, then run preflight again.
4. Observe that the next round reports a new, previously unreported set of missing tests.

## Expected Behavior

Preflight round one enumerates every spec rule, field, and error code, maps each to a named test row, and reports every unmapped item as a `PREFLIGHT-DEFECT:` line in that single round. After one revision that fixes the full list, round two returns `PREFLIGHT: ALL CLEAR` unless the revision itself introduced a defect.

## Actual Behavior

Observed on 2026-12-30 and 2026-12-31:

- #1294: four consecutive rounds each reported different missing tests (scheduling_mode pass-through, `-Mode` wording, AC-13 path scope, test-file size and working-tree read). Each round needed a new owner `extra_planner_revision` directive.
- #1298: three rounds. Round two found GIT_FAILED and detached-HEAD rows. Round three found the `Resolve-StandaloneWorktreeRunRecord` call rows and the parallel-checkpoint-root row. Round four, after a planner revision that was instructed to map every spec rule to a test first, found a detached-record planner-root row and missing `deferral` and `DONE` tokens for AC-23.
- #1326, #1327, #1328, #1330: two rounds plus an owner revision each, with new missing-test sets found every round (for #1328, six skill rules in P1-T10 after earlier rounds).

Every defect was a missing test for a stated requirement, not a design defect. The pattern repeated even when the planner was told to build a full spec-to-test map before returning.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: `PREFLIGHT: REVISIONS REQUIRED` after each revision, with a new `PREFLIGHT-DEFECT:` set each time; preparation then halts with `blocked_reason: validator_failed`.

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

- Preflight appears to sample coverage rather than enumerate it: the executor reviews tasks and reports the first gaps it notices, so the gaps reported depend on the reading order and attention in that pass.
- The planner and the preflight executor do not share a deterministic definition of "requirement that needs a test". Neither produces an artifact listing every spec rule, field, and error code, so neither side can check completeness against the other.
- The at-most-one-return rule of `### Single-Pass Preflight` in the `atomic-plan-contract` skill assumes round one is complete; incremental reporting breaks that assumption.
- Files to inspect: `.claude/skills/atomic-plan-contract/SKILL.md` (Single-Pass Preflight), `.claude/agents/atomic-executor.md` and `.claude/agents/atomic-planner.md` (preflight and planning duties), their generator sources under `scripts/harness-generation/sources/`, and the Codex mirrors.

## Proposed Fix / Validation Ideas

- [ ] Add a requirement inventory as a plan artifact. The planner writes a machine-readable list of every spec rule, field, and error code (with spec line anchors), and maps each to the named test rows that cover it.
- [ ] Make preflight coverage exhaustive. Preflight first derives its own inventory from the spec independently, diffs it against the plan's inventory and test rows, and reports every unmapped or uncovered item in round one. It does not stop at the first gaps found.
- [ ] Add a deterministic validator check that every inventory entry maps to at least one test row present in the plan, so missing mappings are caught mechanically before the model preflight runs.
- [ ] Unit coverage areas: the inventory validator (complete, missing entry, entry without a test row, test row naming an unknown entry).
- [ ] Integration scenario to retest: re-run preparation of #1298 or #1328 from their recorded plans and confirm that one revision reaches `PREFLIGHT: ALL CLEAR`.
- [ ] Manual verification notes: compare round-one defect counts before and after the change on the same plan.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
