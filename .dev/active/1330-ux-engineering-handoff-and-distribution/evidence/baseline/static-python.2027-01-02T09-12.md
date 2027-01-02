# Static baseline: Python (issue #1330)

Timestamp: 2027-01-02T09-12
Head: 12cb815cc4ea7bd85cf765070849dc6dbef35305 (the later commits of Phase 0 add evidence files only)
Source: the static stages of the sync check, run once on this tree before any source file changed
Command: the steps below, run in the worktree with `VIRTUAL_ENV` unset
EXIT_CODE: 0

| Step | Run at | EXIT_CODE | Findings |
| --- | --- | --- | --- |
| `poetry run black --check .` | 2027-01-02T09-01 | 0 | 1096 files, 0 to change |
| `poetry run ruff check` | 2027-01-02T09-01 | 0 | 0 |
| `poetry run pyright` | 2027-01-02T09-01 | 0 | 0 errors, 0 warnings |
| `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 2027-01-02T09-02 | 0 | no drift |
| `poetry run python -m scripts.dev_tools.check_quality_tiers` | 2027-01-02T09-02 | 0 | 45 entries, 45 projects |

Output Summary: 0 findings in every step.
