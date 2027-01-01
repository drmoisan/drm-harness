Timestamp: 2026-12-31T19-50
Command: the commands of the table below
EXIT_CODE: 0
Output Summary:

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | `poetry run black --check .` | 0 | 1075 files would be left unchanged. |
| 1 Format | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 | no finding |
| 1 Format | `Invoke-PoshQCFormat -Root .` | 0 | files rewritten: False |
| 2 Lint | `poetry run ruff check` | 0 | All checks passed! |
| 2 Lint | `npm run lint` | 0 | no finding |
| 2 Lint | `Invoke-PoshQCAnalyze -Root .` | 0 | PSScriptAnalyzer passed: no findings under . |
| 2 Lint | `Invoke-PoshQCLeakScan -Root .` | 0 | Leak scan: 987 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures. |
| 3 Type check | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| 3 Type check | `npm run typecheck` | 0 | 0 errors |
| 4 Architecture | none | n/a | the repository defines no architecture-boundary tool |
| 5 Unit tests | launcher `pytest` over 38 files | 0 | 852 passed in 4.29s |
| 5 Unit tests | launcher `jest-extension --runTestsByPath` over 18 files | 0 | 328 passed, 328 total |
| 5 Unit tests | launcher `pester -TestPath` over 25 files | 0 | 2273 passed, 0 failed, 0 skipped |
| 6 Contract | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | harness-generation: no drift |
| 6 Contract | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 drift lines |

- One clean pass; no step changed a file. The expected failures of P2-T1 no longer occur.
- An earlier attempt at this gate stopped at stage 1: `Invoke-PoshQCFormat` had aligned the hash tables of `planning-contract-wording.Tests.ps1`. The stored patch 0018 was then regenerated from the formatted tree, and the gate restarted from stage 1.
- Selection rule: the test files that changed since the merge base, or that name or import a changed file, plus the generation, variant, push-down, wrapper, single-pass preflight, executor stop-hook, and ledger tests. A Markdown surface is matched by its file path. Integration and golden files are excluded.
- The generation check, the variant check, both push-down contract test files, and `ProcessReductionChain.Ledger.Tests.ps1` are in this run.

## Unit selection: pytest (38 files)

- `tests/scripts/dev_tools/codex_native_converter/test_rewrites.py`
- `tests/scripts/dev_tools/test_blast_radius_extraction_rules.py`
- `tests/scripts/dev_tools/test_blast_radius_normalization.py`
- `tests/scripts/dev_tools/test_blast_radius_token_shapes.py`
- `tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py`
- `tests/scripts/dev_tools/test_claude_rules_frontmatter.py`
- `tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py`
- `tests/scripts/dev_tools/test_codex_handoff_contract_parity.py`
- `tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py`
- `tests/scripts/dev_tools/test_evidence_timestamp_contracts.py`
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`
- `tests/scripts/dev_tools/test_generate_codex_agent_variants.py`
- `tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py`
- `tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py`
- `tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_context.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_cov.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_literals.py`
- `tests/scripts/dev_tools/test_plan_gate_document.py`
- `tests/scripts/dev_tools/test_plan_gate_document_docs.py`
- `tests/scripts/dev_tools/test_plan_gate_document_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py`
- `tests/scripts/dev_tools/test_plan_gate_inventory.py`
- `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_observability.py`
- `tests/scripts/dev_tools/test_plan_gate_observability_boundaries.py`
- `tests/scripts/dev_tools/test_plan_gate_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch_docs.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py`
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py`
- `tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py`
- `tests/scripts/dev_tools/test_scratch_location_contracts.py`
- `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`
- `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py`
- `tests/scripts/dev_tools/test_validate_orchestration_artifacts_plan_gates.py`

## Unit selection: jest (18 files)

- `extensions/drm-harness/test/development-docs-migration-coverage-contracts.test.ts`
- `extensions/drm-harness/test/discovery-coverage-contracts.test.ts`
- `extensions/drm-harness/test/jest-config-resolution.test.ts`
- `extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts`
- `extensions/drm-harness/test/lib/codex-native-converter/inventory.test.ts`
- `extensions/drm-harness/test/lib/codex-native-converter/rewrites.test.ts`
- `extensions/drm-harness/test/lib/development-docs-migration/migration-plan.test.ts`
- `extensions/drm-harness/test/lib/push-down/blast-radius-derive.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-discrimination-cov.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-discrimination-literals.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-document.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-observability-boundaries.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-observability.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-parity.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-repository.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-scratch.test.ts`

## Unit selection: pester (25 files)

- `tests/scripts/claude-hooks/validate-executor-output.Preflight.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadius.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1`
- `tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1`
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1`
- `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1`
- `tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1`
- `tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`
- `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`
- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1`
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- `tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1`
