# Review Re-run - TypeScript selection coverage (feature-review)

Timestamp: 2026-12-31T23-29
Command: sh SCRATCH/ts-cov.sh, which runs from the worktree root: `XDG_STATE_HOME=<worktree>/artifacts/test-state sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <13 files extensions/drm-harness/test/lib/validate/parallel-*.test.ts> extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts --coverage` (root `jest` suite; root `jest.config.cjs` matches `extensions/drm-harness/test/**/*.test.ts`)
EXIT_CODE: 0
Output Summary: 14 test suites passed of 14; 518 tests passed, 0 failed. The run wrote `coverage/lcov.info` at the worktree root and `artifacts/test-execution/run-scope.jest.json` with `scope: selection`. The figures are per-file evidence only and are not a repository-wide figure.

## Reason

The SubagentStop coverage hook requires `coverage/lcov.info` at the item worktree root for TypeScript. The executor's Jest evidence came from the `jest-extension` suite with a json-summary reporter, which writes no root `coverage/lcov.info`. The review re-ran coverage over the branch's TypeScript test selection, as step 5 of the `feature-review-workflow` skill states.

## Per-file coverage (changed TypeScript production files)

| File | Lines | Branches | Final-QC figure |
|---|---|---|---|
| extensions/drm-harness/src/lib/validate/parallel-state-records.ts | 100.00% (677/677) | 100.00% (142/142) | 100% (677/677), 100% (143/143) |
| extensions/drm-harness/src/lib/validate/parallel-state-scheduling-fields.ts | 100.00% (224/224) | 100.00% (35/35) | 100% (224/224), 100% (35/35) |

The branch count of `parallel-state-records.ts` differs by one from the final-QC figure (142 against 143) because the root suite uses the v8 coverage provider and a different configuration from the extension suite; both report 100%.

## Earlier attempt in this review

A first attempt placed the test paths after `--coverageReporters`, which Jest reads as an array option, so the positional paths were consumed as reporter names and the root suite ran all 454 test suites (about 49 s) while the launcher recorded `scope: selection`. That run reported 1 failure in `extensions/drm-harness/test/discovery-authority-provider.test.ts` (`AUTHORITY_INSIDE_WORKSPACE`), a file that is not in the branch diff and whose source `extensions/drm-harness/src/discovery-authority-*.ts` is not changed by the branch; the `jest-extension` final-QC run passed it. Its report was overwritten by the selection run above, and no figure from it is used.
