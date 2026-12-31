Timestamp: 2026-12-31T18-28
Command: sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=text-summary --coverageReporters=json-summary --coverageReporters=lcov
EXIT_CODE: 0
Output Summary:
- Reason for the local run: CI publishes no Jest coverage, so `jest-extension` has no CI merge-base baseline.
- Tree: HEAD b8bf65bc1, which equals merge base e263b6165 outside `.dev/`, with no uncommitted change.
- Test suites: 450 passed, 0 failed. Tests: 7375 passed, 0 failed, 1 skipped, 7376 total.
- Repo-wide coverage: lines 97.73% (79193/81028); statements 97.73% (79193/81028); branches 95.26% (12722/13355); functions 93.54% (2422/2589).
- extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts: lines 100% (162/162); branches 100% (6/6); functions 100% (2/2).
- Machine lock: 6 attempts ended in exit 75 (queue timeout) before attempt 7 ran; 659 seconds from the first attempt to the end.
- Discarded run: an earlier queued run (ended 2026-12-31T17:39:25Z, exit 0, 79199/81034 lines) executed after the first P1-T2 edits were in the tree. It did not measure the unchanged tree and is not used. For this run the uncommitted P1 edits were set aside and then restored with matching checksums.
Duration seconds: 33
