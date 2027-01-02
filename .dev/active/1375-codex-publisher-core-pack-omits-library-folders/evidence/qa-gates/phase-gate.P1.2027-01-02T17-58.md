# Phase gate P1

Timestamp: 2027-01-02T17-58
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_codex_pack_publication.py --no-cov
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- gate: inline (the phase has expected failures). Result: PASS.
- union: tests/scripts/dev_tools/test_push_down_codex_pack_publication.py; rule: the test file created and changed by P1-T1 and P1-T2 (no production file changed).
- format (poetry run black --check .): exit 0, 1100 files unchanged.
- lint (poetry run ruff check .): exit 0, 0 findings.
- type check (poetry run pyright): 0 errors.
- architecture-boundary tests: none defined for Python in this repository.
- contract checks (generate_codex_agent_variants --check): exit 0.
- unit stage: 13 failed, 2 passed. The only failures are the [expect-fail] tests, listed below.

Expected failures:
- test_pack_selection_publishes_every_manifest_path [core], [python], [powershell], [typescript], [csharp-modern], [csharp-legacy]
- test_listed_library_file_is_published_in_pack_mode
- test_unpublishable_listed_path_raises_before_any_write [physical-source], [library-source], [unmapped-library-folder]
- test_error_names_every_missing_path_in_sorted_order
- test_missing_legacy_variant_source_raises_before_any_write
- test_main_propagates_manifest_error_for_missing_path
