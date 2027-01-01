# Task check: P4-T4

Timestamp: 2026-12-31T21-28
Command: see the command list below
EXIT_CODE: 0
Output Summary: the wording test passes every case for the eight edited skill files; the 32 remaining wording failures are agent-file cases from the P4-T2 expected list (P4-T5); `test_parallel_orchestrator_surface_contracts.py` and `parallel-gate-wording.Tests.ps1` pass; pytest selection 496 passed; Jest selection 11 suites, 241 passed.

## Changed files

- `.claude/skills/parallel-plan/SKILL.md` and its bundle copy
- `.claude/skills/parallel-add/SKILL.md` and its bundle copy
- `.claude/skills/parallel-run/SKILL.md` and its bundle copy
- `.claude/skills/parallel-orchestrate/SKILL.md` and its bundle copy

Each bundle copy was written by copying the source and is byte-equal to it (`cmp`).

## Edits

- `parallel-plan`: `argument-hint` adds `[--scheduling safety-first|speed-first]`; `## Cohort Seeding` carries the two-mode pinned paragraph and a `**Scheduling mode (issue #1294).**` paragraph (speed_first default, selection by an owner directive of class scheduling or `--scheduling safety-first`, safety_first applies the pre-#1294 rule, `scheduling-mode`, `estimate-durations`, pass scheduling_mode to the scheduling entry point as -Mode, record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json); `### Seeding procedure` step 1 passes `-Mode` and `-RemediationMinutes` and item `estimated_minutes`, step 4 records `cost_class`, step 6 states default 32, step 7 includes `scheduling_mode` in the `record` `-Entry` object and passes `-Mode` to `reuse-edges`; `## Manifest Authoring` states default 32, M1-M10, `pair_decisions[].cost_class`, and `scheduling_mode`; `## Checkpoint Persistence` names the new optional fields.
- `parallel-add`: two-mode pinned paragraph; the admission reads the recorded `scheduling_mode` (absent reads safety_first) and passes it as `-Mode` to `Get-BlastRadiusConflictEdge` and `test-precedence`; `cost_class` recorded under speed_first; the aggregate cap scoped to safety_first.
- `parallel-run`: two-mode pinned paragraph.
- `parallel-orchestrate`: `## Parallel Manifest Consumption` states default 32 and the optional `scheduling_mode`; a new `### Scheduling mode (issue #1294)` subsection states the speed-first default, safety_first selection, the pre-#1294 rule, and that a running run keeps its recorded mode. The skill keeps 17 `##` headings.

## Selection and rule

The changed paths are Markdown skill files; the selection is every test file under `tests/scripts` and `extensions/drm-harness/test` that names one of them (by `git grep` for the skill paths and `parallel-plan`), plus `parallel-gate-wording.Tests.ps1` and `test_push_down_claude_resource_contracts.py`.

## Commands

| Step | Command | EXIT_CODE | Result |
|---|---|---|---|
| Bundle identity | `cmp` of each source and bundle copy | 0 | equal |
| Heading count | `grep -c '^## '` on `parallel-orchestrate/SKILL.md` | 0 | 17 |
| pytest selection | launcher `pytest` with 25 files, including `test_parallel_orchestrator_surface_contracts.py` | 0 | 496 passed |
| Jest selection | launcher `jest-extension --testPathPatterns=<11 suites>` | 0 | 11 suites, 241 passed |
| Pester selection | launcher `pester -TestPath <25 files>`, including the wording test and `parallel-gate-wording.Tests.ps1` | 1 | 1373 passed, 32 failed |

The 32 Pester failures are compared by name with the P4-T2 expected list (`comm`): 0 names outside it, and every one names `.claude/agents/parallel-planner.md`, `.claude/agents/parallel-orchestrator.md`, or a bundle copy of them. Those files are P4-T5's.

Markdown is exempt from the file-size tiers.
