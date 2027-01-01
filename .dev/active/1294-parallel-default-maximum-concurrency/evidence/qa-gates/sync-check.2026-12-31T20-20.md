# Sync Check - main sync before P4-T3

Timestamp: 2026-12-31T20-20
Command: see the stage table below. Each command ran from the worktree; SCRATCH helpers are named by token.
EXIT_CODE: 0
Output Summary: stages 1 to 6 clean; unit stage pytest 3058 passed, 7 skipped; Jest 39 suites, 1020 passed; Pester 2824 passed, 78 failed (all 78 are the named P4-T2 expected failures), 2 skipped; bats 816 of 816 ok. No failure from the interaction of #1288 and this branch.

## Merge

- `git fetch origin main`, then `git merge --no-ff -F SCRATCH/issue-1294-mergemsg-final.txt origin/main` (the coordinator's message file with the session trailer added).
- Merged changes: #1341 (package manifests and lockfiles), #1338 (fix for #1288: `## Write Set` read-only handling in `BlastRadiusAccess.psm1` and the parallel planning surfaces), #1342 (records).
- One conflict: `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`. Both sides added tokens to the same `SurfaceToken` lists (#1338 added `## Write Set` to the rule, `parallel-plan`, and `parallel-planner` lists; P4-T2 added the scheduling-mode tokens). The resolution keeps the union of both sides; `git diff origin/main` on the file shows only the P4-T2 additions.
- `npm ci` in the repository root and in `extensions/drm-harness` (lockfiles changed): both exit 0.

## Selection and rule

Sync-check form of `## Test Cadence (Mandatory)`: the test selection of the paths the merge changed on either side since the merge base of `origin/main` and `HEAD`.

- Main side (26 paths, excluding `.dev/`): `atomic-plan-contract` skill copies, `parallel-planner` agent, `BlastRadiusAccess.psm1` and its tests, the rule source and generated rule, `parallel-add` and `parallel-plan` skills, the three feature plan templates, package manifests and lockfiles, `Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`, and the wording test. Selection: every test file that names one of these paths (searched with `git grep` over `tests/` and `extensions/drm-harness/test/`).
- Branch side (98 paths): the plan's production, fixture, and test files. Selection: the task-check selections of Phases 1 to 4.
- pytest (119 files): every `test_blast_radius_*`, `test_parallel_*`, and `test_validate_parallel_*` file, `test_validate_orchestration_artifacts_parallel_dispatch`, the push-down resource-contract, pack-manifest, and dependency-closure tests, and the planning-contract tests that name the changed skill or templates (`test_claude_planning_integrity_contracts`, `test_claude_rules_frontmatter`, `test_codex_agent_wrapper_contracts`, `test_codex_handoff_contract_parity`, `test_epic_bounded_child_return_contract`, `test_evidence_timestamp_contracts`, `test_minor_audit_acceptance_criteria_contracts`, `test_new_active_feature_folder*`, `test_plan_gate_document_docs`, `test_plan_gate_guideline_cutoff`, `test_plan_gate_scratch_docs`, `test_single_pass_preflight_contracts`, `test_skill_bundle_contract_repo`, `test_push_down_codex_and_agents_*`, `codex_native_converter/test_rewrites`).
- Jest (39 suites): the `test/lib/validate` parallel, orchestrator-state routing and adoption, and plan-gate suites; the `test/lib/push-down` blast-radius, config-carriage, exclusion-filter, pack-manifest, gitignore, and routing-merge suites; `codex-native-converter/rewrites`.
- Pester: the folders `tests/scripts/claude-lib/blast-radius`, `parallel-admission`, and `parallel-drift`; three `orchestrator-state` suites; two `claude-hooks` suites; eleven `claude-runtime` wording and contract suites (including `parallel-gate-wording`, `parallel-scheduling-rule-wording`, `planning-contract-wording`, `test-cadence-wording`, and `runtime-tier-wording`); `HarnessGeneration.RepoGate.Tests.ps1`; `FileSizePolicy.RepoGate.Tests.ps1`.
- bats: the launcher suite takes no file selection, so the full suite ran (it contains the manifest validate, parity, and payload suites).

## Stages

| Stage | Command | Exit | Findings |
|---|---|---|---|
| 1 Format (Python) | `poetry run black --check .` | 0 | 0 (1078 files would be left unchanged) |
| 2 Lint (Python) | `poetry run ruff check .` | 0 | 0 |
| 3 Types (Python) | `poetry run pyright` | 0 | 0 errors |
| 1 Format (TypeScript) | `npx prettier --check` on `src`, `test`, `*.json`, `*.cjs` (extensions/drm-harness) | 0 | 0 |
| 2 Lint (TypeScript) | `npx eslint --no-error-on-unmatched-pattern src test` | 0 | 0 |
| 3 Types (TypeScript) | `npx tsc -p ./ --noEmit`; `npx tsc -p tsconfig.jest.json --noEmit` | 0; 0 | 0 |
| 1-2 PowerShell | Invoke-Formatter check and PSScriptAnalyzer (`pssa.settings.psd1`) over the 21 changed `.ps1`/`.psm1` files outside the bundle | 0 | 0 format changes, 0 findings |
| 1-2 bash | `bash scripts/bash/shell-qc.sh check` | 0 | 0 |
| 4 Architecture boundary | No dependency-cruiser or import-linter configuration exists in this repository. | n/a | n/a |
| 5 Unit (pytest) | launcher `pytest` with the 119 files, `-q --no-cov` | 0 | 3058 passed, 7 skipped |
| 5 Unit (Jest) | launcher `jest-extension --testPathPatterns=<39 suites>` | 0 | 39 suites, 1020 passed |
| 5 Unit (Pester) | launcher `pester -TestPath <selection>` | 1 | 2824 passed, 78 failed, 2 skipped; the 78 equal the P4-T2 expected-failure list in `evidence/regression-testing/expect-fail.P4-T2.*.md` (compared by name with `diff`: identical) |
| 5 Unit (bats) | launcher `bats` | 0 | 1..816, 816 ok, 0 not ok |
| 6 Contract / generated drift | `pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`; RepoGate and push-down suites in the unit selection | 0 | "harness-generation: no drift" |
| 7 Integration | CI only | n/a | n/a |

- `git status --porcelain` showed no change after the static stages, apart from the out-of-scope mode-only changes.

## Notes

- The Pester exit 1 is accepted: the plan places this check between P4-T2 ([expect-fail]) and P4-T5, which clears those failures. Every other Pester case passed.
- The first Jest call used `--testPathPattern=<pattern>`; the Jest version installed by #1341 rejects that option with exit 1 before running any test (`run-jest.cjs` rewrites only the separate-word form). The call was repeated with `--testPathPatterns=`. A second attempt ended with exit 75 (queue timeout: the per-worktree lock was held by the bats run) and was repeated after bats finished. Neither is a test failure.
- All runs followed owner directive OD-5: the coordinator memory wait script before each start, `XDG_STATE_HOME` under the worktree `artifacts/test-state`, at most three suites at once, and `config/test-execution-policy.json` unchanged.
- No failure came from the interaction of #1288 and this branch, so no fix commit was needed.
