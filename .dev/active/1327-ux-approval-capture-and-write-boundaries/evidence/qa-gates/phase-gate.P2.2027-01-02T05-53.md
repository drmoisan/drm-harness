# phase-gate.P2 (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T05-53
Command: static stages 1 to 3 and stage 6 through `sh SCRATCH/issue-1327-r3-gate-static.sh r4p2`, then the unit stage inline through the launcher: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <422 files> -Coverage` (`.venv/bin` of the worktree appended to `PATH`), `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <70 files>`, and `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <45 files>`
EXIT_CODE: 0
Output Summary: Remediation gate of cycle 4 with the sync check of the integration merge: one clean pass. Every static step exited 0 and rewrote no file; both generator checks report no drift. Pester, read from the JUnit file of the run: 21067 tests, 0 failures, 0 errors, 8 skipped (existing skips). pytest: 1387 passed. Jest: 45 suites, 810 tests passed. enforcement-hooks-no-python-invocation.Tests.ps1 (46) and test-name-uniqueness.Tests.ps1 (5) pass. No [expect-fail] case is left failing.

Head: 96cd1d16b253877280df98251038aae37a1e6826 (clean tree before and after the run)

## Stage results (one clean pass)

| Stage | Command | Exit code | Result |
| --- | --- | --- | --- |
| 1 Format (Python) | poetry run black --check . | 0 | 1096 files would be left unchanged |
| 2 Lint (Python) | poetry run ruff check | 0 | 0 findings |
| 3 Type check (Python) | poetry run pyright | 0 | 0 errors, 0 warnings |
| 1 Format (TypeScript) | npx prettier --check (extensions/drm-harness) | 0 | no drift |
| 2 Lint (TypeScript) | npm run lint | 0 | 0 findings |
| 3 Type check (TypeScript) | npm run typecheck | 0 | 0 errors |
| 1 Format (PowerShell) | Invoke-PoshQCFormat with a non-writing WriteFile seam | 0 | 0 files need formatting |
| 2 Lint (PowerShell) | Invoke-ScriptAnalyzer with the repository settings, every PoshQC-scanned file | 0 | files=1285 findings=0 |
| 1, 2 (PowerShell, files below dot folders and the changed tests) | format check and analyzer, each file named by path | 0 | 19 files, 0 drift, 0 findings |
| 2 Leak scan (PowerShell) | Invoke-PoshQCLeakScan | 0 | 1113 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| 4 Architecture boundary | none | n/a | the repository defines no architecture-boundary command |
| 5 Unit (Pester, coverage mode) | run-test-suite.sh pester -TestPath <422 files> -Coverage | 0 | 21067 tests, 0 failures, 0 errors, 8 skipped; 616.32 s |
| 5 Unit (pytest) | run-test-suite.sh pytest <70 files> | 0 | 1387 passed |
| 5 Unit (Jest) | run-test-suite.sh jest-extension <45 files> | 0 | 45 suites, 810 tests passed |
| 6 Contract | poetry run python -m scripts.dev_tools.check_quality_tiers | 0 | OK |
| 6 Contract (generator check 1) | poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| 6 Contract (generator check 2) | Invoke-HarnessGeneration.ps1 -Check | 0 | harness-generation: no drift |
| 7 Integration | CI only | n/a | pending integration CI |

The Pester figures are read from `artifacts/pester/pester-junit.xml` of the run. The 8 skipped cases are existing skips: 6 of `PreToolUseDispatch.Parity.Tests.ps1` and 2 of `test-execution-policy.Registration.Tests.ps1`.

## Named suites and groups

| Suite or group | Cases | Failures |
| --- | --- | --- |
| `enforcement-hooks-no-python-invocation.Tests.ps1` | 46 | 0 |
| `test-name-uniqueness.Tests.ps1` | 5 | 0 |
| `ux-write-boundary-command.ProbeTable.Tests.ps1` (both copies) | 562 | 0 |
| `ux-write-boundary-command.PlainForms.Tests.ps1` (both copies) | 310 | 0 |
| `ux-write-boundary-command-structure.Tests.ps1` (both copies) | 321 | 0 |
| the two `enforce-ux-write-boundary.Targets.Tests.ps1` suites | 561 | 0 |

No `[expect-fail]` case of P1-T1 to P1-T3 is left failing; the cases of R-004 to R-011 are in these groups.

## Line coverage of the changed production files, from `artifacts/pester/powershell-coverage.xml` of this run

| File | Covered / total | Line coverage |
| --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 233 / 233 | 100.00% |
| `.codex/hooks/ux-write-boundary-command.ps1` | 233 / 233 | 100.00% |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` | 175 / 175 | 100.00% |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` | 175 / 175 | 100.00% |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 139 / 145 | 95.86% |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 141 / 150 | 94.00% |

The repo-wide figure of a selection run (27951 / 60073) is not a gate figure; the final QA pass measures the repository.

## Unit-stage union

`UNION` of the plan: the 19 Pester files, the 7 pytest files, and the 1 Jest file of `### Gate union`.

