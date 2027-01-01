# Preflight Fixes, Second Preflight (Issue #1292, superseding plan v1.1)

Timestamp: 2027-01-01T07-50
Plan: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/plan.2027-01-01T02-27.md
Earlier record: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/other/preflight-fixes.2027-01-01T07-41.md

Each fix edits the text of [P1-T2] only. No task or inventory row was added, removed, or reordered. [P1-T4] inherits each fix through its requirement of the same rows; the gate suites inherit fix 3 through the per-row mocks of [P1-T2].

1. [P1-T2] S1 to S4 | test that cannot observe the named behavior | The suite calls `Register-EpicStateBaselineMock` in its outermost `BeforeAll`, and [P1-T1] makes that call mock `Get-OrchestrationGateRepositoryCommonDir` to `$null`. Called by name, the seam would be the mock: S1 would fail, and S2 to S4 would pass without running the seam. The rows now invoke the captured script block of the real seam, the form that `enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1` uses for `$script:RealStagedIndex`.
2. [P1-T2] F5 | CI-only platform defect | On the `windows-latest` shards the session root is drive-rooted, so the literal `/` is not its textual ancestor and the row would not be rejected by the session-root comparison. The row now derives the filesystem root from the session root. This corrects the boundary value added by fix 2 of the earlier record.
3. [P1-T2] common-dir mock filters | CI-only platform defect | The default session root is `(Get-Location).Path`, which holds backslashes on Windows, while the mock values use the normalized session root. An equality filter would not match and the baseline `$null` would apply, so the allow rows would fail. The filters now compare the forward-slash form of `$Path`.
