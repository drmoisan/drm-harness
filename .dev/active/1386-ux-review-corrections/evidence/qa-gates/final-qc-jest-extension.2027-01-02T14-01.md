# Final QC: full jest-extension run, second pass (issue #1386)

Timestamp: 2027-01-02T14-01
Head: 863578236e98bc22dfb5d1d928df7ebce15c1667
Command: `sh run-test-suite.sh jest-extension --coverage`
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`
Duration seconds: 32
Output Summary: 467 suites; 7940 passed, 0 failed, 1 skipped. Repository line coverage 97.79 percent (80959 / 82790) and branch coverage 95.41 percent (13164 / 13797). Jest exits 0 and reports no threshold failure, so every coverage threshold of `jest.config.cjs` holds.

Count difference to the reference of [P0-T3] (7940 passed, 0 failed, 1 skipped): none. The coverage figures equal the reference figures. No TypeScript file changes in this item.
