Timestamp: 2027-01-01T22-32
Command: sh SCRATCH/issue-1367-files.sh <changed files>; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <changed test files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: `enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (new, 213 lines), `EpicMergeGateReview.Cases.Helpers.ps1` (expected value of six rows, and the help sentence that describes it), `enforce-epic-merge-gate.ReviewGuard.Tests.ps1` (row selection of RG-GATE-TOKEN-LEADS-EVERY-DENY).
- Format and analyzer: no formatter change, 0 findings.
- Selection rule: the changed test files and both review suites that read the changed helper.
- Existing rows changed: nokey-chain-semicolon, nokey-chain-and, nokey-chain-or, nokey-chain-background, nokey-chain-newline, and nokey-chain-second-bare. Each text holds two merges and was expected to be admitted without the review key. Rule G1 denies it, so the expected code is EPIC_MERGE_GATE_MULTIPLE_ACTIONS.
- Pester, Claude gate: MM-01 to MM-07 fail on assertions; MM-08 (42 rows) and MM-09 (2 rows) pass; the six review rows fail; every other review row passes.
