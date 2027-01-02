# Preflight Fixes - Issue #1328 (round three)

Timestamp: 2026-12-31T15-28
Plan: .dev/active/1328-ux-skills-and-agents/plan.2026-12-30T20-19.md

## Fixes

1. [P1-T6] | stale placement anchor (contradicts the plan's own ordinal-sort rule) | The task placed the new skill entries "after `claude:skill:pr-author` and `codex:skill:pr-author`" and the new agent entries "after the `task-researcher` entries", while the same sentence requires `features` sorted ordinally by `id`. Ordinally, `claude:skill:ux-*` follows `claude:skill:update-status` and `claude:agent:ux-*` follows `claude:agent:typescript-engineer`, so the literal placement would fail the `ordering` rule checked by `HarnessParityMatrix.RepoGate.Tests.ps1`. The text now names `pr-author` and `task-researcher` as shape precedents and states that each entry is inserted at its ordinal position, with the two observed neighbours as examples. The file set, entries, and acceptance condition are unchanged.

Validation after fixes: `scripts.dev_tools.validate_orchestration_artifacts plan` (branch-current Python CLI, run with `VIRTUAL_ENV` unset) and the MCP `validate_orchestration_artifacts` plan route.
