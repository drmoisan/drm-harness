# Task check: P4-T3

Timestamp: 2026-12-31T20-40
Command: see the command list below
EXIT_CODE: 0
Output Summary: generator and drift check clean; `HarnessGeneration.RepoGate.Tests.ps1` 3 passed; the wording test passes every case for both rule copies (70 remaining failures, all in the not-yet-edited skill and agent files and all within the P4-T2 expected list); `test_push_down_claude_resource_contracts.py` 14 passed.

## Changed files

- `scripts/harness-generation/sources/rules/parallel-orchestration.md` (hand-edited source)
- `.claude/rules/parallel-orchestration.md` (generated)
- `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` (generated bundle copy, byte-equal to the generated rule by `cmp`)

## Edits

- `### Integration-cost scheduling (issue #722)`: the pinned paragraph carries "Under safety_first, hard classes are always edges" and "Under speed_first, no class is hard" in place of "Hard classes are always edges"; a new `**Scheduling modes (issue #1294).**` paragraph states both modes, that speed_first is the default for a new run, the `scheduling-mode` resolution, selection of safety_first by an owner directive of class scheduling or `--scheduling safety-first`, and that safety_first applies the pre-#1294 rule; the edge rule, hard-class step, and aggregate cap are scoped to safety_first; a new `**Speed-first rule (issue #1294).**` paragraph states the class table, class-once cost, `cost_class`, benefit, verdict, absent-key behavior, the `conflict_tolerance.speed_first` member, and the `estimate-durations` source; drift behaviour names the recorded mode.
- M4 and `## Concurrency Bound (A7)`: default 32.
- M9: optional `cost_class` enum; new M10 (`scheduling_mode`, absent reads safety_first).
- Orchestrator invariants: new `**Scheduling-mode fields (optional, issue #1294).**` paragraph (`scheduling_mode`, `duration_estimates`, `items[].estimated_minutes`, `cost_class`), including that the no-hard-reason rule for `tolerated_overlaps` applies only when `scheduling_mode` is absent or safety_first; planner P4 refers to it.
- `## Enum Ownership (F6/F7/F8 consume, never extend)` is not edited, as the task states. Its no-hard-reason sentence is qualified by the new invariant paragraph, which names that section, so neither key joins its enums.
- #1288 text (the `## Write Set` read-only rule in `**Soft-overlap handling.**`) is kept unchanged.

## Selection and rule

The changed paths are the rule source and its generated copies; the selection is the contract tests that read them: `HarnessGeneration.RepoGate.Tests.ps1`, `parallel-scheduling-rule-wording.Tests.ps1` (rule copies), and `test_push_down_claude_resource_contracts.py`.

## Commands

| Step | Command | EXIT_CODE | Result |
|---|---|---|---|
| Generate | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1` | 0 | rule and bundle copy rewritten |
| Drift check | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | "harness-generation: no drift" |
| Bundle identity | `cmp` of the generated rule and its bundle copy | 0 | equal |
| pytest selection | launcher `pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` | 0 | 14 passed |
| Pester selection | launcher `pester -TestPath HarnessGeneration.RepoGate.Tests.ps1 parallel-scheduling-rule-wording.Tests.ps1` | 1 | RepoGate 3 passed; wording 236 passed, 70 failed |

The 70 wording failures are compared by name with the P4-T2 expected list (`comm`): 0 names outside it. None names `.claude/rules/parallel-orchestration.md` or its bundle copy, so the wording test passes for both rule copies. The remaining failures belong to P4-T4 and P4-T5.

Markdown is exempt from the file-size tiers; the source is 901 lines.
