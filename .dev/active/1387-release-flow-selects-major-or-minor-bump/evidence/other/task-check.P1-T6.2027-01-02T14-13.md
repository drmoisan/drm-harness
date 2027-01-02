# Task Check P1-T6

Timestamp: 2027-01-02T14-13
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1 tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
EXIT_CODE: 0
Output Summary: 61 passed, 0 failed. All 15 cases of the contract suite pass.

- Second command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_config_carriage.py; exit code 0; 10 passed.
- Changed files: README.md, extensions/drm-harness/PUBLISHING.md.
- Selection rule: the contract tests that read the changed paths.
