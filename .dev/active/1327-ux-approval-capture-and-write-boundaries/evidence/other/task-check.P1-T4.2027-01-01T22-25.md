# Task check [P1-T4] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-25
Command: `sh SCRATCH/issue-1327-r3-gen.sh` and `sh SCRATCH/issue-1327-r3-gen.sh -Check` (`scripts/harness-generation/Invoke-HarnessGeneration.ps1`); SHA-256 of the four brief copies; the launcher `pester`, `pytest`, and `jest-extension` suites with the selections below
EXIT_CODE: 0
Output Summary: the generator rendered the Claude copy and its bundle copy, and `-Check` reports `harness-generation: no drift` (exit 0). The four brief copies have one SHA-256 hash. Pester selection: 2509 tests, 0 failed (`artifacts/pester/pester-junit.xml`). pytest selection: 94 passed, including `test_execution_environment_brief_contracts.py`. Jest selection: 3 suites, 23 tests passed.

## Changed files

- `.agents/skills/execution-environment/SKILL.md` (source) and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (byte copy)
- `.claude/skills/execution-environment/SKILL.md` and `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (rendered by the generator)

The boundary item of `## Hook Execution Context` names `ux-write-boundary-command-scan.ps1` beside the two twin files, and the `ux-write-boundary.Parity.Tests.ps1` line of `## Contract Tests That Pin Mirrored Files` reads "the three UX write boundary twin files".

## Selection and rule

Rule: for a changed Markdown path, the contract tests that read that path. The selection is every test file under `tests/` and `extensions/drm-harness/test/` whose text names the `execution-environment` skill path, plus `HarnessGeneration.RepoGate.Tests.ps1` and the two resource contract tests.

Pester (36 files): `cleanup-merged-worktrees.SkillText`, `enforce-orchestration-preimplementation-gate-classify.Parity`, `-foreign.Parity`, `-operands.Parity`, `-ux-records.Parity`, `hook-release-allowance-context.Parity`, `release-merge.Parity`, `release-pull-request.Parity`, `ux-write-boundary.Parity`, `validate-feature-review-coverage.RunScope`, `validate-orchestrator-output.PauseAndHalt` (all under `tests/scripts/claude-hooks/`); `agent-memory-skill-contract`, `child-ci-opt-out-skill-contract`, `child-worktree-resume-recovery-skill-contract`, `ci-baseline-gate-wording`, `copilot-layer-retirement`, `docs-authoring-roles.WorkflowText`, `documentation-workflow.CommitStage`, `documentation-workflow.EpicRouting`, `epic-plan-fan-in-skill-contract`, `fast-mode-skill-contract`, `NestingDepthContract`, `owner-directive-ledger-warning-wording`, `parallel-gate-wording`, `planning-contract-wording`, `push-down-privacy-wording`, `records-only-route-skill-contract`, `regeneration-path-skill-contract`, `runtime-tier-wording`, `test-cadence-wording`, `test-execution-admission-wording`, `ux-approve-skill-contract` (all under `tests/scripts/claude-runtime/`); `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`, `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1`, `tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.

pytest (5 files under `tests/scripts/dev_tools/`): `test_bash_command_shape_surfaces.py`, `test_discovery_documentation_contracts.py`, `test_execution_environment_brief_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`.

Jest (3 files under `extensions/drm-harness/test/`): `lib/push-down/push-down-ci-contract.test.ts`, `packaging/additive-index-wiring.test.ts`, `packaging/push-down-integration-brief.test.ts`.

## Commands

| Command | Exit code | Result |
| --- | --- | --- |
| harness generator | 0 | two copies rendered |
| harness generator `-Check` | 0 | no drift |
| launcher `pester`, 36 files | 0 | 2509 passed, 0 failed |
| launcher `pytest`, 5 files | 0 | 94 passed |
| launcher `jest-extension`, 3 files | 0 | 23 passed |

## Hook refusal

The first pytest call passed its test paths through a shell variable. The preimplementation gate refused it, because a path operand held in a shell variable cannot be resolved to a worktree. The call was repeated with literal absolute paths, which is the form the execution-environment brief documents.
