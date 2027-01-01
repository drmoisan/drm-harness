# Task check P1-T4

Timestamp: 2027-01-01T10-38
Command: (1) `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers` with the new files tracked; (2) `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxWorkflow.Manifest.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`; (3) `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto` with the five files named below; (4) `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/push-down/claude-pack-manifest-completeness.test.ts`
EXIT_CODE: 0 for each of the four commands
Output Summary:

- (1) `quality-tiers: OK (43 entries, 43 discovered projects)`.
- (2) 40 passed, 0 failed, 0 skipped.
- (3) 58 passed, 0 failed: `test_push_down_claude_resource_contracts.py` (holds `test_bundled_claude_payload_contains_all_repo_runtime_contracts`), `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (holds `test_claude_manifest_powershell_dependency_closure` and `test_every_psscriptroot_occurrence_is_recognized`), `test_quality_tiers_contract_classification.py` (holds `test_committed_quality_tiers_yml_matches_live_tree`), and `test_epic_skill_script_citations_shipped.py`, all under `tests/scripts/dev_tools/`.
- (4) 1 suite, 24 passed, 0 failed.

Changed files: the three bundle copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/`, `pack-manifests/core.json` (3 added lines in one block, no other line changed), `quality-tiers.yml` (one entry), `tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1`.
Selection rule: the new test file, the tests the plan names, the other readers of `core.json` and `quality-tiers.yml`, and the name-uniqueness guard because a test file was added.

Format and lint of the new test file (Invoke-Formatter and Invoke-ScriptAnalyzer with the repository settings, from a script under SCRATCH): exit 0, 0 files rewritten, 0 findings. Type check: not applicable.

Queue timeouts (exit 75, same command repeated, other worktrees held the lock): Pester 2027-01-01T10-28, 10-30, 10-31, 10-33, 10-34, 10-36; pytest 10-33, 10-36, 10-37; Jest 10-34, 10-36, 10-37.
