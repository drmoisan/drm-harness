# Task check of [P1-T3], remediation cycle 1 (issue #1386, findings F1, F2, F4)

Timestamp: 2027-01-02T14-32
Command: `run-test-suite.sh pester -TestPath` with both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1`, `ux-write-boundary.Parity.Tests.ps1`, `ux-review-corrections-text-contract.Tests.ps1`, `UxAcceptance.Traceability.Tests.ps1`, `test-name-uniqueness.Tests.ps1`, and `enforcement-hooks-no-python-invocation.Tests.ps1`; `issue-1386-static.ps1` over the changed PowerShell files; `sha256sum` of the 4 entry files; `git diff HEAD -- .dev/active/1386-ux-review-corrections/spec.md`
EXIT_CODE: 0
Output Summary: 778 tests in 7 files: 778 passed, 0 failed, 0 skipped. 7 PowerShell files, 0 format differences, 0 analyzer findings. Each entry file equals its bundle copy; the Claude file has 448 lines and the Codex file has 468.

Before the text edit, the text contract file alone gave exit 1 with 144 passed and 20 failed of 164. The 20 failures were exactly the new rows: the four statements `the working-directory rule`, `the full scope of the accepted cost`, `the limit for a name formed in part`, and `the comparison of the working directory`, in each of the 4 entry files and in the user guide. All 20 pass after the edit, and no present row changed.

Changed files: both entry files and their bundle copies (comment help only), `docs/ux-gated-workflow.md`, `spec.md`, and the text contract file. The diff of `spec.md` lists no changed line under `## Acceptance Criteria`. Selection rule: the contract tests that read the changed texts, the parity test of the copies, and the tests that load the changed scripts.

The texts say "with a hidden target" at each part of the cost, because a text whose targets can all be derived is not refused. One start of the launcher ended with exit 75 (queue timeout) and is not a result.
