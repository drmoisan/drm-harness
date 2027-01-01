# Phase Gate - Phase 1

Timestamp: 2026-12-31T16-21
Command: see the stage table below (each command run from the worktree; SCRATCH helpers named by token)
EXIT_CODE: 0
Output Summary:

## Union rule

The unit stage runs the union of the test selections recorded in task-check.P1-T1 through task-check.P1-T6. Each selection was the files the task names, plus the test files that import the changed module or read the changed committed file. The stage 6 repository gates named in the plan Pre-Mortem (`FileSizePolicy.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, and the resource-contract and pack-manifest pytest files) are added.

## Union

- pytest (20 files): test_blast_radius_speed_first, test_blast_radius_speed_first_properties, test_blast_radius_access_weights, test_blast_radius_aggregate_properties, test_blast_radius_aggregate, test_blast_radius_combination, test_blast_radius_combination_threshold, test_blast_radius_config_tolerance_keys, test_blast_radius_contract_weight, test_blast_radius_historical_runs, test_blast_radius_scheduling_properties, test_blast_radius_scheduling, test_parallel_issue_combination_contracts, test_parallel_drift_scheduling, test_push_down_claude_resource_contracts, test_push_down_claude_pack_manifest_completeness, test_push_down_pack_manifest_dependency_closure, test_blast_radius_config_parity, test_push_down_claude_blast_radius_default_tolerance, test_blast_radius_config.
- Pester (20 files): BlastRadiusSpeedFirst, BlastRadius.Manifest, BlastRadiusScheduling, BlastRadiusScheduling.PairCost, BlastRadiusScheduling.ContractWeight, BlastRadiusAggregate, BlastRadiusAccess, BlastRadiusCombination, BlastRadius.HistoricalRuns, BlastRadius.Parity, BlastRadius.KeyPartition, BlastRadiusConfig, BlastRadius.TruthTable, BlastRadius.Tests, ParallelDrift, Invoke-ParallelDriftDetection, ParallelAdmissionPrecedenceGate, Invoke-ParallelAdmission.PrecedenceGate, FileSizePolicy.RepoGate, HarnessGeneration.RepoGate.
- Jest (9 suites): claude-gitignore-delivery, claude-gitignore-merge-parity, claude-exclusion-filter, claude-config-carriage, claude-routing-merge-parity, claude-blast-radius-overlay, claude-blast-radius-overlay-demote, blast-radius-default-tolerance, blast-radius-derive-tolerance-keys.

## Stages (final clean pass)

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format (Python) | poetry run black --check . | 0 | 0 (1076 files unchanged) |
| 2 Lint (Python) | poetry run ruff check . | 0 | 0 |
| 3 Types (Python) | poetry run pyright | 0 | 0 errors |
| 1 Format (TypeScript) | npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs" (extensions/drm-harness) | 0 | 0 |
| 2 Lint (TypeScript) | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 |
| 3 Types (TypeScript) | npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit | 0; 0 | 0 |
| 1-2 PowerShell | pwsh -File SCRATCH/issue-1294-ps-static.ps1 (Invoke-Formatter check, PSScriptAnalyzer with pssa.settings.psd1, Invoke-PoshQCLeakScan) over the 10 in-scope and changed .ps1/.psm1 files incl. bundle copies; mcp__drm-harness__run_poshqc_analyze (repository) | 0 | format 0, PSSA 0, leak scan PASS; MCP analyze ok |
| 1-2 bash | bash scripts/bash/shell-qc.sh check | 0 | 0 |
| 4 Architecture boundary | No dependency-cruiser or import-linter configuration exists in this repository. The module import-boundary test (test_blast_radius_aggregate.py::test_aggregate_module_has_no_runtime_import_of_scheduling) runs in the pytest union. | n/a | n/a |
| 5 Unit (pytest) | run-test-suite.sh pytest <13 files> --cov=scripts/dev_tools --cov-branch --cov-report=json:SCRATCH/p1gate/pytest-cov-a.json; run-test-suite.sh pytest <7 files> | 0; 0 | 402 passed, 1 skipped; 99 passed (0 failed) |
| 5 Unit (Pester) | run-test-suite.sh pester -TestPath <20 files> | 0 | 542 tests, 0 failures, 0 errors, 1 skipped |
| 5 Unit (Jest) | run-test-suite.sh jest-extension --testPathPattern <9 suites> | 0 | 9 suites, 127 passed |
| 6 Contract / generated drift | pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check (via SCRATCH/issue-1294-harness-check.sh); HarnessGeneration.RepoGate and FileSizePolicy.RepoGate in the Pester union; resource-contract and pack-manifest files in the pytest union | 0 | no drift; RepoGate 3 + 5 passed |
| 7 Integration | CI only (plan Test Plan) | n/a | n/a |

- Coverage of the pytest union: _blast_radius_speed_first.py line 100.00% (120/120), branch 100.00% (46/46); _blast_radius_scheduling.py line 100.00% (199/199), branch 100.00% (48/48).
- The 1 skip in each of pytest and Pester is the entry-point-only absent-key fixture in the direct pricing tests. P1-T2 and P1-T5 run that fixture end to end.
- The pytest union ran as two launcher calls. The PreImplementation gate rejected the single 20-file command line as resolving to two worktrees, so the selection was split. Both calls exited 0.

## Restart record

- First pass: stages 1 to 4 and 6 passed. In stage 5 (pytest), test_blast_radius_combination_threshold.py::test_committed_tables_carry_the_threshold_400 failed for both committed copies. It asserts that combination_threshold_percent is the last conflict_tolerance member, and P1-T6 had placed speed_first after it. The P1-T6 selection had not included that file.
- Fix, within the P1-T6 file set: speed_first now precedes combination_threshold_percent in config/blast-radius.json and its bundle copy (the member text is still byte-equal), and the same order is applied to COMMITTED_CONFLICT_TOLERANCE and to config-carriage.test-helpers.ts. The failing test is unchanged.
- The loop restarted from stage 1. The final pass above is one clean pass of every stage.
- Two launcher calls returned exit 75 (queue timeout; the lock was held by another worktree's pester and pytest runs) and were re-run after the holder finished.
- Out-of-scope observation, not fixed: the Phase 0 bats run left executable-bit changes (100644 to 100755) on 14 fixture stub files and cleanup_worktrees_scan_helper.sh. They are not staged.
