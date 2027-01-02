# Preflight Fixes (Issue #1376)

Timestamp: 2027-01-02T17-23
Plan: .dev/active/1376-pester-files-exceed-60s-with-concurrent-workers/plan.2027-01-02T11-50.md

- [P1-T1] | missing test in a task selection | Added `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` to the selection. The test strategy of `spec.md` requires it after each new hook suite, and the task creates 11 files in `tests/scripts/claude-hooks`.
- Terms and Execution Rules | missing test in a task selection | The selection of each task that divides files now includes `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`. The test strategy of `spec.md` requires it after each division; the plan ran it only in [P3-T2].
- [P2-T2] | incomplete task text | Stated that the baseline mock statements follow the last helper dot-source. The suite loads only `*.Helpers.ps1` files, so the isolation guard uses the last of these lines as its anchor and counts only the mock statements after it.

No task was added, removed, or reordered. No assertion changed.
