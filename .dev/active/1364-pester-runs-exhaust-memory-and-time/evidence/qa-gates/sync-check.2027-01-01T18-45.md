# Sync check: merge of `origin/main` and the changes after the first review (issue #1364)

Timestamp: 2027-01-01T18-44
Command: launcher `pester -Coverage -TestPath <190 files>`; launcher `pytest <9 files>`; launcher `jest-extension orchestrator-state-task-trials.test.ts`
EXIT_CODE: 0
Output Summary: Pester 9,834 passed, 0 failed, 7 skipped; pytest 140 passed; Jest 2 passed. Pester peak memory 2,800 MB (workers and runner), wall time 162 s.

| Suite | Exit code | Result |
|---|---|---|
| Pester, 190 files, 4 batches, 4 workers, with coverage | 0 | 9,841 tests: 9,834 passed, 0 failed, 7 skipped |
| pytest | 0 | 140 passed |
| Jest | 0 | 2 passed |

The first Jest call ended before any test, because the Node packages of the extension were not installed in this worktree. They were installed from the lock file, and the same command passed.

## Pester run

| Figure | Value |
|---|---|
| Wall time | 162.1 s from launcher start; 160.5 s in the runner |
| Peak memory, sum of worker RSS | 2,403 MB |
| Peak memory, workers and runner | 2,800 MB |
| Peak memory, whole process tree | 2,961 MB |
| Lowest available memory | 13,020 MB |
| Load | 2.2 at the start, 4.0 mean, 5.6 maximum |

## Test files added on main

Each was selected by exactly one batch and has one suite in the merged JUnit report. All 190 selected files ran once.

| File | Tests |
|---|---|
| `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | 16 |
| `OrchestratorStateTaskTrials.Tests.ps1` | 2 |
| `task-trial-skill-contract.Tests.ps1` | 8 |
| `Invoke-TaskTrial.Tests.ps1` | 16 |
| `TaskTrial.Parallel.Tests.ps1` | 18 |
| `TaskTrial.Routine.Tests.ps1` | 11 |
| `TaskTrialPlan.Tests.ps1` | 12 |
| `TaskTrialRecord.Tests.ps1` | 8 |
| `TaskTrialReport.Tests.ps1` | 7 |

## Line coverage of the changed modules

| Module | Covered | Percent |
|---|---|---|
| `PoshQC.Parallel.psm1` | 217 / 222 | 97.75 |
| `PoshQC.ParallelCoverage.psm1` | 108 / 109 | 99.08 |
| `PoshQC.ParallelSchedule.psm1` | 66 / 66 | 100.00 |
| `PoshQC.Testing.psm1` | 220 / 233 | 94.42 |
| `PoshQC.psm1` | 54 / 61 | 88.52 |

No percentage is lower than in `coverage-comparison`.

## Selection

- Pester: every test file directly in `tests/scripts/powershell/PoshQC/`; every test file that the merge or this branch added or changed; every test outside `codex-hooks` that names a changed skill, the preimplementation gate, `core.json`, or `TaskTrial`; the hook structure, file-size, and generator repository tests. The Codex gate is unchanged on both sides, so the `codex-hooks` tests are not selected.
- pytest: `test_poshqc_bundled_parity.py`, `test_task_trials_checkpoint_key.py`, `test_execution_environment_brief_contracts.py`, and the push-down tests for resource contracts (2), manifest completeness (2), dependency closure, and issue 824.

<details><summary>Pester files</summary>

```text
tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1
tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1
tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1
tests/scripts/claude-hooks/docs-estate-workflow.EndToEnd.Tests.ps1
tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-epic-wave-barrier.FolderResolution.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.AttributionTrailer.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BookkeepingLeg.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classifier.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CleanupTargetUnresolved.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DevRoot.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DocsEstate.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeTargets.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScope.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.MergedFollowUp.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandBypass.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandResolution.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TargetWorktree.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TriggerScoping.Tests.ps1
tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.WorktreeResolution.Tests.ps1
tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1
tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1
tests/scripts/claude-hooks/hook-command-consumers.Issue824.Tests.ps1
tests/scripts/claude-hooks/hook-command-invocation.Issue824Regression.Tests.ps1
tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1
tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1
tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1
tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1
tests/scripts/claude-hooks/hook-records-only-context.Parity.Tests.ps1
tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1
tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1
tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1
tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1
tests/scripts/claude-hooks/parallel-records-workflow.EndToEnd.Tests.ps1
tests/scripts/claude-hooks/PreToolUseSchema.Contract.Tests.ps1
tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1
tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1
tests/scripts/claude-hooks/test-execution-command-form.Tests.ps1
tests/scripts/claude-hooks/test-execution-policy.Tests.ps1
tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1
tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1
tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1
tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1
tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1
tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1
tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1
tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1
tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1
tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1
tests/scripts/claude-lib/orchestrator-state/OrchestratorStateCompletion.Tests.ps1
tests/scripts/claude-lib/orchestrator-state/OrchestratorStateIssueAdoption.Tests.ps1
tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1
tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRoutingContract.Tests.ps1
tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1
tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1
tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1
tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1
tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1
tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1
tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1
tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1
tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1
tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1
tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1
tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1
tests/scripts/claude-runtime/claude-runtime-structure.Tests.ps1
tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1
tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1
tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1
tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1
tests/scripts/claude-runtime/docs-authoring-roles.WorkflowText.Tests.ps1
tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1
tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1
tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1
tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1
tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1
tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1
tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1
tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1
tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1
tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1
tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1
tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1
tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1
tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1
tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1
tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1
tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1
tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1
tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
tests/scripts/claude-runtime/pr-author-coordinator-topology-contract.Tests.ps1
tests/scripts/claude-runtime/pr-author-issue-link-contract.Tests.ps1
tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1
tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1
tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1
tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1
tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1
tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
tests/scripts/claude-runtime/scoped-coverage-wording.Tests.ps1
tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1
tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1
tests/scripts/claude-runtime/test-execution-admission-wording.Tests.ps1
tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-PesterSuite.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.DefaultSeams.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-PhaseGate.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Admission.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.RunScope.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1
tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1
tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1
tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1
tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1
tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1
tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1
tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1
tests/scripts/dev-tools/TaskTrialReport.Tests.ps1
tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1
tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1
tests/scripts/harness/HarnessInventory.Tests.ps1
tests/scripts/harness/HarnessParityMatrix.Tests.ps1
tests/scripts/harness/HarnessSkillContract.Tests.ps1
tests/scripts/powershell/PoshQC/Get-PoshQCFileList.Excludes.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.Comprehensive.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.CoverageConfig.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.CoverageMerge.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.Coverage.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.EntryPoints.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.LeakAllowlist.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.LeakScan.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ModuleCoverage.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageReport.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverageSwitch.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelCoverage.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelLimits.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelMerge.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelRunner.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelSchedule.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ParallelScoped.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ScanConfig.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ScanFolders.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.Shard.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingCommands.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingCoveragePruning.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingDisableCoverage.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingInvokeConfigPaths.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingInvokeSummary.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingLaneExclusion.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingOutputPath.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingSeamDefaults.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingShard.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.TestingVendoredReport.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1
tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.Tests.ps1
```

</details>
