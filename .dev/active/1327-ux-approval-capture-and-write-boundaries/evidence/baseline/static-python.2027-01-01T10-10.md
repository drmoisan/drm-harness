# Static baseline: Python

Each step ran from the worktree root with `VIRTUAL_ENV` unset. The commands cover the whole repository, which includes `scripts/dev_tools` and `tests/scripts/dev_tools`.

Timestamp: 2027-01-01T10-02
Command: poetry run black --check .
EXIT_CODE: 0
Output Summary: 1090 files would be left unchanged; finding count 0.

Timestamp: 2027-01-01T10-02
Command: poetry run ruff check
EXIT_CODE: 0
Output Summary: no finding; finding count 0.

Timestamp: 2027-01-01T10-02
Command: poetry run pyright
EXIT_CODE: 0
Output Summary: 0 errors, 0 warnings, 0 informations; finding count 0.

Timestamp: 2027-01-01T10-03
Command: poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
EXIT_CODE: 0
Output Summary: no drift reported; finding count 0.

Timestamp: 2027-01-01T10-03
Command: poetry run python -m scripts.dev_tools.check_quality_tiers
EXIT_CODE: 0
Output Summary: the tier classification check passed; finding count 0.
