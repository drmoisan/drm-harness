# Phase gate P1 (P1-T6)

Timestamp: 2026-12-31T21-41
Command: sh SCRATCH/issue-1301-gate.sh; then run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1

Union: `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` (rule: union of the test selections of the Phase 1 tasks; each changed only that test file). Python: no selected tests.

## Stages (one pass, no tree change)

| Stage | Command | Exit code |
|---|---|---|
| Format (PowerShell) | Invoke-PoshQCFormat -Root | 0 (porcelain empty after) |
| Format (Python) | poetry run black --check . | 0 |
| Format (TypeScript) | npm run format:check; prettier --check in extensions/drm-harness | 0; 0 |
| Lint | Invoke-PoshQCAnalyze -Root (no findings); poetry run ruff check; npm run lint (root and extension) | 0; 0; 0; 0 |
| Type check | poetry run pyright (0 errors); npm run typecheck (root and extension) | 0; 0; 0 |
| Architecture boundary | no dependency-cruiser or equivalent configuration exists at the root or extension; poetry run python -m scripts.dev_tools.check_quality_tiers | 0 |
| Contract checks | Invoke-HarnessGeneration.ps1 -Check (no drift); generate_codex_agent_variants --check; Invoke-PoshQCLeakScan -Root (0 failures) | 0; 0; 0 |
| Unit | Pester selection over the union | 1 (expected) |

`npm ci` was run at the root and in extensions/drm-harness first because the worktree had no node_modules; no tracked file changed.

Output Summary:
- Unit stage: 30 tests, 27 passed, 3 failed. The only failures are the three expected failures that P2-T1 makes pass:
  - `returns an empty string for an existing file whose read emits nothing`
  - `declines with CHECKPOINT_PRESENT for a zero-byte root checkpoint`
  - `declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree`
