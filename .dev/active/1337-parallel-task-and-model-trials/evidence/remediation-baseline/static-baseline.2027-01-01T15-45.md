# Static baseline of remediation cycle 1 (P0-T1)

Timestamp: 2027-01-01T15-45
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `ce2dcf1f2`
EXIT_CODE: 0
Output Summary: every step exited 0, no step changed a tracked file, and no step reported a finding.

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

## Direct checks

The repository format and analyzer runs skip `.claude/` on this host. These files were therefore checked by name with the repository settings:

| File below a dot folder | `Invoke-ScriptAnalyzer` | `Invoke-Formatter` in check form |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 0 findings | no difference |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 findings | no difference |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | 0 findings | no difference |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 findings | no difference |

## Test and coverage reference

No test suite runs in this phase. The reference for tests is `evidence/qa-gates/final-tests.2027-01-01T15-29.md`, and the reference for coverage is `evidence/qa-gates/coverage-delta.2027-01-01T15-29.md`. Each is the latest file of its name.
