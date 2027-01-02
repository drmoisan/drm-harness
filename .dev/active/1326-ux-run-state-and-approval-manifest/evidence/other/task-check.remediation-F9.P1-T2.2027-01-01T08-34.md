# Task check: remediation F9, P1-T2

Changed files: `.claude/lib/ux-workflow/UxApprovalRecord.psm1` and its copies under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/`.
Selection rule: S-PES and S-PY of the plan: the mirrored suite folder, the library convention test, the two repository scans, and the push-down contract tests that read the copies.

Timestamp: 2027-01-01T08-27
Command: `Invoke-PoshQCFormat -Root .` with a WriteFile seam that writes nothing, then `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1`, from a script under SCRATCH
EXIT_CODE: 0
Output Summary: 1180 files format-checked, 0 need formatting; the three module copies and the test file analyzed, 0 findings. The format scan lists the `resources/lib` copy; it does not list the two copies below a `.claude` directory, which are byte-identical to the listed copy.

Timestamp: 2027-01-01T08-28
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/ tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`
EXIT_CODE: 0
Output Summary: 543 passed, 0 failed.

Timestamp: 2027-01-01T08-29
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py`
EXIT_CODE: 0
Output Summary: 26 passed, 0 failed, including `test_ux_workflow_resources_match_claude_lib_sources`.

Timestamp: 2027-01-01T08-27
Command: `sha256sum` of the three module copies
EXIT_CODE: 0
Output Summary: all three are 364a3a3b9044c0597fc7bd3b3b6aac44dafbc0f487a2a71cc6577408e3e1c6fc (byte-identical). Module size 199 lines.

Not changed: exported names, parameters, reason codes, and existing comparisons with their order and messages.
