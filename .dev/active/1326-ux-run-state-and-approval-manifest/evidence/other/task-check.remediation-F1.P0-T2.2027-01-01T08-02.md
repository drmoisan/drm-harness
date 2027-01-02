# Task check: remediation F1, P0-T2

Changed file: `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` (262 lines).
Selection rule: as in the P0-T1 task check.

Timestamp: 2027-01-01T07-45
Command: `Invoke-PoshQCFormat -Root .` with a WriteFile seam that writes nothing, then `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` for each changed file, from a script under SCRATCH
EXIT_CODE: 0
Output Summary: 1180 files format-checked, 0 need formatting; 4 changed files analyzed, 0 findings. The format scan lists the test file and the `resources/lib` copy; it does not list the two copies below a `.claude` directory, which are byte-identical to the listed copy.

Timestamp: 2027-01-01T07-54
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 0
Output Summary: 530 passed, 0 failed. The `reuse` context has 10 new rows: 8 that expect REUSE_INVALID and 2 that expect a valid result. No existing row was changed or removed.

- Fixture rule, both directions: `reused-fixture-with-allow-fixture-valid` and `reused-fixture-without-allow-fixture` use the same records and differ only in the switch. In both, the outer record has no `fixture` marker, because otherwise FIXTURE_NOT_ALLOWED would be returned first. Its identifiers keep the `fixture-` prefix, so the input stays labeled as synthetic.
- The red and green runs are in `evidence/regression-testing/`, files `fail-before.remediation-F1` and `pass-after.remediation-F1`.
