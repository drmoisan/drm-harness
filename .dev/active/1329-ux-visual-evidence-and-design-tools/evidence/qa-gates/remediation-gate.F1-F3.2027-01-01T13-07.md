# Remediation gate: findings F1, F2, and F3

Timestamp: 2027-01-01T13-01
Command: static stages and contract checks as listed below, then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` for `pester -TestPath <union>` (coverage mode), `pytest -n auto <union>`, and `jest-extension <union>`
EXIT_CODE: 0 for every stage
Mode: inline, on the commit of P0-T3 (`c4ae27bc5`), phase-gate form

Output Summary:

- Stage 1, formatting: `poetry run black --check .` 1090 files unchanged; `npm run format:check` and the extension prettier check clean; PowerShell format (check only, every PoshQC-scanned file) 1197 files, 0 would change.
- Stage 2, linting: `ruff check` 0; eslint (repository and extension) 0; PSScriptAnalyzer 1189 files, 0 findings.
- Stage 3, type checking: pyright 0 errors, 0 warnings; tsc (repository, extension) 0 errors.
- Stage 4, architecture boundaries: the repository defines no dependency-boundary tool for these paths.
- Stage 5, unit tests: Pester 588 passed, 0 failed, 0 skipped; pytest 58 passed, 0 failed; Jest 1 suite, 24 passed, 0 failed.
- Stage 6, contract checks: `scripts.dev_tools.check_quality_tiers` exit 0; `generate_codex_agent_variants --check` exit 0; `Invoke-HarnessGeneration.ps1 -Check` exit 0; leak scan 1035 files, 0 failures.
- Stage 7 runs in CI.
- No stage failed or changed a file (`git status --porcelain` identical before and after the static stages), so the gate is one clean pass.
- Queue timeouts: none.

Line coverage of the changed production files, from `artifacts/pester/powershell-coverage.xml` of this run:

| File | Before (`phase-gate.P2`) | This gate | Threshold 85% | Drop |
| --- | --- | --- | --- | --- |
| `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | 135 of 147 (91.84%) | 138 of 150 (92.00%) | met | none |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | 92 of 92 (100%) | 100 of 100 (100%) | met | none |

Every added executable line is covered. The repository-wide figure is not evaluated, because this run is a selection.

Rule: the unit stage runs the union of the test selections of P0-T1 to P0-T3, the whole `ux-evidence` test folder, and the convention, guard, bundle, and manifest contract suites.

Union:

- Pester: every `*.Tests.ps1` file of `tests/scripts/claude-lib/ux-evidence/`, `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1`, `tests/scripts/claude-lib/ux-workflow/UxWorkflow.Manifest.Tests.ps1`, `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`.
- pytest, `tests/scripts/dev_tools/`: `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`, `test_quality_tiers_contract_classification.py`, `test_epic_skill_script_citations_shipped.py`.
- Jest, `extensions/drm-harness/`: `test/lib/push-down/claude-pack-manifest-completeness.test.ts`.
