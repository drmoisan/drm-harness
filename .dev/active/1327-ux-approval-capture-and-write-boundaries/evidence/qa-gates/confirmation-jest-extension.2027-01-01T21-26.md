# Final QA confirmation pass: extension Jest (issue #1327)

Timestamp: 2027-01-01T21-26
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageDirectory=SCRATCH/jcov-confirm` (the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Head SHA: 68a0ce773d9ed2fe848579ce8b40b8908d100198
Pass type: confirmation
Tier: CURRENT
Restart reason: none. This pass follows the merge a92222af0 of the integration branch and commit fc4a29d38; no full run had been made on this tree.
Trigger files: none
Duration seconds: 74

Output Summary:

- Run started 2027-01-01T21-23 UTC and ended 2027-01-01T21-25 UTC (Jest time 51.399 s).
- Test suites: 465 passed, 465 total. Tests: 7920 passed, 1 skipped, 0 failed, 7921 total.
- Line coverage: 80942 of 82773, 97.78%; branch coverage: 13163 of 13796, 95.41%. Thresholds: line at least 85%, branch at least 75%. The run exited 0, so the per-file `coverageThreshold` entries of `extensions/drm-harness/jest.config.cjs` were met.
- `src/lib/push-down/codex-agents-customizations.ts`: line 414 of 420, 98.57%; branch 71 of 74, 95.94%.
- Queue timeouts (launcher exit 75): 0.

## Comparison

| Run | Suites | Passed | Failed | Skipped | Line coverage | Branch coverage |
| --- | --- | --- | --- | --- | --- | --- |
| Phase 0 baseline (`jest-extension-baseline.2027-01-01T10-21.md`) | 462 | 7795 | 0 | 1 | 80530 of 82361, 97.7769% | 13049 of 13680, 95.3874% |
| Previous final pass at 85b6a6360 (`jest-extension-final.2027-01-01T18-02.md`) | 462 | 7796 | 0 | 1 | 80531 of 82362, 97.7769% | 13049 of 13680, 95.3874% |
| This pass at 68a0ce773 | 465 | 7920 | 0 | 1 | 80942 of 82773, 97.7879% | 13163 of 13796, 95.4117% |

- No new failing test and no repo-wide drop.
- `src/lib/push-down/codex-agents-customizations.ts` has the same figures as in the previous final pass (414 of 420 lines, 71 of 74 branches) and is not below its baseline figure (413 of 419 lines, 98.56%; 71 of 74 branches, 95.94%).
- A comparison of every file of the coverage summary with the baseline summary was not computed in this pass (see `confirmation-comparison.*.md`, section Limits).
- The three added suites and the added tests come from the merge a92222af0 of the integration branch.
