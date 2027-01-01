# Static baseline (P0-T1)

Timestamp: 2027-01-01T12-07
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `26fe2e72d`
EXIT_CODE: 0
Output Summary: every step exited 0, no step changed a tracked file, and no step reported a finding.

| Language | Step | Command | Exit | Findings |
|---|---|---|---|---|
| PowerShell | Format | `Invoke-PoshQCFormat` | 0 | 0 files rewritten |
| PowerShell | Analyze | `Invoke-PoshQCAnalyze` | 0 | 0 |
| PowerShell | Console leak scan | PoshQC leak scan | 0 | 0 failures (1020 files; 81 matches, of which 79 are exempt and 2 are allowlisted) |
| PowerShell | Type check | none; PowerShell has no type checker | n/a | n/a |
| Python | Format | `poetry run black --check .` | 0 | 0 (1085 files) |
| Python | Lint | `poetry run ruff check .` | 0 | 0 |
| Python | Type check | `poetry run pyright` | 0 | 0 errors, 0 warnings |
| TypeScript, root | Format | `npm run format:check` | 0 | 0 |
| TypeScript, root | Lint | `npm run lint` | 0 | 0 |
| TypeScript, root | Type check | `npm run typecheck` | 0 | 0 |
| TypeScript, extension | Format | `npx prettier --check` on `src`, `test`, and the configuration files | 0 | 0 |
| TypeScript, extension | Lint | `npm run lint` in `extensions/drm-harness` | 0 | 0 |
| TypeScript, extension | Type check | `npm run typecheck` in `extensions/drm-harness` | 0 | 0 |
| Contract | Codex variants | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 |
| Contract | Harness generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

## Direct check of the gate file

The PoshQC folder scans skip `.claude/` and `.codex/`. The gate file was therefore checked by name with the repository settings `scripts/powershell/PoshQC/settings/pssa.settings.psd1`:

| File | `Invoke-ScriptAnalyzer` | `Invoke-Formatter` in check form |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 findings | no difference |
