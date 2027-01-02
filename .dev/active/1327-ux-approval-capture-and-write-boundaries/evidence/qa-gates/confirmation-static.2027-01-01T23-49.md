# Final QA confirmation pass, cycle 3: static stages, generation, and contract checks (issue #1327, [P3-T3])

Timestamp: 2027-01-01T23-49
Command: `sh SCRATCH/issue-1327-r3-gate-static.sh r3confirm`, which runs, in order: `poetry run black --check .`; `poetry run ruff check`; `poetry run pyright`; `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`; `poetry run python -m scripts.dev_tools.check_quality_tiers`; in `extensions/drm-harness`: `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs`, `npm run lint`, `npm run typecheck`; `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam; `Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over every PoshQC-scanned file; `Invoke-PoshQCLeakScan`; `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`; then `sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-all-files.txt` (format check and analyzer for the 13 changed PowerShell files, each named by path, because files below dot folders are named explicitly)
EXIT_CODE: 0
Head SHA: 7b565d8f71324cb375943a9fff7e5916daeda73d
Output Summary: Verification-only confirmation pass on head 7b565d8f7, run from 2027-01-01T23-46 to 2027-01-01T23-48 UTC. Every step exited 0 with no finding and no file rewritten; `git status --short` was empty after the stages. `Invoke-PhaseGate.ps1 check` exited 0 before the pass. The last change outside `evidence/` and the plan is commit 761d3d1fb (hook files and two suites); the commits after it change the plan, `spec.md` and `user-story.md` (two checkboxes), and evidence only.

| Stage | Language | Command | Exit code | Result |
| --- | --- | --- | --- | --- |
| 1 Format | Python | `poetry run black --check .` | 0 | 1095 files would be left unchanged |
| 2 Lint | Python | `poetry run ruff check` | 0 | All checks passed, 0 findings |
| 3 Type check | Python | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| 1 Format | TypeScript | `npx prettier --check src/**/*.ts test/**/*.ts *.json *.cjs` | 0 | 0 files need formatting |
| 2 Lint | TypeScript | `npm run lint` | 0 | 0 findings |
| 3 Type check | TypeScript | `npm run typecheck` | 0 | 0 errors |
| 1 Format | PowerShell | `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam | 0 | 0 files need formatting |
| 2 Lint | PowerShell | `Invoke-ScriptAnalyzer` with the repository settings | 0 | files=1267 findings=0 |
| 1, 2 | PowerShell | format check and analyzer of the 13 changed files by path | 0 | format-drift=0 analyzer-findings=0 |
| 2 Leak scan | PowerShell | `Invoke-PoshQCLeakScan` | 0 | 1095 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures |
| 3 Type check | PowerShell | not applicable | n/a | PowerShell has no type checker |
| 4 Architecture boundary | all | none | n/a | the repository defines no architecture-boundary command |
| 6 Contract | Python | `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | OK, 0 findings |
| 6 Contract | generation | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |
| 6 Contract | generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | harness-generation: no drift |
