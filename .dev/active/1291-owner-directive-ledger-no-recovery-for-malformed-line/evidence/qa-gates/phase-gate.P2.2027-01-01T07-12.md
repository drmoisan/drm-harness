Timestamp: 2027-01-01T07-12
Command: SCRATCH/issue-1291-repo.sh; Invoke-PhaseGate.ps1 run 2 6c647b0fce04fbdc4bcda7eb10129a5acf9486b9 --suite pytest <pytest union> --suite pester -TestPath <Pester union>; Invoke-PhaseGate.ps1 check
EXIT_CODE: 0
Output Summary:
- Commit under test: 6c647b0fce04fbdc4bcda7eb10129a5acf9486b9. The gate ran concurrently: run exit 0, result `passed` for that commit, and `Invoke-PhaseGate.ps1 check` exit 0.
- Stage 1 format: `Invoke-PoshQCFormat` across the repository, exit 0, no file changed.
- Stage 2 lint: `Invoke-PoshQCAnalyze` across the repository, exit 0, 0 findings.
- Stage 3 type check: N/A for PowerShell; no Python or TypeScript file changed.
- Stage 4 architecture-boundary: `Invoke-PoshQCLeakScan`, exit 0, 0 failures; the repository defines no other PowerShell boundary check.
- Stage 5 unit: pester exit 0, 1762 tests, 0 failures, 156 s, queue 0 s; pytest exit 0, 14 passed, 1 s.
- Stage 6 contract: `Invoke-HarnessGeneration.ps1 -Check`, exit 0, no drift.
- Result file: `artifacts/phase-gates/phase-gate.P2.2027-01-01T07-09-46-928.json`.
- Diff from the merge base of `origin/main` and `HEAD` under `.claude/hooks`, `.claude/lib`, and `tests`: only HOOK, NEW-TESTS, and PASS-DOWN-TESTS. `.claude/hooks/enforce-owner-directive-pass-down.ps1`, every `.claude/lib/orchestrator-state/` module, and the two suites that AC-10 names have no change; `git status --porcelain` lists no path.
- Union rule: the test selections of [P2-T1] to [P2-T3] plus the suites that the plan lists for this gate.

Pester union:
- `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.NonAscii.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1`
- `tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1`
- `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1`
- `tests/scripts/claude-hooks/owner-directive-pass-down-target.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.Envelope.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.FeatureFolder.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.human-interaction.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.model-routing.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.MutationRejection.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectives.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.PauseAndHalt.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.Reentry.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output-rejection.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.TargetWorktree.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.WaveBarrier.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.WorktreeResolution.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectives.Entry.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectives.Records.Tests.ps1`
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectives.Tests.ps1`
- `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1`
- `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`
- `tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1`

pytest union:
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
