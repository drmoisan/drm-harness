# Parallel Kickoff: follow-up-bugs-20270102

Planned by parallel-planner on 2027-01-02T17:48:00Z. All items are prepared: promoted, active folders created,
research complete, spec and user-story written, atomic plans approved, preflight ALL CLEAR, blast
radii declared and V1/V2-clear. Planning state:
artifacts/orchestration/parallel-planner-state.json (run branch: parallel/follow-up-bugs-20270102-plan).
The items are full-bug items, so no user-story.md exists; spec.md holds the acceptance criteria.

## Invocation Prompt

Run `/parallel-run follow-up-bugs-20270102` to execute this run, or paste the prompt below.

Use the parallel-orchestrator subagent to execute the prepared run whose manifest is
.dev/parallel/follow-up-bugs-20270102/parallel.md on the plan-home branch parallel/follow-up-bugs-20270102-plan. Each item
resumes at atomic execution from its committed plan-path on its own pushed feature branch rather
than re-planning, and each item opens its own pull request against main.

Run conditions:

- Start condition: launch no item before the main session reports that release 3.0.0 is published.
  The release merged as 9d5094026. It changes version values only (package manifests, lock files,
  and two Codex configuration pins), and every plan was assessed as fresh against that commit. It
  does not make a plan stale.
- Item 1382 also delivers #1391 (issue combination). One child and one pull request cover both, and
  the pull request closes both issues. The separate 1391 branch is not an item and opens no pull request.
- Item 1382 has a stop rule: one command text that changes from denied to allowed stops the work.
  Do not relax it. The #1391 admission is exactly one file path; do not widen it.
- Item 1376 is accepted on a CI measurement (`OUTLIERS_OK` from a full CI run of the pull request
  head), not on a local time. No test is weakened.
- All items are in cohort 0. Concurrency of test suites is limited by the CPU budget of the
  test-execution launcher. Full CI stays within 15 minutes.
- `.dev/parallel/follow-up-bugs-20270102/parallel-scheduling.json` does not exist: the preimplementation
  gate refused the write. Edges are recomputed when an item is added.
- `.claude/settings.json` of the main checkout holds an uncommitted owner change. Never commit,
  revert, or include it.

## Item Summary

| issue_num | feature_folder | cohort | complexity | branch | plan-path |
| --- | --- | --- | --- | --- | --- |
| 1375 | .dev/active/1375-codex-publisher-core-pack-omits-library-folders | 0 | C2 | bug/codex-publisher-core-pack-omits-library-folders-1375 | .dev/active/1375-codex-publisher-core-pack-omits-library-folders/plan.2027-01-02T11-50.md |
| 1376 | .dev/active/1376-pester-files-exceed-60s-with-concurrent-workers | 0 | C3 | bug/pester-files-exceed-60s-with-concurrent-workers-1376 | .dev/active/1376-pester-files-exceed-60s-with-concurrent-workers/plan.2027-01-02T11-50.md |
| 1377 | .dev/active/1377-docs-analyzers-leave-inputs-unsorted | 0 | C3 | bug/docs-analyzers-leave-inputs-unsorted-1377 | .dev/active/1377-docs-analyzers-leave-inputs-unsorted/plan.2027-01-02T11-50.md |
| 1382 | .dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes | 0 | C3 | bug/hook-reader-still-joins-lines-after-even-backslashes-1382 | .dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/plan.2027-01-02T12-36.md |

## Integrity

planning_commit: b45e6ac4817b10738c6e137ddd6ed884241cfdf0

| plan-path | plan-hash |
| --- | --- |
| .dev/active/1375-codex-publisher-core-pack-omits-library-folders/plan.2027-01-02T11-50.md | 561c2290ffba1dc7100f77ac7f81eb615f5d1cff |
| .dev/active/1376-pester-files-exceed-60s-with-concurrent-workers/plan.2027-01-02T11-50.md | 400e0ce9c89c08dd069ccd2043876b51efa9c89d |
| .dev/active/1377-docs-analyzers-leave-inputs-unsorted/plan.2027-01-02T11-50.md | eb5b0bbbcd7f932e16f25462344060905cccdeb4 |
| .dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/plan.2027-01-02T12-36.md | 91acc237653bb316da7e5390199b834193a6813c |
