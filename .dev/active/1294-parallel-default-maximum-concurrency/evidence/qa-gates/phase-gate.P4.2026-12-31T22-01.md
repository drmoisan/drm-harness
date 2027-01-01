# Phase Gate - Phase 4

Timestamp: 2026-12-31T22-01
Command: see the stage table below. Each command ran from the worktree; SCRATCH helpers are named by token.
EXIT_CODE: 0
Output Summary: one clean pass of stages 1 to 6; the unit stage over the union of the P4 task selections passed with no failure (the P4-T2 expected failures are cleared by P4-T4 and P4-T5).

## Union rule

The unit stage runs the union of the test selections recorded in task-check.P4-T1, P4-T2 (the wording test), P4-T3, P4-T4, and P4-T5. The stage 6 repository gates named in the plan Pre-Mortem are added: `FileSizePolicy.RepoGate.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, and the resource-contract, pack-manifest completeness, and dependency-closure pytest files. The P4-T4 Jest selection is the only Jest selection in the phase. The launcher `bats` suite takes no file selection, so the bats stage is the full suite.

## Union

- pytest (26 files): `test_blast_radius_historical_runs.py` (P4-T1); `test_push_down_claude_resource_contracts.py` (P4-T3); the P4-T4 files that read the edited skills (24, including `test_parallel_orchestrator_surface_contracts.py`, `test_parallel_planner_surface_contracts.py`, and `test_parallel_planner_surface_contracts_landed.py`); `test_push_down_claude_pack_manifest_completeness.py` and `test_push_down_pack_manifest_dependency_closure.py`. The P4-T5 files are contained in the P4-T4 set.
- Jest (11 suites, the P4-T4 selection): write-scopes, orchestration-artifacts-parallel-dispatch, parallel-kickoff-template-seam, parallel-planner-state-core, parallel-planner-state-routing, parallel-state-scheduling-parity, parallel-state-tolerated-edge-fields, mcp-parallel-validation-definitions, mcp-server-parallel-validation, mcp-tool-inputs-parallel-validation, and additive-index-wiring.
- Pester (27 files): `BlastRadius.HistoricalRuns.Tests.ps1` (P4-T1); `parallel-scheduling-rule-wording.Tests.ps1` (P4-T2 to P4-T5); `HarnessGeneration.RepoGate.Tests.ps1` (P4-T3); the P4-T4 files that read the edited skills, with `parallel-gate-wording.Tests.ps1`; `owner-directives-skill-contract.Tests.ps1` (P4-T5); and `FileSizePolicy.RepoGate.Tests.ps1`.
- bats: the full suite.

## Stages (one clean pass)

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format (Python) | poetry run black --check . | 0 | 0 (1078 files would be left unchanged) |
| 2 Lint (Python) | poetry run ruff check . | 0 | 0 |
| 3 Types (Python) | poetry run pyright | 0 | 0 errors |
| 1 Format (TypeScript) | npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs" (extensions/drm-harness) | 0 | 0 |
| 2 Lint (TypeScript) | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 |
| 3 Types (TypeScript) | npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit | 0; 0 | 0 |
| 1-2 PowerShell | SCRATCH/issue-1294-psqc.ps1 over the 21 feature PowerShell files (Invoke-Formatter check, PSScriptAnalyzer); mcp__drm-harness__run_poshqc_analyze (repository) | 0; ok | 0 format changes, 0 findings |
| 1-2 bash | bash scripts/bash/shell-qc.sh check | 0 | 0 |
| 4 Architecture boundary | No dependency-cruiser or import-linter configuration exists in this repository. | n/a | n/a |
| 5 Unit (pytest) | run-test-suite.sh pytest <26 files> -q --no-cov | 0 | 546 passed |
| 5 Unit (Jest) | run-test-suite.sh jest-extension --testPathPatterns=<11 suites> | 0 | 11 suites, 241 passed |
| 5 Unit (Pester) | run-test-suite.sh pester -TestPath <27 files> | 0 | JUnit tests 1425, failures 0, errors 0 |
| 5 Unit (bats) | run-test-suite.sh bats | 0 | 1..816, 816 ok, 0 not ok |
| 6 Contract / generated drift | pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; bundle identity by `cmp` for every `.claude/` file changed since the merge base; the RepoGate files run in the Pester union; the push-down files run in the pytest union | 0 | "harness-generation: no drift"; every changed `.claude/` file equals its bundle copy |
| 7 Integration | CI only (plan Test Plan) | n/a | n/a |

- `git status --porcelain` showed no change after the static stages, apart from the out-of-scope mode-only changes.

## Restart record

- No stage failed and no stage rewrote a file, so the first pass is the clean pass.
- Every launcher call ran through SCRATCH/issue-1294-run-suite.sh, which waits on the coordinator memory check and sets `XDG_STATE_HOME=<worktree>/artifacts/test-state` (owner directive OD-5). The suites ran one after another.
- No run hit a queue timeout or an out-of-memory failure.
