# Fail-before proof (P1-T5)

Timestamp: 2026-12-31T21-34
Command: env XDG_STATE_HOME=<W>/artifacts/test-state sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:
- Run on the unfixed reader (`.claude/hooks/enforce-model-routing-receipt-records.ps1` unchanged). Counts from `artifacts/pester/parallel/shard-1/pester-junit.xml`: 30 tests, 3 failures, 0 errors.
- Failing: `returns an empty string for an existing file whose read emits nothing` (Expected $false, but got $true, on the `$null` check).
- Failing: `declines with CHECKPOINT_PRESENT for a zero-byte root checkpoint` (the decision allowed).
- Failing: `declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree` (DenySuffix empty).
- Every other test in the file passed (27 of 27).
