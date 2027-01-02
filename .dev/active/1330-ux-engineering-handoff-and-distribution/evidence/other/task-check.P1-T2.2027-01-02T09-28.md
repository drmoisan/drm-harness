# Task check [P1-T2] (issue #1330)

Timestamp: 2027-01-02T09-28
Command: format check and `Invoke-ScriptAnalyzer` over the three new files; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Refusal.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxWorkflow.Tests.ps1 tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1 -Coverage`
EXIT_CODE: 0
Output Summary: 0 format or analyzer findings. 117 tests passed, 0 failed: refusal suite 78, `UxWorkflow.Tests.ps1` 33, `ClaudeLibModuleConvention.Tests.ps1` 6. Line coverage of `UxImplementationHandoff.psm1` is 160 of 162; the two lines are the body of `Get-UxHandoffInvalidation`, which [P1-T3] calls. All approvals, receipts, and Penpot references are fixtures.

First run: 8 of 78 refusal tests failed, because a list field of a record was passed through the pipeline as one item. The module now reads the two lists by index. The run above is the run after that correction.

Deferred to [P1-T5]: `UxWorkflow.Manifest.Tests.ps1`, `test_ux_workflow_resources_match_claude_lib_sources`, the resource-contract tests, and the pack-completeness tests.

Cases that the plan does not name and that the module refuses:

- a record path of the state outside `.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json`;
- a G1 to G3 record that is malformed, is for another repository or workflow, or names no owner receipt;
- a reused shared foundation that is not a current approval;
- a `handoff-input.json` of another workflow or slice, or with a criterion without text;
- a G4 manifest hash that differs between the state and the approval record.
