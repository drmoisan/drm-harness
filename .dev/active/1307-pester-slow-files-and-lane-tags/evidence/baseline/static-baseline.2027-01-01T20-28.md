# Static baseline (P0-T1)

Timestamp: 2027-01-01T20-28
Command: Invoke-PoshQCFormat; Invoke-PoshQCAnalyze; Invoke-PoshQCLeakScan; poetry run black --check .; poetry run ruff check; poetry run pyright; Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 0
Output Summary: every static stage is clean on the merge-base content, and every mirrored set is byte-identical.

| Stage | Exit code | Result |
|---|---|---|
| PowerShell format | 0 | `git status --porcelain` equal before and after |
| PSScriptAnalyzer | 0 | no finding |
| Leak scan | 0 | 1044 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| Black check | 0 | 1086 files would be left unchanged |
| Ruff | 0 | All checks passed |
| Pyright | 0 | 0 errors, 0 warnings, 0 informations |
| Harness generation check | 0 | no drift |

The PowerShell stages ran repository-wide before any edit of this plan.

## Physical line counts of the Write Set

| File | Mode | Lines |
|---|---|---|
| `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | modify | 260 |
| `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | modify | 260 |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | modify | 260 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | modify | 260 |
| `.agents/skills/execution-environment/SKILL.md` | modify | 286 |
| `.claude/skills/execution-environment/SKILL.md` | modify | 286 |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | modify | 286 |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | modify | 286 |
| `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` | modify | 841 |
| `.claude/lib/docs/DocsSchema.psm1` | modify | 406 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1` | modify | 406 |
| `.claude/lib/docs/DocsPythonTokens.psm1` | modify | 271 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1` | modify | 271 |
| `.claude/lib/blast-radius/BlastRadiusConflict.psm1` | modify | 469 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusConflict.psm1` | modify | 469 |
| `.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | modify | 156 |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryEncoding.psm1` | modify | 156 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1` | modify | 156 |
| `scripts/powershell/PoshQC/PoshQC.Lane.psm1` | create | absent |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Lane.psm1` | create | absent |
| `scripts/powershell/PoshQC/PoshQC.Testing.psm1` | modify | 585 |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Testing.psm1` | modify | 585 |
| `scripts/powershell/PoshQC/PoshQC.psm1` | modify | 173 |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` | modify | 173 |
| `scripts/powershell/PoshQC/PoshQC.psd1` | modify | 40 |
| `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psd1` | modify | 40 |
| `scripts/powershell/PoshQC/README.md` | modify | 132 |
| `extensions/drm-harness/resources/powershell/PoshQC/README.md` | modify | 132 |
| `.github/workflows/_poshqc.yml` | modify | 216 |
| `.github/workflows/README.md` | modify | 205 |
| `config/poshqc-shard-weights.json` | modify | 823 |
| `tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1` | modify | 7 |
| `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1` | modify | 261 |
| `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Observation.Tests.ps1` | create | absent |
| `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` | create | absent |
| `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1` | modify | 229 |
| `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | modify | 435 |
| `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | modify | 91 |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` | create | absent |
| `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | modify | 368 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1` | create | absent |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` | modify | 319 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1` | modify | 122 |
| `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1` | modify | 107 |
| `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1` | modify | 155 |
| `tests/scripts/claude-lib/blast-radius/BlastRadiusConflict.MergeableMemo.Tests.ps1` | create | absent |
| `tests/scripts/claude-lib/discovery-validation/DiscoveryEncoding.StringEscape.Tests.ps1` | create | absent |
| `tests/scripts/claude-lib/docs/DocsPythonTokens.NameWhitespacePosition.Tests.ps1` | create | absent |
| `tests/scripts/claude-lib/docs/DocsSchema.Cache.Tests.ps1` | create | absent |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1` | create | absent |
| `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1` | modify | 171 |
| `tests/scripts/claude-runtime/HookDependencyGraph.EdgeMemo.Tests.ps1` | create | absent |
| `tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1` | modify | 367 |
| `tests/scripts/claude-runtime/HookImportFailureExemptions.Helpers.ps1` | modify | 177 |
| `tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1` | modify | 171 |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` | modify | 609 |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | modify | 281 |
| `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` | modify | 98 |
| `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` | modify | 156 |
| `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` | modify | 218 |
| `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | modify | 97 |
| `tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1` | create | absent |
| `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1` | modify | 222 |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1` | create | absent |
| `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1` | modify | 91 |
| `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` | modify | 677 |
| `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` | modify | 91 |
| `tests/scripts/powershell/PoshQC/PoshQC.Lane.Tests.ps1` | create | absent |
| `tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1` | create | absent |
| `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` | modify | 243 |

| Mirrored set | Copies | Byte-identical |
|---|---|---|
| `skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` | 4 | True |
| `skills/execution-environment/SKILL.md` | 4 | True |
| `lib/docs/DocsSchema.psm1` | 2 | True |
| `lib/docs/DocsPythonTokens.psm1` | 2 | True |
| `lib/blast-radius/BlastRadiusConflict.psm1` | 2 | True |
| `lib/discovery-validation/DiscoveryEncoding.psm1` | 3 | True |
| `powershell/PoshQC/PoshQC.Testing.psm1` | 2 | True |
| `powershell/PoshQC/PoshQC.psm1` | 2 | True |
| `powershell/PoshQC/PoshQC.psd1` | 2 | True |
| `powershell/PoshQC/README.md` | 2 | True |
