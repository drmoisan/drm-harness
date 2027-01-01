# Final static checks: powershell

Timestamp: 2027-01-01T15-03
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `d274bd828`
EXIT_CODE: 0
Output Summary: every step exited 0 with no finding, which equals the baseline. No step changed a tracked file.

| Step | Command | Exit | Findings |
|---|---|---|---|
| Format | `Invoke-PoshQCFormat` | 0 | 0 files rewritten |
| Analyze | `Invoke-PoshQCAnalyze` | 0 | 0 |
| Console leak scan | PoshQC leak scan | 0 | 0 failures (1029 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.) |
| Type check | none; PowerShell has no type checker | n/a | n/a |

## Direct checks

The folder scans skip `.claude/` and `.codex/`, and the bundle copies below such folders. Every changed PowerShell file, including the gate, the new hook, and their two bundle copies, was therefore checked by name with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`. `Invoke-ScriptAnalyzer` can stop with an internal null reference; the check was then repeated, and only a run without an error counts.

| File | `Invoke-ScriptAnalyzer` findings | `Invoke-Formatter` in check form | Lines |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 0 | no difference | 251 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 | no difference | 507 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 0 | no difference | 251 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 | no difference | 507 |
| `scripts/dev-tools/Invoke-TaskTrial.ps1` | 0 | no difference | 356 |
| `scripts/dev-tools/TaskTrial.psm1` | 0 | no difference | 423 |
| `scripts/dev-tools/TaskTrialPlan.psm1` | 0 | no difference | 325 |
| `scripts/dev-tools/TaskTrialRecord.psm1` | 0 | no difference | 342 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1` | 0 | no difference | 299 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1` | 0 | no difference | 109 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | 0 | no difference | 245 |
| `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateTaskTrials.Tests.ps1` | 0 | no difference | 44 |
| `tests/scripts/claude-runtime/task-trial-skill-contract.Tests.ps1` | 0 | no difference | 69 |
| `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1` | 0 | no difference | 391 |
| `tests/scripts/dev-tools/TaskTrial.Parallel.Tests.ps1` | 0 | no difference | 260 |
| `tests/scripts/dev-tools/TaskTrial.Routine.Tests.ps1` | 0 | no difference | 186 |
| `tests/scripts/dev-tools/TaskTrialPlan.Tests.ps1` | 0 | no difference | 199 |
| `tests/scripts/dev-tools/TaskTrialRecord.Tests.ps1` | 0 | no difference | 148 |
| `tests/scripts/dev-tools/TaskTrialReport.Tests.ps1` | 0 | no difference | 130 |

Contract checks on the same tree, each with exit 0: `poetry run python -m scripts.dev_tools.check_quality_tiers` (41 entries, 41 projects), `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`, and `Invoke-HarnessGeneration.ps1 -Check` (no drift).
