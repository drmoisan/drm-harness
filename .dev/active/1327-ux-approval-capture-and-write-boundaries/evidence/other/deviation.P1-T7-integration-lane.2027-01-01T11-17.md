# Deviation: P1-T7 test file is in the CI-only integration lane

Timestamp: 2027-01-01T11-10
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.SeamIntegration.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1 tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`
EXIT_CODE: 2

Output Summary:

- Launcher output, in full: `TEST_EXECUTION_POLICY_BLOCKED: local integration lane is CI-only evidence (test-execution policy).`
- Cause: `config/test-execution-policy.json` lists `integration.tests.ps1` in `lanes.integration.fileNameSuffixes`, and the match is a case-insensitive suffix match on the file name. The file name that P1-T7 and the file inventory of the spec state, `UxApprovalReceipt.SeamIntegration.Tests.ps1`, ends with that suffix.
- A second run at 2027-01-01T11-13 named the folder `tests/scripts/claude-lib/ux-approval` in place of the file (exit 0, 254 passed, 0 failed). The launcher excluded the file from that run: the shard logs list `UxApprovalReceipt.Tests.ps1` (83 tests), `UxApprovalReceipt.Lookup.Tests.ps1` (74), and `UxApprovalReceipt.ByHash.Tests.ps1` (46), and no `SeamIntegration` file.
- State of the file: written, formatted, and analyzed (1 file, 0 format changes, 0 analyzer findings). It has not been run by any command. No other runner was used.
- Effect on the plan: the acceptance of P1-T7 ("the file passes") and the union of P1-T8 ("the four files under `tests/scripts/claude-lib/ux-approval/`") cannot be met by a local run. The tests of AC-72, AC-73, and AC-74 are unverified. P1-T7 is not checked off.
- CI job that runs the file: the Pester shard job of `.github/workflows/_poshqc.yml` (`Invoke-PoshQCTest -Root` over the repository, by shard), which applies no lane exclusion.
- The same suffix rule applies to `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1`, which `## Settled Facts` of the plan names for a later phase.
- Decision needed from the plan owner: rename the file so that it does not end with `integration.tests.ps1` (a change to P1-T7, P1-T8, the inventory rows of the file, and the file inventory of the spec), or accept CI as the only evidence for this file.
