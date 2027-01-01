# Sync check after the merge of origin/main 49e2fdcf9

Timestamp: 2027-01-01T15-03
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection part A, then part B below>
EXIT_CODE: 0
Output Summary:
- Merge: origin/main (49e2fdcf90266083dd0d7efd4d952909058ae284) into the item branch, no conflicts, merge commit 19e65e3a9ec7da97bb036a792ecf8eefd03254b0. Five files changed on both sides merged automatically (four execution-environment copies and the Claude core.json).
- Static: Black, Ruff, and Pyright report 0 findings; PSScriptAnalyzer reports 0 findings on the 46 PowerShell files changed on either side; PoshQC format changed no file; `Invoke-HarnessGeneration.ps1 -Check` and the Codex agent variant check report no drift.
- Pester part A (paths of this branch and the files changed on both sides): 98 files, 4907 tests, 0 failures.
- Pester part B (paths changed by the merged main commits only): 36 files, 1502 tests, 0 failures.
- pytest `tests/scripts/dev_tools`: exit 0, 9922 passed, 7 skipped.
- Extension Jest, push-down and changed validator tests: exit 0, 64 suites, 1282 passed, 1 skipped.
- Queue timeouts (launcher exit 75) occurred before the pytest, Pester, and Jest runs and were repeated.
- Drift: `Invoke-ParallelDriftDetection.ps1` for item 1331 returned `no_escape` with no escaped path.
- The full suites run in CI on the pull request.

## Stopped run, not a pass

An earlier Pester run selected whole test directories (871 files). The coordinator stopped it after about 32 minutes (exit 143) with about 58% of the files finished. It had one failure, `enforce-parallel-drift-gate-helpers.Tests.ps1`, test `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation`, because the launcher shell had no `python` command. With the worktree environment on PATH the same file passes in part A.

## Selection

Rule: the Pester test files changed on either side since merge base ebae15e6a, the test files that name a changed hook, module, skill, or manifest, and the ledger, generation, and drift-helper suites. Line 1 to 98 is part A.

- tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCiOptOut.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCi.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Coverage.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Seam.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.EpicModeStrict.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiDecision.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiRegression.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCi.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ItemResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.MergeQueue.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.PlannerFanIn.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Regeneration.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Release.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewPaths.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1
- tests/scripts/claude-hooks/hook-records-only-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1
- tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1
- tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1
- tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1
- tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1
- tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1
- tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1
- tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1
- tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1
- tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1
- tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1
- tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1
- tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1
- tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1
- tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1
- tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1
- tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1
- tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1
- tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1
- tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1
- tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1
- tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
- tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1
- tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
- tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1
- tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1
- tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1
- tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-authorization.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-child-ci-opt-out.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-child-ci.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-command.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-decision-surface.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-merge-queue.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-planner-fan-in.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-regeneration.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-release.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-trigger-scoping.Tests.ps1
- tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1
- tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1
- tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1

Part B:

- tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1
- tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1
- tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1
- tests/scripts/claude-hooks/enforce-batch-budget.RouteImportFailure.Tests.ps1
- tests/scripts/claude-hooks/enforce-checkpoint-monotonic.Tests.ps1
- tests/scripts/claude-hooks/enforce-powershell-batch-budget.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/enforce-python-batch-budget-routing.Tests.ps1
- tests/scripts/claude-hooks/enforce-python-batch-budget.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/hook-command-consumers.Issue824.Tests.ps1
- tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1
- tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1
- tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1
- tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1
- tests/scripts/claude-hooks/parallel-records-workflow.EndToEnd.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-envelope-orchestrator-family.Registration.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-uncaught-error.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Envelope.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.LightRemediation.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Preflight.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Reentry.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.RouteEscalation.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRouteDecision.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Tests.ps1
- tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
- tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1
- tests/scripts/claude-runtime/task-context-contract.Tests.ps1
- tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1
- tests/scripts/codex-hooks/codex-batch-budget.RouteImportFailure.Tests.ps1
- tests/scripts/codex-hooks/codex-batch-budget-route-parity.Tests.ps1
- tests/scripts/codex-hooks/epic-child-launch-hardening.Tests.ps1
- tests/scripts/codex-hooks/epic-execution-gates.Tests.ps1
- tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1
