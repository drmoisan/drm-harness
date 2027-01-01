# Phase Gate - Phase 3

Timestamp: 2026-12-31T19-16
Command: see the stage table below. Each command ran from the worktree; SCRATCH helpers are named by token.
EXIT_CODE: 0
Output Summary:

## Union rule

The unit stage runs the union of the test selections recorded in task-check.P3-T1 through task-check.P3-T3. The stage 6 repository gates named in the plan Pre-Mortem are added: `FileSizePolicy.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, and the resource-contract and pack-manifest pytest files. The launcher `bats` suite takes no file selection, so the bats stage is the full suite, a superset of the three named bats files.

## Union

- pytest (24 files):
  - P3-T1 validator selection: test_parallel_cohort_barrier_parity, test_parallel_manifest_contract_m8, test_parallel_mutation_cohort_invariant_binding, test_parallel_mutation_protocol, test_parallel_state_scheduling_fields, test_parallel_state_scheduling_parity, test_validate_orchestration_artifacts_parallel_dispatch, and test_validate_parallel_orchestrator_state.
  - Further validator tests: the seven test_validate_parallel_orchestrator_state_* files (cohort_barrier, completion, drift, mergeable, mutation_modes, mutations, structures), test_validate_parallel_planner_state, test_validate_parallel_planner_state_bounds, test_validate_parallel_planner_state_routing, and test_validate_parallel_state_tolerated_edge_fields.
  - P3-T2 and P3-T3: test_parallel_manifest_bash_parity and test_parallel_manifest_contract.
  - Push-down gates: test_push_down_claude_resource_contracts, test_push_down_claude_pack_manifest_completeness, and test_push_down_pack_manifest_dependency_closure.
- Jest (14 suites):
  - development-docs-matchers and orchestration-artifacts-parallel-dispatch.
  - parallel-cohort-barrier-parity, parallel-orchestrator-state-cohort-barrier, parallel-orchestrator-state-core, and parallel-orchestrator-state-structures.
  - parallel-planner-state-core and parallel-planner-state-routing.
  - parallel-state-scheduling-fields, parallel-state-scheduling-parity, and parallel-state-tolerated-edge-fields.
  - mcp-parallel-validation-definitions, mcp-server-parallel-validation, and mcp-tool-inputs-parallel-validation.
- Pester (2 files): FileSizePolicy.RepoGate and HarnessGeneration.RepoGate. Phase 3 changed no PowerShell file.
- bats: the full suite, which includes parallel_manifest_validate.bats, parallel_manifest_parity.bats, and parallel_payload_only.bats.

## Stages (one clean pass)

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format (Python) | poetry run black --check . | 0 | 0 (1078 files would be left unchanged) |
| 2 Lint (Python) | poetry run ruff check . | 0 | 0 |
| 3 Types (Python) | poetry run pyright | 0 | 0 errors |
| 1 Format (TypeScript) | npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs" (extensions/drm-harness) | 0 | 0 |
| 2 Lint (TypeScript) | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 |
| 3 Types (TypeScript) | npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit | 0; 0 | 0 |
| 1-2 PowerShell | mcp__drm-harness__run_poshqc_analyze (repository) | 0 | ok |
| 1-2 bash | bash scripts/bash/shell-qc.sh check | 0 | 0 |
| 4 Architecture boundary | No dependency-cruiser or import-linter configuration exists in this repository. | n/a | n/a |
| 5 Unit (pytest) | run-test-suite.sh pytest <24 files> | 0 | 891 passed, 5 skipped (pre-existing M1 fixtures without accessor expectations) |
| 5 Unit (Jest) | run-test-suite.sh jest-extension --testPathPattern <14 suites> | 0 | 14 suites, 458 passed |
| 5 Unit (Pester) | run-test-suite.sh pester -TestPath <2 files> | 0 | 8 tests, 0 failures |
| 5 Unit (bats) | run-test-suite.sh bats | 0 | 1..816, 816 ok, 0 not ok |
| 6 Contract / generated drift | pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; the RepoGate files run in the Pester union; the push-down files run in the pytest union | 0 | "harness-generation: no drift" |
| 7 Integration | CI only (plan Test Plan) | n/a | n/a |

- `git status --porcelain` showed no change after the static stages, apart from the out-of-scope mode-only changes.

## Restart record

- No stage failed and no stage rewrote a file, so the first pass is the clean pass.
- Every launcher call ran through `artifacts/issue-1294-retry2.sh`, which sets `XDG_STATE_HOME=<worktree>/artifacts/test-state` (owner directive OD-5, a per-worktree lock). The wrapper was later extended to wait on the coordinator's memory check before each start; the bats stage ran after that change ("MEMORY OK: 5901 MB available").
- No run hit a queue timeout or an out-of-memory failure.
