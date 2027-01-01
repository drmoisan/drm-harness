# Final QC static: Python

Head: 8d28ab1c583ca9037e751036b28d4ae3d1eff174 (merge of the integration tip)

Timestamp: 2027-01-01T06-35
Command: env -u VIRTUAL_ENV poetry run black --check .
EXIT_CODE: 0
Output Summary: 1090 files would be left unchanged, none reformatted; finding count 0 (Phase 0: 0).

Timestamp: 2027-01-01T06-35
Command: env -u VIRTUAL_ENV poetry run ruff check
EXIT_CODE: 0
Output Summary: All checks passed; finding count 0 (Phase 0: 0).

Timestamp: 2027-01-01T06-35
Command: env -u VIRTUAL_ENV poetry run pyright
EXIT_CODE: 0
Output Summary: 0 errors, 0 warnings, 0 informations; finding count 0 (Phase 0: 0).

Contract checks, same run: generate_codex_agent_variants --check exit 0; check_quality_tiers exit 0.
Working tree after the steps: git status --porcelain empty.
