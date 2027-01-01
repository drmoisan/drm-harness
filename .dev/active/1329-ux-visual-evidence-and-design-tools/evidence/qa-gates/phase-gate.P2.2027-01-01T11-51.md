# Phase gate: Phase 2

Timestamp: 2027-01-01T11-37
Command: static stages and contract checks as listed below, then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` for `pester -TestPath <union>`, `pytest -n auto <union>`, and `jest-extension <union>`
EXIT_CODE: 0 for every stage
Mode: inline, on the commit of P2-T7 (`a141e964a`)

Output Summary:

- Stage 1, formatting: `poetry run black --check .` 1090 files unchanged; `npm run format:check` and the extension prettier check clean; PowerShell format (check only, every PoshQC-scanned file) 1197 files, 0 would change.
- Stage 2, linting: `ruff check` 0; eslint (repository and extension) 0; PSScriptAnalyzer 1189 files, 0 findings.
- Stage 3, type checking: pyright 0 errors, 0 warnings; tsc (repository, extension, and extension tests) 0 errors.
- Stage 4, architecture boundaries: the repository defines no dependency-boundary tool for these paths.
- Stage 5, unit tests: Pester 567 passed, 0 failed, 0 skipped; pytest 58 passed, 0 failed; Jest 1 suite, 24 passed, 0 failed.
- Stage 6, contract checks: `scripts.dev_tools.check_quality_tiers` exit 0 (43 entries, 43 discovered projects); `generate_codex_agent_variants --check` exit 0; `Invoke-HarnessGeneration.ps1 -Check` no drift; leak scan 0 failures.
- Stage 7 runs in CI.
- No stage failed or changed a file (`git status --porcelain` identical before and after the static stages), so the gate is one clean pass. No bundle refresh was needed.
- Informational line coverage in this selection: `Invoke-UxEvidenceCapture.ps1` 34 of 34, `Invoke-UxPenpotAdapter.ps1` 92 of 92, `UxChromeResolution.psm1` 44 of 46 (95.65%), `UxEvidenceCapture.psm1` 148 of 150 (98.67%), `UxPenpotJournal.psm1` 135 of 147 (91.84%), `UxPenpotObservation.psm1` 114 of 114.
- Queue timeouts (exit 75, same command repeated, other worktrees held the lock): Pester 2027-01-01T11-39, 11-41, 11-42; pytest 11-47, 11-48.

Rule: the unit stage runs the union of the test selections of P2-T1 to P2-T7 plus `GUARDS` (`## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill).

Union:

- Pester, `tests/scripts/claude-lib/ux-evidence/`: every `*.Tests.ps1` file of the folder (13 files).
- Pester, other: `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1`, `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Manifest.Tests.ps1`.
- Pester, `GUARDS`: `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`.
- pytest, `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_quality_tiers_contract_classification.py`, `test_epic_skill_script_citations_shipped.py`.
- Jest, `extensions/drm-harness/`: `test/lib/push-down/claude-pack-manifest-completeness.test.ts`.
