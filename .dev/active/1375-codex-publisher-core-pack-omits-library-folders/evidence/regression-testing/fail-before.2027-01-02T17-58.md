# Fail-before run

Timestamp: 2027-01-02T17-58
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_codex_pack_publication.py --no-cov -rfp
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- 13 failed, 2 passed.
- per-pack failures (6): test_pack_selection_publishes_every_manifest_path[core], [python], [powershell], [typescript], [csharp-modern], [csharp-legacy].
- missing library folders named in their messages: .codex/lib/development-docs, discovery-validation, epic-wave, ux-approval, ux-evidence (with templates), ux-workflow (with profiles).
- synthetic failures (5 functions, 7 items):
  - test_listed_library_file_is_published_in_pack_mode
  - test_unpublishable_listed_path_raises_before_any_write [physical-source], [library-source], [unmapped-library-folder] (did not raise)
  - test_error_names_every_missing_path_in_sorted_order (did not raise)
  - test_missing_legacy_variant_source_raises_before_any_write (KeyError from the missing legacy source)
  - test_main_propagates_manifest_error_for_missing_path (did not raise)
- passing (2): test_unlisted_library_file_is_not_published_in_pack_mode, test_full_tree_mode_ignores_unpublishable_manifest_path.
