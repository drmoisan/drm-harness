# Final static checks: typescript

Timestamp: 2027-01-01T15-03
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `d274bd828`
EXIT_CODE: 0
Output Summary: every step exited 0 with no finding, which equals the baseline. No step changed a tracked file.

| Step | Command | Exit | Findings |
|---|---|---|---|
| Format, root | `npm run format:check` | 0 | 0 |
| Lint, root | `npm run lint` | 0 | 0 |
| Type check, root | `npm run typecheck` | 0 | 0 |
| Format, extension | `npx prettier --check` on `src`, `test`, and the configuration files | 0 | 0 |
| Lint, extension | `npm run lint` in `extensions/drm-harness` | 0 | 0 |
| Type check, extension | `npm run typecheck` in `extensions/drm-harness` | 0 | 0 |

Contract checks on the same tree, each with exit 0: `poetry run python -m scripts.dev_tools.check_quality_tiers` (41 entries, 41 projects), `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`, and `Invoke-HarnessGeneration.ps1 -Check` (no drift).
