# Task check: remediation F1, P0-T1

Changed files: `.claude/lib/ux-workflow/UxApprovalRecord.psm1` and its copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/`.
Selection rule: the mirrored suite folder, the library convention test, the two repository scans that earlier selections missed, and the push-down contract tests that read the copies.

Timestamp: 2027-01-01T07-45
Command: `Invoke-PoshQCFormat -Root .` with a WriteFile seam that writes nothing, then `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` for each changed file, from a script under SCRATCH
EXIT_CODE: 0
Output Summary: 1180 files format-checked, 0 need formatting; 4 changed files analyzed, 0 findings. The format scan lists the test file and the `resources/lib` copy; it does not list the two copies below a `.claude` directory, which are byte-identical to the listed copy.

Timestamp: 2027-01-01T07-54
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 0
Output Summary: 530 passed, 0 failed; line coverage of the module 75 of 75, 100%.

Timestamp: 2027-01-01T08-00
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py`
EXIT_CODE: 0
Output Summary: 26 passed, 0 failed, after 2 queue timeouts (exit 75).

Timestamp: 2027-01-01T07-45
Command: `sha256sum` of the three module copies
EXIT_CODE: 0
Output Summary: all three are 8e03426d74c996671cf47f40052118028e6f4cf00fba9c4882ac275f530d00d9 (byte-identical). Module size 193 lines.

Not changed: exported names, parameters, reason codes, and the result shape. Receipt lookup for the reused record is not added.
