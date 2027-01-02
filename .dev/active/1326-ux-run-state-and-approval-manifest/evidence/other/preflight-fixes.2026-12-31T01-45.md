# Preflight Fixes — Issue #1326

Timestamp: 2026-12-31T01-45
Plan: .dev/active/1326-ux-run-state-and-approval-manifest/plan.2026-12-30T20-18.md
Directive: PREFLIGHT VALIDATION ONLY (single-pass preflight; no task executed, no box checked)

## Fixes Applied In Place (task text only)

1. [P0-T2] | unsatisfiable literal, meaning preserved | The acceptance asked for per-file Pester coverage of all four `enforce-orchestration-preimplementation-gate.ps1` copies. `config/poshqc-coverage.json` roots include `.claude/hooks` and `.codex/hooks` but not `extensions/drm-harness/resources/`, so the two bundle copies have no coverage figure. The acceptance now names the two measured copies and states why the bundle copies are not measured.
2. [P3-T2] | unsatisfiable literal, meaning preserved | The no-drop comparison for "the four gate copies" now names the two measured copies (`.claude/hooks/` and `.codex/hooks/`), matching fix 1.
3. [P2-T6] | stale shape of a cited file | `quality-tiers.yml` entries require the keys `path`, `tier`, and `rationale` (`ENTRY_KEYS` in `scripts/dev_tools/quality_tiers_contract.py`; a missing key is QT003). The task now adds a non-empty `rationale` with the entry, so `check_quality_tiers.py` can exit 0.
4. [P1-T5] | missing asserting-test disposition and ambiguous location | Named the two existing tests that pin the Codex gate copy and its bundle copy at 500 lines or fewer (`enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` test `keeps <File> at or under 500 lines in the repository and the bundle`; `legacy-codex-hook-contracts.Tests.ps1` test `parse-checks each root and bundled hook and keeps every file within 500 lines`) with disposition unchanged: the Codex copy goes from 499 to exactly 500 lines. Added the constraint that the append adds exactly one physical line and the comment edit adds none. Named the file and context for the new first-element `It` (`enforce-orchestration-preimplementation-gate.Tests.ps1`, context `issue #535 checkpoint write exemptions`).
5. [P2-T5] | access mechanism for a cited symbol | `$script:MECHANICAL_BLOCKED_REASONS` in `.claude/lib/orchestrator-state/OrchestratorState.psm1` is not exported (`Export-ModuleMember -Function` only). The task now states the read: import with `-PassThru` and invoke a scriptblock in the returned module's scope, keeping the no-copied-list requirement and the task's file set.

## Re-validation

- `mcp__drm-harness__validate_orchestration_artifacts` (artifact_type plan): ok.
- `poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan> --workspace-root .`: exit 0.
