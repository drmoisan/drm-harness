# Preflight Fixes - Issue #1328 (final whole-plan preflight, OD-2)

Timestamp: 2026-12-31T16-02
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. `## Design Decisions Carried Into This Plan` (intermediate repository-gate failures bullet) | ordering of expected failures (validator-blind) | The bullet stated that `HarnessGeneration.RepoGate.Tests.ps1` (`reports no drift for any generated target in the working tree`) fails from [P1-T4] or [P1-T6]. `Get-HarnessAgentFileMap` in `scripts/harness-generation/HarnessAgentGeneration.psm1` renders every `.json` source under `scripts/harness-generation/sources/agents/`, so the three agent sources authored in [P1-T3] already produce missing generated targets. The bullet now reads "from [P1-T3] ..., [P1-T4], or [P1-T6] until [P1-T7]". No task, file set, test, or acceptance condition changed.

## Design Check Summary

- Every `C` test name in `## Spec Rule Test Inventory` appears in the [P1-T10] task text, and every `H` test name appears in the [P2-T2] task text (mechanical comparison, no missing name).
- Inventory identifiers S01 to S166 are contiguous; each rule of `spec.md` `## Behavior`, `## Inputs / Outputs`, `## API / CLI Surface`, `## Data & State`, and `## Acceptance Criteria`, and each `user-story.md` acceptance criterion, maps to an implementing task and a named test or a named evidence check.
- Every existing test, test case, and production symbol cited by the plan was located in the tree.

Validation after fixes: branch-current Python CLI `scripts.dev_tools.validate_orchestration_artifacts plan` (run with `VIRTUAL_ENV` unset) and the MCP `validate_orchestration_artifacts` plan route.