## Integration merge and sync-check selection

- Merge: d5a3b752af856a4c8e7ab7b649a14c7242f44472, `origin/epic/ux-gated-workflow-integration` into this branch. Parents: 588c993f495c4fbfb734dea0760ebadce76fe54e (this branch) and 001d7bb0371e4b92d55ec16807b663372ce3a700 (integration branch). Merge base of the parents: 1c48c57cfc8e101fca5e691191dcd9f12c937a2f.
- Paths changed on either side since the merge base: 452 (263 on the branch side, 193 on the integration side).
- Rule: each changed test file; the mirrored test file of each changed file; and each test file that names a changed file (by file name when the name is unique among tracked files, otherwise by its last two path parts). Paths under `.dev/` and `artifacts/` select nothing. Files of the integration and golden lanes are left out, because they run in CI only.
- Selection: 532 test files (418 Pester, 69 pytest, 45 Jest). With `UNION` the run held 422 Pester files, 70 pytest files, and 45 Jest files. The files are listed below.

## Queue timeouts

One pytest launcher call returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`; the machine lock was held by the Pester stage of this gate). It was repeated unchanged after the Pester stage ended, and ran.

## Sync-check selection (532 files)

- extensions/drm-harness/test/codex-worktree-session-command.test.ts
- extensions/drm-harness/test/codex-worktree-session.test.ts
- extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts
- extensions/drm-harness/test/lib/codex-native-converter/classifier.test.ts
- extensions/drm-harness/test/lib/codex-native-converter/inventory.test.ts
- extensions/drm-harness/test/lib/codex-native-converter/mapping.test.ts
- extensions/drm-harness/test/lib/codex-native-converter/rewrites.test.ts
- extensions/drm-harness/test/lib/codex-native-converter/validation.test.ts
- extensions/drm-harness/test/lib/development-docs/write-scopes.contract.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-ecosystems.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts
- extensions/drm-harness/test/lib/push-down/blast-radius-derive-core.test.ts
- extensions/drm-harness/test/lib/push-down/blast-radius-derive-manifests.test.ts
- extensions/drm-harness/test/lib/push-down/blast-radius-derive-mergeable.test.ts
- extensions/drm-harness/test/lib/push-down/blast-radius-derive-tolerance-keys.test.ts
- extensions/drm-harness/test/lib/push-down/blast-radius-derive.test.ts
- extensions/drm-harness/test/lib/push-down/claude-blast-radius-overlay-demote.test.ts
- extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts
- extensions/drm-harness/test/lib/push-down/claude-customizations-release-allowance.test.ts
- extensions/drm-harness/test/lib/push-down/claude-customizations.test.ts
- extensions/drm-harness/test/lib/push-down/claude-exclusion-filter.test.ts
- extensions/drm-harness/test/lib/push-down/claude-filesystem-adapter.test.ts
- extensions/drm-harness/test/lib/push-down/claude-layer.test.ts
- extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts
- extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts
- extensions/drm-harness/test/lib/push-down/codex-agents-ux-workflow-directory.test.ts
- extensions/drm-harness/test/lib/push-down/codex-pack-selection.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-harness.real-bundle.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-pack-resolver.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-pipeline.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-privacy-guard.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-service-call.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts
- extensions/drm-harness/test/lib/validate/orchestration-artifacts-parallel-dispatch.test.ts
- extensions/drm-harness/test/lib/validate/parallel-cohort-barrier-parity.test.ts
- extensions/drm-harness/test/lib/validate/parallel-kickoff-template-seam.test.ts
- extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts
- extensions/drm-harness/test/packaging/additive-index-wiring.test.ts
- extensions/drm-harness/test/packaging/discovery-resources.test.ts
- extensions/drm-harness/test/packaging/mcp-server-prepack.test.ts
- extensions/drm-harness/test/push-down-wrapper-compatibility.test.ts
- extensions/drm-harness/test/repo-automation-service.push-down-claude.test.ts
- extensions/drm-harness/test/repo-automation-service.push-down-codex.test.ts
- tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
- tests/scripts/ci/PushDownPrivacyScan.Tests.ps1
- tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1
- tests/scripts/claude-hooks/CleanupWorktreeManifestGateMatrix.Tests.ps1
- tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1
- tests/scripts/claude-hooks/PreToolUsePayload.Contract.Tests.ps1
- tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1
- tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1
- tests/scripts/claude-hooks/discovery-capability.Tests.ps1
- tests/scripts/claude-hooks/docs-estate-workflow.EndToEnd.Tests.ps1
- tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCi.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCiOptOut.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Coverage.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.EpicModeStrict.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCi.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiDecision.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiRegression.Tests.ps1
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
- tests/scripts/claude-hooks/enforce-epic-wave-barrier.EarlyStart.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-wave-barrier.FolderResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-wave-barrier.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-wave-barrier.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Issue824.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.ManifestBranch.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.RelativeRecord.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Probe.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.AuthorAsserted.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.Cleanup.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.DocsEstate.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.EpicModeStrict.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.EpicScope.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.ParallelRecords.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.Release.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classifier.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.AttributionTrailer.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BookkeepingLeg.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.C1bCoverage.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CleanupTargetUnresolved.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DevRoot.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DocsEstate.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScope.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeHelperParity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeTargets.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.MergedFollowUp.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandBypass.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-owner-directive-pass-down.NonAscii.Tests.ps1
- tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.FolderResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.Payload.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.DevelopmentDocsRoot.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.FolderResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.EpicAuthorization.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Issue824.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.RelativeRecord.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.BodyNumber.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Cleanup.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.CurrentBranch.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Decision.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Exemption.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.EpicScope.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Issue824.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.ItemArtifactRoot.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.OrchestratorStatePreflight.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Payload.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Release.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.TargetResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.EpicModeStrict.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.TriggerScoping.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.CallTarget.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.CheckpointFolder.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.FolderResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.IdentityResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.TargetResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-prd-feature-before-planner.Tests.ps1
- tests/scripts/claude-hooks/enforce-ux-approve-typed-invocation.Tests.ps1
- tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1
- tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-poetry-venv.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.State.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.State.Tests.ps1
- tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1
- tests/scripts/claude-hooks/hook-cleanup-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/hook-command-consumers.Issue824.Tests.ps1
- tests/scripts/claude-hooks/hook-command-invocation.Issue824Regression.Tests.ps1
- tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1
- tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1
- tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1
- tests/scripts/claude-hooks/hook-dependency-guard.Tests.ps1
- tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1
- tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1
- tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1
- tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1
- tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1
- tests/scripts/claude-hooks/hook-records-only-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1
- tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1
- tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1
- tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1
- tests/scripts/claude-hooks/owner-directive-pass-down-target.Tests.ps1
- tests/scripts/claude-hooks/parallel-records-workflow.EndToEnd.Tests.ps1
- tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1
- tests/scripts/claude-hooks/record-ux-approval.Tests.ps1
- tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1
- tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1
- tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-running-child.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-target-worktree.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-uncaught-error.Tests.ps1
- tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1
- tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-path-match.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1
- tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1
- tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1
- tests/scripts/claude-hooks/validate-docs-role-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-docs-role-output.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Envelope.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.LightRemediation.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Preflight.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Reentry.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.RouteEscalation.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-executor-output.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.Coverage.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.Issue824.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.Tests.ps1
- tests/scripts/claude-hooks/validate-feature-review-coverage.ThresholdsGuard.Tests.ps1
- tests/scripts/claude-hooks/validate-human-exception-runbook-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-human-exception-runbook-output.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output-rejection.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.Envelope.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.FeatureFolder.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.MutationRejection.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectives.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.Reentry.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.WaveBarrier.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.human-interaction.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.model-routing.Tests.ps1
- tests/scripts/claude-hooks/validate-planner-output.Coverage.Tests.ps1
- tests/scripts/claude-hooks/validate-planner-output.PreMortem.Tests.ps1
- tests/scripts/claude-hooks/validate-planner-output.Reentry.Tests.ps1
- tests/scripts/claude-hooks/validate-planner-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-planner-output.Tests.ps1
- tests/scripts/claude-hooks/validate-prd-feature-output.Coverage.Tests.ps1
- tests/scripts/claude-hooks/validate-prd-feature-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-prd-feature-output.Tests.ps1
- tests/scripts/claude-hooks/validate-required-artifact-output.Envelope.Tests.ps1
- tests/scripts/claude-hooks/validate-required-artifact-output.Reentry.Tests.ps1
- tests/scripts/claude-hooks/validate-required-artifact-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-required-artifact-output.Tests.ps1
- tests/scripts/claude-hooks/validate-task-researcher-output.Coverage.Tests.ps1
- tests/scripts/claude-hooks/validate-task-researcher-output.PreMortem.Tests.ps1
- tests/scripts/claude-hooks/validate-task-researcher-output.TargetWorktree.Tests.ps1
- tests/scripts/claude-hooks/validate-task-researcher-output.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Conflict.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1
- tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1
- tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1
- tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1
- tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1
- tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1
- tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1
- tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1
- tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-drift/Invoke-ParallelDriftDetection.Tests.ps1
- tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1
- tests/scripts/claude-lib/parallel-drift/ParallelDrift.Tests.ps1
- tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1
- tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1
- tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.ByHash.Tests.ps1
- tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1
- tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Seam.Tests.ps1
- tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1
- tests/scripts/claude-lib/ux-evidence/UxEvidence.Manifest.Tests.ps1
- tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1
- tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1
- tests/scripts/claude-lib/ux-evidence/UxPenpotRunbook.Tests.ps1
- tests/scripts/claude-lib/ux-workflow/UxWorkflow.Manifest.Tests.ps1
- tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1
- tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1
- tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1
- tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1
- tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1
- tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/ci-baseline-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/claude-runtime-structure.Tests.ps1
- tests/scripts/claude-runtime/claude-settings.Tests.ps1
- tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
- tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1
- tests/scripts/claude-runtime/docs-authoring-roles.WorkflowText.Tests.ps1
- tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1
- tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1
- tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1
- tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1
- tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1
- tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1
- tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1
- tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1
- tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1
- tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
- tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1
- tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
- tests/scripts/claude-runtime/pr-author-coordinator-topology-contract.Tests.ps1
- tests/scripts/claude-runtime/pr-author-issue-link-contract.Tests.ps1
- tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1
- tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/risk-scaled-route-contract.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
- tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1
- tests/scripts/claude-runtime/test-execution-admission-wording.Tests.ps1
- tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1
- tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1
- tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1
- tests/scripts/codex-hooks/codex-epic-child-launch-attestation.Coverage.Tests.ps1
- tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1
- tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1
- tests/scripts/codex-hooks/codex-validate-pr-author-output.Tests.ps1
- tests/scripts/codex-hooks/codex-worktree-binding-hook.Tests.ps1
- tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1
- tests/scripts/codex-hooks/discovery-capability.Tests.ps1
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
- tests/scripts/codex-hooks/enforce-epic-wave-barrier.Coverage.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-wave-barrier.EarlyStart.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-issue824.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-trigger-scoping.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-bookkeeping-leg.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classification.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classify.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-cleanup-target-unresolved.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-cleanup.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Selectors.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-dev-root.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-docs.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-fan-in.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-resolution.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope-targets.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Decision.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign-repository.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-merged-follow-up.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-routing.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-operand-bypass.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-release-allowance.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-target-worktree.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-trigger-scoping.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1
- tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1
- tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1
- tests/scripts/codex-hooks/epic-child-launch-hardening.Tests.ps1
- tests/scripts/codex-hooks/epic-child-worktree-launcher.Tests.ps1
- tests/scripts/codex-hooks/epic-wave-launch-binding.Tests.ps1
- tests/scripts/codex-hooks/feature-review-coverage-floor-parity.Tests.ps1
- tests/scripts/codex-hooks/feature-review-coverage-narrowing-parity.Tests.ps1
- tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1
- tests/scripts/codex-hooks/hook-dependency-guard.Tests.ps1
- tests/scripts/codex-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1
- tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1
- tests/scripts/codex-hooks/record-ux-approval.StateAndWorktree.Tests.ps1
- tests/scripts/codex-hooks/record-ux-approval.Tests.ps1
- tests/scripts/codex-hooks/validate-feature-review-coverage.Coverage.Tests.ps1
- tests/scripts/dev-tools/HookProcessCost.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1
- tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1
- tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
- tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1
- tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1
- tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1
- tests/scripts/dev-tools/post-codex-worktree-session.Tests.ps1
- tests/scripts/dev_tools/codex_native_converter/test_end_to_end.py
- tests/scripts/dev_tools/codex_native_converter/test_mapping.py
- tests/scripts/dev_tools/codex_native_converter/test_rewrites.py
- tests/scripts/dev_tools/codex_native_converter/test_validation.py
- tests/scripts/dev_tools/test_bash_command_shape_surfaces.py
- tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py
- tests/scripts/dev_tools/test_blast_radius_extraction.py
- tests/scripts/dev_tools/test_blast_radius_generic_contracts.py
- tests/scripts/dev_tools/test_blast_radius_invariants.py
- tests/scripts/dev_tools/test_blast_radius_mandate_reads.py
- tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py
- tests/scripts/dev_tools/test_blast_radius_normalization.py
- tests/scripts/dev_tools/test_check_quality_tiers.py
- tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py
- tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py
- tests/scripts/dev_tools/test_claude_payload_scope_support.py
- tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py
- tests/scripts/dev_tools/test_claude_rules_frontmatter.py
- tests/scripts/dev_tools/test_codex_core_manifest_closure.py
- tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py
- tests/scripts/dev_tools/test_discovery_documentation_contracts.py
- tests/scripts/dev_tools/test_discovery_publication_contracts.py
- tests/scripts/dev_tools/test_epic_bounded_child_return_contract.py
- tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py
- tests/scripts/dev_tools/test_epic_orchestrator_permission_contracts.py
- tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py
- tests/scripts/dev_tools/test_execution_environment_brief_contracts.py
- tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py
- tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py
- tests/scripts/dev_tools/test_parallel_complexity_routing_contracts.py
- tests/scripts/dev_tools/test_parallel_drift_detection.py
- tests/scripts/dev_tools/test_parallel_drift_scheduling.py
- tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py
- tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py
- tests/scripts/dev_tools/test_parallel_kickoff_template_seam.py
- tests/scripts/dev_tools/test_parallel_mutation_admission.py
- tests/scripts/dev_tools/test_parallel_mutation_rejection_signal_contracts.py
- tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py
- tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_surface_contracts_landed.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay_demote.py
- tests/scripts/dev_tools/test_push_down_claude_config_carriage.py
- tests/scripts/dev_tools/test_push_down_claude_customizations.py
- tests/scripts/dev_tools/test_push_down_claude_destination_writes.py
- tests/scripts/dev_tools/test_push_down_claude_exclusion_filter.py
- tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py
- tests/scripts/dev_tools/test_push_down_claude_pack_end_to_end.py
- tests/scripts/dev_tools/test_push_down_claude_pack_memory_modes.py
- tests/scripts/dev_tools/test_push_down_claude_pack_selection.py
- tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_variant_packs.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py
- tests/scripts/dev_tools/test_push_down_codex_pack_selection.py
- tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py
- tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py
- tests/scripts/dev_tools/test_quality_tiers_contract.py
- tests/scripts/dev_tools/test_quality_tiers_contract_classification.py
- tests/scripts/dev_tools/test_single_pass_preflight_contracts.py
- tests/scripts/dev_tools/test_skill_bundle_contract_repo.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_parallel_dispatch.py
- tests/scripts/dev_tools/test_validate_parallel_orchestrator_state_mergeable.py
- tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1
- tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1
- tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1
- tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1
- tests/scripts/harness/HarnessInventory.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.Tests.ps1
- tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1
- tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
