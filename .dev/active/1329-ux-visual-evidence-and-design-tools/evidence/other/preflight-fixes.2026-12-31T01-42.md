# Preflight Fixes

Timestamp: 2026-12-31T01-42
Plan: .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md
Signal: PREFLIGHT: REVISIONS REQUIRED (substantive defects returned separately to the planner)

## Fixes Applied In Place

1. [P1-T1] | validator-blind: changed-behavior test outside the file set | `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1` discovers every `.psm1` under `.claude/lib` from disk and asserts the module-scope error-preference guard, `-ErrorAction Stop` on column-0 imports, and the help-block convention token. Added a sub-bullet naming the suite with disposition "unchanged, and the new module satisfies it", and added the suite to the task-check acceptance. The assertion meaning is unchanged: the final Pester gate already required this suite to pass.
2. [P1-T2] | validator-blind: changed-behavior test outside the file set | Added `ClaudeLibModuleConvention.Tests.ps1` to the task-check acceptance for `UxEvidenceCapture.psm1`.
3. [P2-T2] | validator-blind: changed-behavior test outside the file set | Added `ClaudeLibModuleConvention.Tests.ps1` to the task-check acceptance for `UxPenpotObservation.psm1`.
4. [P2-T3] | validator-blind: changed-behavior test outside the file set | Added `ClaudeLibModuleConvention.Tests.ps1` to the task-check acceptance for `UxPenpotJournal.psm1`.

## Validation

- `mcp__drm-harness__validate_orchestration_artifacts` (artifact_type plan): ok before the fixes.
- `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_orchestration_artifacts.py plan <plan>`: exit 0 before the fixes and exit 0 after the fixes; the MCP validator also returned ok after the fixes.
