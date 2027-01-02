# Final Python static checks

Timestamp: 2027-01-01T23-49
Command: env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright
EXIT_CODE: 0
Output Summary: zero files to reformat and zero findings.

| Step | Exit code | Result |
|---|---|---|
| Black (check) | 0 | 1086 files unchanged |
| Ruff | 0 | 0 findings |
| Pyright | 0 | 0 errors, 0 warnings, 0 informations |
