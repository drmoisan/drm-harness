# Final QC static, Python (issue #1385, P2-T2)

Timestamp: 2027-01-02T15-17
Command: env -u VIRTUAL_ENV poetry run black --check . ; poetry run ruff check . ; poetry run pyright
EXIT_CODE: 0
Output Summary: black exit code 0, 1099 files unchanged; ruff exit code 0, 0 errors; pyright exit code 0, 0 errors. No type, lint, or format error.
Pass type: full
Tier: CURRENT
Restart reason: none (first pass)
Trigger files: none
Head: 919fa1b0c314a77ce85e1ef6ee9920d129db4185

- `git status --porcelain` is empty before and after the formatter, which runs in check mode and writes no file, so the file hashes before and after are equal.
