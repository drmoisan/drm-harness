# Scope of the branch diff [P4-T5] (AC-25)

Timestamp: 2027-01-01T14-03
Command: git diff --name-status origin/main...HEAD; git status --porcelain
EXIT_CODE: 0
Output Summary:
- Merge base: ebae15e6a4d3a0f141dabacf0a19c176ae1ab63e.
- 34 paths outside the feature folder. They equal the `## Write Set` entries one to one, and each status (create or modify) matches. 30 further paths are in the feature folder.
- `git status --porcelain` was empty before this file was written.
- Excluded files: none in the list. There is no `.claude/settings.json`, checkpoint validator, epic-planner agent file, orchestrator-state rule or source, `config/harness-parity-matrix.json`, `hook-docs-only-diff.ps1`, or existing direct-leg test, parity suite, or fixture.

## Paths outside the feature folder

| Status | Path |
|---|---|
| M | `.agents/skills/epic-plan/SKILL.md` |
| M | `.agents/skills/execution-environment/SKILL.md` |
| A | `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` |
| M | `.claude/hooks/enforce-epic-merge-gate-direct.ps1` |
| M | `.claude/hooks/enforce-epic-merge-gate.ps1` |
| M | `.claude/skills/epic-plan/SKILL.md` |
| M | `.claude/skills/execution-environment/SKILL.md` |
| A | `.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` |
| M | `.codex/hooks/enforce-epic-merge-gate-direct.ps1` |
| M | `.codex/hooks/enforce-epic-merge-gate.ps1` |
| M | `.dev/engineering/process-reductions/0017-epic-fast-mode.md` |
| A | `.dev/potential/promoted/2026-12-31-fast-merge-gate-denies-epic-planner-fan-in.md` |
| A | `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` |
| M | `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1` |
| M | `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1` |
| M | `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md` |
| M | `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` |
| M | `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` |
| M | `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-plan/SKILL.md` |
| M | `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` |
| A | `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct-planner.ps1` |
| M | `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1` |
| M | `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1` |
| M | `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` |
| M | `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` |
| A | `tests/fixtures/epic_merge_gate_direct_planner/decision-table.json` |
| A | `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` |
| A | `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1` |
| A | `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1` |
| A | `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` |
| A | `tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1` |
| A | `tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1` |
| A | `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` |
| A | `tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1` |

## Paths in the feature folder

| Status | Path |
|---|---|
| A | `evidence/baseline/ci-baseline.pester.2027-01-01T11-18.md` |
| A | `evidence/baseline/ci-baseline.pytest.2027-01-01T11-18.md` |
| A | `evidence/baseline/static-baseline.2027-01-01T11-18.md` |
| A | `evidence/baseline/test-cadence-tier.2027-01-01T08-07.md` |
| A | `evidence/other/executor-noted-addition.2027-01-01T12-14.md` |
| A | `evidence/other/preflight-fixes.2027-01-01T08-31.md` |
| A | `evidence/other/preparation-receipt.2027-01-01T08-32.json` |
| A | `evidence/other/preparation-receipt.2027-01-01T08-37.json` |
| A | `evidence/other/task-check.P2-T1.2027-01-01T12-14.md` |
| A | `evidence/other/task-check.P2-T2.2027-01-01T12-19.md` |
| A | `evidence/other/task-check.P2-T3.2027-01-01T12-34.md` |
| A | `evidence/other/task-check.P2-T4.2027-01-01T12-38.md` |
| A | `evidence/other/task-check.P2-T5.2027-01-01T12-42.md` |
| A | `evidence/other/task-check.P2-T6.2027-01-01T12-46.md` |
| A | `evidence/other/task-check.P3-T1.2027-01-01T12-56.md` |
| A | `evidence/other/task-check.P3-T2.2027-01-01T13-04.md` |
| A | `evidence/other/task-check.P3-T3.2027-01-01T13-13.md` |
| A | `evidence/qa-gates/final-jest.2027-01-01T14-02.md` |
| A | `evidence/qa-gates/final-pester.2027-01-01T13-52.md` |
| A | `evidence/qa-gates/final-pytest.2027-01-01T14-00.md` |
| A | `evidence/qa-gates/final-static.2027-01-01T13-40.md` |
| A | `evidence/qa-gates/phase-gate.P1.2027-01-01T11-56.md` |
| A | `evidence/qa-gates/phase-gate.P2.2027-01-01T13-01.md` |
| A | `evidence/qa-gates/phase-gate.P3.2027-01-01T13-38.md` |
| A | `evidence/regression-testing/incident-fail-before.2027-01-01T11-50.md` |
| A | `evidence/regression-testing/incident-pass-after.2027-01-01T13-01.md` |
| A | `issue.md` |
| A | `plan.2027-01-01T03-07.md` |
| A | `research/research.2027-01-01T08-12.md` |
| A | `spec.md` |
