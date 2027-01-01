# Preflight Fixes: remediation cycle 2 (F9)

Timestamp: 2027-01-01T08-16
Plan: .dev/active/1326-ux-run-state-and-approval-manifest/remediation-plan.2027-01-01T08-08.md

The design check found five rules of `## Design` with no test that would fail if the rule were broken. P1-T1 can own each test. No task was added, removed, or reordered, and the design is unchanged.

- PREFLIGHT-FIX: P1-T1 | missing test | added the rejection row `reused-file-name-leading-zero` and PF-001.
- PREFLIGHT-FIX: P1-T1 | missing test | added the rejection row `reused-file-name-with-prefix` and PF-002.
- PREFLIGHT-FIX: P1-T1 | missing test | added the rejection row `reused-file-name-with-suffix` and PF-003.
- PREFLIGHT-FIX: P1-T1 | missing test | added the acceptance test `reused-file-name-two-digit-sequence-valid` and PF-004.
- PREFLIGHT-FIX: P1-T1 | missing test | added the acceptance test `reused-file-name-backslash-path-valid` and PF-005.
- PREFLIGHT-FIX: P1-T1, P1-T2 | count correction | the expected failing rows are nine instead of six, and the tests of P1-T1 are thirteen instead of eight.
- PREFLIGHT-FIX: Pre-Mortem, File size | estimate correction, made during P1-T1 at 2027-01-01T08-20 | the growth estimate is fewer than 50 lines instead of 40, because the added tests bring the test file growth to 40 lines.
