# Final-QC static artifact: Python (issue #1327, [P7-T2])

Timestamp: 2027-01-01T18-01
Command: `poetry run black --check .`; `poetry run ruff check`; `poetry run pyright`; `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`; `poetry run python -m scripts.dev_tools.check_quality_tiers`
EXIT_CODE: 0
Output Summary: Final pass of the final QA loop on commit 85b6a6360. Every step exited 0 with no finding; the P0-T1 baseline recorded 0 findings, so there is no finding beyond the baseline.

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format | `poetry run black --check .` | 0 | 0 (1090 files would be left unchanged) |
| Lint | `poetry run ruff check` | 0 | 0 |
| Type check | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| Codex agent variants | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |
| Quality tiers | `poetry run python -m scripts.dev_tools.check_quality_tiers` | 0 | OK (43 entries, 43 discovered projects) |

Restarts: the final QA loop was restarted twice, each time from its first step: after the first pass (failing Pester tests, `evidence/other/final-qa-restart.*.md`) and after the second pass (repo-wide PowerShell line coverage 0.0052 percentage points below the baseline, `evidence/other/final-qa-restart-2.*.md`). The figures above are those of the third pass. No Python file changed between the passes.

## Log

```text
STEP 2027-01-01T17-43 poetry run black --check .
1090 files would be left unchanged.
EXIT 0
STEP 2027-01-01T17-43 poetry run ruff check
All checks passed!
EXIT 0
STEP 2027-01-01T17-43 poetry run pyright
0 errors, 0 warnings, 0 informations
EXIT 0
STEP 2027-01-01T17-44 poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT 0
STEP 2027-01-01T17-44 poetry run python -m scripts.dev_tools.check_quality_tiers
quality-tiers: OK (43 entries, 43 discovered projects)
EXIT 0
```
