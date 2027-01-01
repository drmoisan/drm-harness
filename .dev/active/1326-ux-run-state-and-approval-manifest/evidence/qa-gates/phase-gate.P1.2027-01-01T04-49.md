# Phase gate: Phase 1

Timestamp: 2027-01-01T04-49
Command: static stages (`poetry run black --check .`, `ruff check`, `pyright`; `npx prettier --check`, `npm run lint`, `npm run typecheck`; `Invoke-PoshQCFormat` with a non-writing seam, `Invoke-ScriptAnalyzer` over every PoshQC-scanned file), contract checks (`generate_codex_agent_variants --check`, `check_quality_tiers`, `Invoke-PoshQCLeakScan`), and the unit stage through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` for `pester -TestPath`, `pytest -n auto`, and `jest-extension`
EXIT_CODE: 0
Mode: inline

Output Summary:

- Formatting: black 1089 files unchanged; prettier clean; PoshQC format no drift.
- Linting: ruff 0; eslint 0; ScriptAnalyzer 1159 files, 0 findings.
- Type checking: pyright 0 errors, 0 warnings; tsc 0 errors.
- Architecture boundaries: the repository defines no dependency-boundary tool for these paths.
- Contract checks: generated Codex variants current; quality tiers valid; leak scan 0 failures.
- Unit stage: Pester 495 passed, pytest 323 passed, Jest 556 passed (33 suites); 0 failed in each. Queue timeouts: 0.
- No stage failed or changed a file, so the gate is one clean pass.

Rule: the unit stage runs the union of the test selections of P1-T1 to P1-T5 (`## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill).

Union:

- Pester: `enforce-orchestration-preimplementation-gate.Tests.ps1`, `-absolute-paths.Tests.ps1`, `.Parity.Tests.ps1`, `-bookkeeping.Tests.ps1` (claude-hooks); `codex-preimplementation-gate-absolute-paths.Tests.ps1`, `enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1` (codex-hooks).
- pytest: `test_validate_ux_state.py`, `test_validate_ux_state_types.py`, `test_ux_state_parity.py`, the ux, parallel, base, and plan-gates `test_validate_orchestration_artifacts_*` files, and the two `test_push_down_*_resource_contracts.py` files.
- Jest: `test/lib/validate/ux-state*`, `test/lib/validate/orchestration-artifacts*`, `test/mcp-tool-inputs*`, and the parallel, epic, repo-automation, discovery, and ux MCP definition tests.
