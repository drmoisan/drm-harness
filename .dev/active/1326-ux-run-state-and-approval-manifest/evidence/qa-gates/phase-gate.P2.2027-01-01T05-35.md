# Phase gate: Phase 2

Timestamp: 2027-01-01T05-35
Command: static stages (`poetry run black --check .`, `ruff check`, `pyright`; `npx prettier --check`, `npm run lint`, `npm run typecheck`; `Invoke-PoshQCFormat` with a non-writing seam, `Invoke-ScriptAnalyzer` over every PoshQC-scanned file), contract checks (`generate_codex_agent_variants --check`, `check_quality_tiers`, `Invoke-PoshQCLeakScan`), and the unit stage through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` for `pester -TestPath`, `pytest -n auto`, and `jest-extension`
EXIT_CODE: 0
Mode: inline

Output Summary:

- Formatting: black 1090 files unchanged; prettier clean; PoshQC format no drift.
- Linting: ruff 0; eslint 0; ScriptAnalyzer 1179 files, 0 findings.
- Type checking: pyright 0 errors, 0 warnings; tsc 0 errors.
- Architecture boundaries: the repository defines no dependency-boundary tool for these paths.
- Contract checks: generated Codex variants current; quality tiers valid; leak scan 0 failures.
- Unit stage: Pester 469 passed (11 files), pytest 64 passed, Jest 59 passed (6 suites); 0 failed in each. Queue timeouts: 0.
- Line coverage of `.claude/lib/ux-workflow/` under this union: 72 of 73 for `UxCommon.psm1`, 100% for each of the other eight modules.
- Inventory: every named row for the `ux-workflow` suites is present in the JUnit report.
- No stage failed or changed a file, so the gate is one clean pass.

Rule: the unit stage runs the union of the test selections of P2-T1 to P2-T7 (`## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill).

Union:

- Pester: every `tests/scripts/claude-lib/ux-workflow/*.Tests.ps1` file and `ClaudeLibModuleConvention.Tests.ps1`.
- pytest: `test_push_down_claude_resource_contracts.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_codex_ux_workflow_virtual_directory.py`, `test_push_down_codex_and_agents_virtual_paths.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_codex_core_manifest_closure.py`.
- Jest: `claude-pack-manifest-completeness`, `codex-agents*`, `push-down-bundle-manifest-completeness`, and `push-down-ecosystem-registry` under `test/lib/push-down/`.
