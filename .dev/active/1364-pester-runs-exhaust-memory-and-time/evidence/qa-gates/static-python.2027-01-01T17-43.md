# Final static checks: Python (issue #1364)

Timestamp: 2027-01-01T17-43
Command: `poetry run black --check`, `poetry run ruff check`, `poetry run pyright` on `tests/scripts/dev_tools/test_poshqc_bundled_parity.py`
EXIT_CODE: 0
Output Summary: every check passes; Black would rewrite no file.

| Check | Exit code | Findings |
|---|---|---|
| Black | 0 | 0 files would change |
| Ruff | 0 | 0 |
| Pyright | 0 | 0 errors |
