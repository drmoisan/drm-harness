# Task check: P4-T5

Timestamp: 2026-12-31T21-37
Command: see the command list below
EXIT_CODE: 0
Output Summary: `parallel-scheduling-rule-wording.Tests.ps1` passes with no failure (the 78 P4-T2 expected failures are cleared); `test_parallel_orchestrator_surface_contracts.py` and `test_push_down_claude_resource_contracts.py` pass; pytest selection 76 passed; Pester selection 478 passed, 0 failed.

## Changed files

- `.claude/agents/parallel-planner.md` and its bundle copy
- `.claude/agents/parallel-orchestrator.md` and its bundle copy

Each bundle copy was written by copying the source and is byte-equal to it (`cmp`). Both agents are `native` in `config/harness-parity-matrix.json`, so no generator step applies.

## Edits

- `parallel-planner`: the pinned rule paragraph carries both rule elements (`Under safety_first, hard classes are always edges`; `Under speed_first, no class is hard`); a `**Scheduling mode (issue #1294).**` paragraph under `## Upstream Library Invocation` states the speed_first default, safety_first selection by an owner directive of class scheduling or `--scheduling safety-first`, that safety_first applies the pre-#1294 rule, resolving the mode with `scheduling-mode` (honoring a `scheduling` owner directive through `-DirectiveMode` and recording the `OWNER-DIRECTIVE-DECISION:` line), running `estimate-durations`, passing scheduling_mode to the scheduling entry point as -Mode where `Get-BlastRadiusConflictEdge` is described, including `scheduling_mode` in the `record` `-Entry` object, and recording scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json; `## Checkpoint Persistence` names the new optional fields.
- `parallel-orchestrator`: the pinned rule paragraph carries both rule elements; a scheduling-mode paragraph under `## Cohort Scheduling` states the default, the selection, the pre-#1294 rule, and the recorded mode for `/parallel-add`, `test-precedence -Mode`, drift, and `reuse-edges -Mode` (reason `scheduling_mode_changed`, confirmed in `ParallelAdmissionPrecedence.psm1`); `## Checkpoint Persistence` names the new optional fields.
- Heading counts are unchanged: `parallel-orchestrator.md` 9 `##` headings (the nine `AGENT_HEADINGS`), `parallel-planner.md` 7.

## Selection and rule

The changed paths are two Markdown agent files. The selection is the plan's acceptance tests plus the tests that pin the planner agent and the owner-directive wording: Pester `parallel-scheduling-rule-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `owner-directives-skill-contract.Tests.ps1`; pytest `test_parallel_orchestrator_surface_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_parallel_planner_surface_contracts.py`, `test_parallel_planner_surface_contracts_landed.py`. The P4-T4 selection already covered the other tests that name these agents through the skill paths.

## Commands

| Step | Command | EXIT_CODE | Result |
|---|---|---|---|
| Bundle identity | `cmp` of each source and bundle copy | 0 | equal |
| pytest selection | launcher `pytest` with the four files | 0 | 76 passed |
| Pester selection | launcher `pester -TestPath <three files>` | 0 | 478 passed, 0 failed (three shard logs; workers=3) |

Markdown is exempt from the file-size tiers.
