# Final QC: full Jest run of the extension, remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983
Command: `run-test-suite.sh jest-extension`
EXIT_CODE: 0
Run finished: 2027-01-02T14-44
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 8
Output Summary: 467 suites; 7940 passed, 0 failed, 1 skipped.

Reason for the run: no file of this language changes, but the suite is in reach of the changed files. `codex-only-ux-install.test.ts` publishes the Codex bundle copy and reads the published hook text. No test of this suite reads the user guide.

Coverage mode was not used, because no TypeScript file changes; the figures of the reused baseline stay the evidence. Count difference to [P0-T1]: none.
