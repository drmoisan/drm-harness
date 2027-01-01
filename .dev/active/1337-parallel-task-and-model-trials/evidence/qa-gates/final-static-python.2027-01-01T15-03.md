# Final static checks: python

Timestamp: 2027-01-01T15-03
Command: every step below, run in one pass by `sh SCRATCH/static.sh` at commit `d274bd828`
EXIT_CODE: 0
Output Summary: every step exited 0 with no finding, which equals the baseline. No step changed a tracked file.

| Step | Command | Exit | Findings |
|---|---|---|---|
| Format | `poetry run black --check .` | 0 | 0 (1086 files) |
| Lint | `poetry run ruff check .` | 0 | 0 |
| Type check | `poetry run pyright` | 0 | 0 errors |

Contract checks on the same tree, each with exit 0: `poetry run python -m scripts.dev_tools.check_quality_tiers` (41 entries, 41 projects), `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`, and `Invoke-HarnessGeneration.ps1 -Check` (no drift).
