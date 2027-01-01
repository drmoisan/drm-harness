Timestamp: 2027-01-01T08-00
Command: env PATH="$PATH:<worktree>/.venv/bin" sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: first full run exited 1 with one failing test, because of the host environment (below).
- Trigger files: none; no file changed between the two runs.
- Duration seconds: 617 (suite wall clock); 871 with the wait for the machine lock.
- Result: 36130 passed, 0 failed, 19 skipped, in 967 test files.
- Repository-wide line coverage: 97.15% (53404 of 54968 lines). Pester does not measure branch coverage.
- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`: 94.81% line coverage (128 of 135 lines).
- Changed test files: OwnerDirectiveLedgerWarning 31, OwnerDirectivePassDown 61, owner-directive-ledger-warning-wording 29; 0 failures. Every Pester `TEST:` row of the plan's inventory was found in this run and passed.

First full run (started 2027-01-01T07-30, without the PATH addition): exit 1; 36129 passed, 1 failed, 19 skipped.
- Failing test: `binds the PowerShell unresolved-drift decision to the Python unresolved_drift_item_keys derivation` in `tests/scripts/claude-hooks/enforce-parallel-drift-gate-helpers.Tests.ps1`, message "the cross-runtime binding needs a Python interpreter".
- Cause: the test resolves `python` or `py` on PATH, and this host has only `python3`. The branch changes neither this test nor the code that it tests.
- Baseline evidence: the same test failed with the same message on unchanged trees on this host, recorded in `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md` and `.dev/active/1332-preflight-reports-test-gaps-incrementally/evidence/baseline/tests-pester.2026-12-31T18-51.md`. The CI baseline, whose runner has `python`, has 0 failures.
- Correction: the worktree `.venv/bin` was appended to PATH, as in those two items. The test then passed.
