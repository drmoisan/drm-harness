# Task check P2-T2

Timestamp: 2027-01-02T04-30
Command: launcher pester -TestPath <four workflow-selection Pester files>; npm ci and npm run sync:ci-workflows in extensions/drm-harness; launcher jest-extension <push-down suites>; launcher pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py --no-cov
EXIT_CODE: 0
Output Summary:
- Changed file: .github/workflows/harness-powershell.yml (YAML; no format, lint, or type-check stage applies locally, and actionlint is not on PATH).
- Selection rule: the workflow test selection of the plan's Scope and Constraints.
- Pester: tests 134, failures 0; WF01 to WF14 passed.
- Jest: 9 suites, 128 tests passed.
- pytest: 70 passed.
- git status --porcelain shows no path under extensions/drm-harness/resources/ci-workflows/.

Mock binding check for WF02 (temporary edit, reverted):
- The line $global:LASTEXITCODE = 0 was removed from the step and the workflow tests run: 9 passed, 5 failed (WF02, WF04, WF05, WF06, WF07).
- WF02 failed with "Expected 0, but got 1". Only its Register-PSRepository mock sets 1, and its two Should -Invoke assertions, which come first, passed, so the step's calls reach the mocks.
- WF04 to WF07 failed with "got 5", the entry value the test sets.
- The file was restored; its SHA-256 equals the value before the edit (9f80ac863c014fd7341d2ed630812786abd2fede7e0aca232363e1199e6baee5).
- Pester reports the mocks as registered "in module PoshQC", because the run is started from that module; WF08 to WF11 and WF14 throw although the real modules are installed on this host, which shows the Get-Module mock is the one the step calls.
