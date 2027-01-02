# Static baseline, Python (issue #1385)

Timestamp: 2027-01-02T13-04
Command: env -u VIRTUAL_ENV poetry run black --check . ; poetry run ruff check . ; poetry run pyright
EXIT_CODE: 0
Output Summary: black exit code 0, 1099 files unchanged; ruff exit code 0, 0 errors; pyright exit code 0, 0 errors and 0 warnings. Run at 2027-01-02T12-57 on head 9fb47273f.

- A first attempt gave exit code 1 for each tool, because the virtual environment of the worktree held neither ruff nor pyright and lacked a dependency of black. `poetry install` completed the environment; no tracked file changed.
