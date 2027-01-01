# Static baseline of remediation cycle 2 (P0-T1)

Timestamp: 2027-01-01T16-50
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `f899f117e`
EXIT_CODE: 0
Output Summary: every step exited 0, no step changed a tracked file, and no step reported a finding.

## Direct checks of the three PowerShell files

The repository format and analyzer runs skip `.claude/` on this host, so these files were checked by name.

| File | Command | Exit | Findings |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 0 | 0 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Invoke-Formatter` in check form with the repository settings | 0 | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 0 | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `Invoke-Formatter` in check form with the repository settings | 0 | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 0 | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` | `Invoke-Formatter` in check form with the repository settings | 0 | 0 |

## Repository steps

| Language | Step | Command | Exit | Findings |
|---|---|---|---|---|
| PowerShell | Format | `Invoke-PoshQCFormat` | 0 | 0 files rewritten (1186 already formatted) |
| PowerShell | Analyze | `Invoke-PoshQCAnalyze` | 0 | 0 |
| PowerShell | Console leak scan | `Invoke-PoshQCLeakScan` | 0 | 0 failures (1029 files, 82 findings, 80 exempt, 2 allowlisted) |
| PowerShell | Direct format and analysis | `Invoke-Formatter` in check form and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, on each PowerShell file of the branch | 0 | 0 findings, no format difference (19 files) |
| Python | Format | `poetry run black --check .` | 0 | 0 (1086 files) |
| Python | Lint | `poetry run ruff check .` | 0 | 0 |
| Python | Type check | `poetry run pyright` | 0 | 0 |
| TypeScript, root | Format | `npm run format:check` | 0 | 0 |
| TypeScript, root | Lint | `npm run lint` | 0 | 0 |
| TypeScript, root | Type check | `npm run typecheck` | 0 | 0 |
| TypeScript, extension | Format | `npx prettier --check` on `src`, `test`, and the configuration files | 0 | 0 |
| TypeScript, extension | Lint | `npm run lint` in `extensions/drm-harness` | 0 | 0 |
| TypeScript, extension | Type check | `npm run typecheck` in `extensions/drm-harness` | 0 | 0 |
| Contract | Codex variants | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| Contract | Quality tiers | `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | 0 |
| Contract | Harness generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

PowerShell has no type checker.

## Test and coverage reference

No test suite runs in this phase, and this cycle changes no Python or TypeScript file. The references are `evidence/qa-gates/remediation-gate.2027-01-01T16-33.md`, `evidence/qa-gates/final-tests.2027-01-01T15-29.md`, and `evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`.
