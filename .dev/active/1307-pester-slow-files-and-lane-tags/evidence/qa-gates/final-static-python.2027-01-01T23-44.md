Timestamp: 2027-01-01T23-44
Command: env -u VIRTUAL_ENV poetry run black --check . ; poetry run ruff check . ; poetry run pyright, at 9ea4acc043815294e5569db668f6b55e2393242f
EXIT_CODE: 0
Output Summary: every step exits 0 with 0 findings.

| Step | Exit code | Findings |
|---|---|---|
| black --check | 0 | 0 of 1086 files |
| ruff check | 0 | 0 |
| pyright | 0 | 0 errors |
