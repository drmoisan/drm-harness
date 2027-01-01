# Task check: P4-T2 [expect-fail]

Timestamp: 2026-12-31T19-54
Command: launcher `pester` suite, `-TestPath tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 220 passed, 78 failed. Every failure is a new P4-T2 rule element or surface token in a documentation file that P4-T3 to P4-T5 edit; no pre-existing case fails, and the help cases for `scheduling-mode` and `estimate-durations` pass.

## Changed files

- `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`

## Selection and rule

The changed file is a contract test; the selection is that test file itself.

## Static checks

| Step | EXIT_CODE | Findings |
|---|---|---|
| Invoke-Formatter check (`pssa.settings.psd1`) | 0 | no change |
| PSScriptAnalyzer (`pssa.settings.psd1`) | 0 | 0 |

## Expected failures (78, by name)

The rule elements "Under safety_first, hard classes are always edges" and "Under speed_first, no class is hard" fail in the six pinned files and their bundle copies (24 cases). The surface tokens fail in the rule, `parallel-plan`, `parallel-orchestrate`, `parallel-planner`, and `parallel-orchestrator`, source and bundle copy (54 cases). P4-T5 makes them pass.

- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/agents/parallel-orchestrator.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/agents/parallel-planner.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/rules/parallel-orchestration.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/skills/parallel-add/SKILL.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/skills/parallel-plan/SKILL.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in .claude/skills/parallel-run/SKILL.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-add/SKILL.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- carries rule element Under safety_first, hard classes are always edges after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-run/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/agents/parallel-orchestrator.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/agents/parallel-planner.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/rules/parallel-orchestration.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/skills/parallel-add/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/skills/parallel-plan/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in .claude/skills/parallel-run/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-add/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- carries rule element Under speed_first, no class is hard after the pinned sentence in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-run/SKILL.md
- states an owner directive of class scheduling in .claude/agents/parallel-orchestrator.md
- states an owner directive of class scheduling in .claude/agents/parallel-planner.md
- states an owner directive of class scheduling in .claude/skills/parallel-orchestrate/SKILL.md
- states an owner directive of class scheduling in .claude/skills/parallel-plan/SKILL.md
- states an owner directive of class scheduling in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- states an owner directive of class scheduling in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states an owner directive of class scheduling in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md
- states an owner directive of class scheduling in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states defaults to 32 in .claude/rules/parallel-orchestration.md
- states defaults to 32 in extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md
- states estimate-durations in .claude/agents/parallel-planner.md
- states estimate-durations in .claude/skills/parallel-plan/SKILL.md
- states estimate-durations in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states estimate-durations in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states pass scheduling_mode to the scheduling entry point as -Mode in .claude/agents/parallel-planner.md
- states pass scheduling_mode to the scheduling entry point as -Mode in .claude/skills/parallel-plan/SKILL.md
- states pass scheduling_mode to the scheduling entry point as -Mode in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states pass scheduling_mode to the scheduling entry point as -Mode in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json in .claude/agents/parallel-planner.md
- states record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json in .claude/skills/parallel-plan/SKILL.md
- states record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states record scheduling_mode on the planner checkpoint, the manifest, and parallel-scheduling.json in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states safety_first applies the pre-#1294 rule in .claude/agents/parallel-orchestrator.md
- states safety_first applies the pre-#1294 rule in .claude/agents/parallel-planner.md
- states safety_first applies the pre-#1294 rule in .claude/skills/parallel-orchestrate/SKILL.md
- states safety_first applies the pre-#1294 rule in .claude/skills/parallel-plan/SKILL.md
- states safety_first applies the pre-#1294 rule in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- states safety_first applies the pre-#1294 rule in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states safety_first applies the pre-#1294 rule in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md
- states safety_first applies the pre-#1294 rule in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states scheduling-mode in .claude/agents/parallel-planner.md
- states scheduling-mode in .claude/skills/parallel-plan/SKILL.md
- states scheduling-mode in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states scheduling-mode in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states --scheduling safety-first in .claude/agents/parallel-orchestrator.md
- states --scheduling safety-first in .claude/agents/parallel-planner.md
- states --scheduling safety-first in .claude/skills/parallel-orchestrate/SKILL.md
- states --scheduling safety-first in .claude/skills/parallel-plan/SKILL.md
- states --scheduling safety-first in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- states --scheduling safety-first in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states --scheduling safety-first in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md
- states --scheduling safety-first in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states --scheduling safety-first|speed-first in .claude/skills/parallel-plan/SKILL.md
- states --scheduling safety-first|speed-first in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
- states speed_first is the default for a new run in .claude/agents/parallel-orchestrator.md
- states speed_first is the default for a new run in .claude/agents/parallel-planner.md
- states speed_first is the default for a new run in .claude/rules/parallel-orchestration.md
- states speed_first is the default for a new run in .claude/skills/parallel-orchestrate/SKILL.md
- states speed_first is the default for a new run in .claude/skills/parallel-plan/SKILL.md
- states speed_first is the default for a new run in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md
- states speed_first is the default for a new run in extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md
- states speed_first is the default for a new run in extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md
- states speed_first is the default for a new run in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md
- states speed_first is the default for a new run in extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md
