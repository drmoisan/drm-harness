# Acceptance criteria (P2-T4)

Timestamp: 2027-01-01T04-11
Command: git diff --name-only against the merge base of origin/main and HEAD, with git status --porcelain
EXIT_CODE: 0
Output Summary: AC-1 to AC-8 pass and are checked in `issue.md`. The changed paths outside the exempt folders equal the Write Set.

Source: `.dev/active/1355-expired-grant-pruning-allows-replay/issue.md`, section `## Acceptance Criteria`

Test names T1 to T16 are defined in `## Test Plan` of the plan. All of them pass in the final run, `evidence/qa-gates/jest-extension.*.md`.

| Criterion | Status | Evidence |
|---|---|---|
| AC-1 | PASS | `## Single-Use Argument` of the plan, with the Linux and Windows semantics. T14 checks all 1680 states of two consumers and two prunes; each is also the state after a crash. T13 fixes the order of the latch and the confirmation. The Windows semantics rest on documentation, not on a test. |
| AC-2 | PASS | T1. It fails in `evidence/regression-testing/fail-before-interleaving.*.md` with two admitted calls and passes in `pass-after-interleaving.*.md`. |
| AC-3 | PASS | T2 (scan to latch), T3 (latch to confirmation), T4 (after the confirmation), T5 (two prunes), T6 and T7 (interrupted prune), T8 (interrupted consumer) |
| AC-4 | PASS | Absent grant: T2, T3, T10. Failed latch removal: T11, T12. Failed read: T8, T9. T11 is the exception that the plan states: when the store cannot remove the latch, the call is still refused and the latch remains. |
| AC-5 | PASS | The cases of `discovery-root-grant.scan.test.ts` and the existing cases of the doctor suite pass. One assertion of the former was limited to the operations before the latch. |
| AC-6 | PASS | `evidence/other/root-grant-removal-search.*.md` |
| AC-7 | PASS | T15 and T16; fail-before run in `evidence/regression-testing/fail-before-doctor.*.md` |
| AC-8 | PASS | `evidence/qa-gates/static-typescript.*.md`, `jest-extension.*.md`, `coverage-comparison.*.md` |

Changed paths since the merge base:

- Write Set: `extensions/drm-harness/src/discovery-root-grant.ts`, `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`, `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts`, `extensions/drm-harness/test/discovery-root-grant.scan.test.ts`, `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`, `.dev/engineering/legacy-discovery-and-parity/enforcement.md`
- Promotion record: `.dev/potential/promoted/2026-12-31-expired-grant-pruning-allows-replay.md`
- Records of #1007 under `.dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/`: `code-review.2027-01-01T02-03.md`, `evidence/other/stage-timing.2027-01-01T02-22.json`, `feature-audit.2027-01-01T02-03.md`, `policy-audit.2027-01-01T02-03.md`, `spec.md`
- `.dev/active/1355-expired-grant-pruning-allows-replay/`: `issue.md`, the plan, and the files under `evidence/`

No other tracked or untracked path is changed.
