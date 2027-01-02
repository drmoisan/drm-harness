# Integration sync after the merge of issue #1328 (issue #1381)

Timestamp: 2027-01-02T08-46
Command: git fetch origin epic/ux-gated-workflow-integration; git merge-base --is-ancestor origin/epic/ux-gated-workflow-integration HEAD; run-test-suite.sh pytest and jest-extension over the selection below; the static steps of the table
EXIT_CODE: 0
Output Summary: Moved: yes. The merge had no conflict and changed no file of the Write Set. Sync check: pytest 2501 passed, 0 failed; Jest 4351 passed, 0 failed, 1 skipped; each static step exit 0. Two pytest files of the selection were not run (see Not run).

- Head: b3830421eea62f6bae9df9f08e45b0bd92c684f5
- Integration head: 4e067b323f3284ad7cd7f720ebba74cb9d900e29, the second parent of HEAD and the merge base
- Previous sync record: integration-sync.R1.2027-01-02T08-31.md (not moved at that time)
- Merged change: 164 files: issue #1328 and the epic status record. 13 are PowerShell files. No lock file changed, so no dependency was installed again.

## Selection

Rule: the test files that the merge changed, the test files that name a changed customization, routing, manifest, generator, or extension source file, and the push-down, pack manifest, Codex, skill bundle, and Claude contract files. The merged Pester files are covered by the full run of P2-T3.

- pytest, tests/scripts/dev_tools: 82 of 84 selected files. Besides each test_push_down_*, test_codex_*, test_skill_bundle*, and test_claude_* file: test_bash_command_shape_surfaces, test_blast_radius_invariants, test_blast_radius_validation, test_compute_blast_radius, test_compute_complexity_floor, test_discovery_documentation_contracts, test_discovery_publication_contracts, test_epic_planner_readiness, test_execution_environment_brief_contracts, test_feature_docs, test_generate_codex_agent_variants, test_json_config, test_orchestration_routing_config_parity, test_pack_manifest_dependency_scan, test_resolve_codex_deployment, test_resolve_delegation_model, test_single_pass_preflight_contracts, test_validate_evidence_locations, test_validate_parallel_planner_state_routing, and the files for the Codex routing and topology of the epic and orchestrator states and for the epic planner state.
- Jest (jest-extension): the folders test/lib/development-docs, test/lib/development-docs-migration, test/lib/push-down, and test/lib/validate, and nine single files under test/lib and test/packaging; 201 test files. Integration files are excluded by the launcher.

| Suite | Files | Passed | Failed | Skipped | Exit |
| --- | --- | --- | --- | --- | --- |
| pytest | 82 | 2501 | 0 | 0 | 0 |
| jest-extension | 201 | 4351 | 0 | 1 | 0 |

## Not run

The promotion hook refused the pytest command while it named two selected files: the test of the potential-entry promotion module and the test of the active-feature-folder module. They were left out and were not run another way. The merge changed neither file. The refusal starts with PROMOTION_MCP_ONLY_BLOCKED (reason text in .claude/hooks/enforce-promotion-mcp-only.ps1).

## Static steps

| Step | Exit | Result |
| --- | --- | --- |
| poetry run black --check . | 0 | 1096 files unchanged |
| poetry run ruff check | 0 | 0 findings |
| poetry run pyright | 0 | 0 errors |
| prettier --check (extension) | 0 | 0 |
| npm run lint (extension) | 0 | 0 |
| npm run typecheck (extension) | 0 | 0 |
| python -m scripts.dev_tools.check_quality_tiers | 0 | 45 entries, 45 projects |
| python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| Invoke-HarnessGeneration.ps1 -Check | 0 | no drift |
| Invoke-PoshQCLeakScan | 0 | 1137 files, 0 failures |
