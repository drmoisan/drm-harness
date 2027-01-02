# Acceptance criteria status

Timestamp: 2027-01-02T18-06
Command: review of spec.md acceptance criteria against the recorded evidence
EXIT_CODE: 0
Output Summary:
- AC-1 to AC-10 checked; AC-11 pending CI.
- AC-1 checked: regression-testing/pass-after.2027-01-02T18-00.md (six per-pack cases).
- AC-2 checked: regression-testing/pass-after.2027-01-02T18-00.md (same test, excess assertion).
- AC-3 checked: regression-testing/fail-before.2027-01-02T17-58.md and regression-testing/pass-after.2027-01-02T18-00.md.
- AC-4 checked: other/cli-core-publication.2027-01-02T18-05.md.
- AC-5 checked: regression-testing/pass-after.2027-01-02T18-00.md (test_unlisted_library_file_is_not_published_in_pack_mode).
- AC-6 checked: regression-testing/pass-after.2027-01-02T18-00.md (unpublishable-path, sorted-order, and legacy-source tests; each compares files and directories before and after).
- AC-7 checked: regression-testing/pass-after.2027-01-02T18-00.md (test_main_propagates_manifest_error_for_missing_path).
- AC-8 checked: qa-gates/phase-gate.P2.2027-01-02T18-01.md (virtual-paths test file unedited and passing).
- AC-9 checked: qa-gates/phase-gate.P2.2027-01-02T18-01.md and regression-testing/pass-after.2027-01-02T18-00.md.
- AC-10 checked: other/diff-scope.2027-01-02T18-06.md.
- AC-11 pending-CI: local format, lint, type check, tests, and coverage pass (qa-gates/python-static.2027-01-02T18-04.md, qa-gates/pytest.2027-01-02T18-04.md, qa-gates/coverage-delta.2027-01-02T18-04.md); integration lanes and the CI comparison require a pull-request run.
