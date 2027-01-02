# Final QA confirmation pass: static stages, generation, and contract checks (issue #1327)

Timestamp: 2027-01-01T21-26
Command: `sh SCRATCH/issue-1327-confirm-static.sh`, which runs, in order: `poetry run black --check .`; `poetry run ruff check`; `poetry run pyright`; `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`; `poetry run python -m scripts.dev_tools.check_quality_tiers`; in `extensions/drm-harness`: `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs`, `npm run lint`, `npm run typecheck`; `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam; `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over every PoshQC-scanned file; `Invoke-PoshQCLeakScan`; `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`
EXIT_CODE: 0
Head SHA: 68a0ce773d9ed2fe848579ce8b40b8908d100198
Output Summary: Verification-only confirmation pass on head 68a0ce773, run from 2027-01-01T21-06 to 2027-01-01T21-09 UTC. Every step exited 0 with no finding and no file rewritten; `git status --short` was empty after the stages. No production or test file was changed by this pass.

| Stage | Language | Command | Exit code | Result |
| --- | --- | --- | --- | --- |
| 1 Format | Python | `poetry run black --check .` | 0 | 1095 files would be left unchanged |
| 2 Lint | Python | `poetry run ruff check` | 0 | All checks passed, 0 findings |
| 3 Type check | Python | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| 1 Format | TypeScript | `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs` | 0 | all matched files use the Prettier code style |
| 2 Lint | TypeScript | `npm run lint` | 0 | 0 findings |
| 3 Type check | TypeScript | `npm run typecheck` | 0 | 0 errors |
| 1 Format | PowerShell | `Invoke-PoshQCFormat` (non-writing `WriteFile` seam) | 0 | 0 files needing format of 1264 |
| 2 Lint | PowerShell | `Invoke-ScriptAnalyzer` with the repository settings | 0 | 0 findings in 1264 files |
| 2 Leak scan | PowerShell | `Invoke-PoshQCLeakScan` | 0 | 1092 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| 3 Type check | PowerShell | not applicable | n/a | n/a |
| 4 Architecture boundary | all | none | n/a | the repository defines no architecture-boundary command |
| 6 Contract | Python | `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | OK (44 entries, 44 discovered projects) |
| 6 Contract | Python | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |
| 6 Contract | PowerShell | `Invoke-HarnessGeneration.ps1 -Check` | 0 | `harness-generation: no drift` |
| 7 Integration | all | CI only | n/a | not run locally |

## Comparison

- Previous final pass at 85b6a6360 (`final-qc-static-*.2027-01-01T18-02.md`): 0 findings in every step; PowerShell files 1206, leak scan 1042 files with 0 failures; black 1090 files; quality tiers 43 entries. The larger file counts of this pass come from the merge a92222af0 of the integration branch.
- Remediation gate of cycle 2 (`phase-gate.P1.2027-01-01T20-43.md`, commit 569e0b95d): black 1095 files, analyzer 1264 files, leak scan 1092 files, all with 0 findings or failures. This pass has the same counts and results.
- Phase 0 static baselines (`evidence/baseline/static-*.2027-01-01T10-10.md`): 0 findings; no finding beyond the baseline.

## Line counts of the Codex preimplementation gate

`wc -l` on head 68a0ce773: `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` 500 lines; `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` 500 lines.
